using System;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using DoAnWeb.Infrastructure;
using DoAnWeb.Models.NoSql;
using DoAnWeb.Repositories;
using Newtonsoft.Json;

namespace DoAnWeb.Services
{
    public sealed class HistoryOutbox
    {
        private readonly string directory;
        private readonly IHistoryRepository repository;
        private readonly int maxFiles;
        private readonly SemaphoreSlim drainLock = new SemaphoreSlim(1, 1);
        private DateTime retryAfter;
        public HistoryOutbox(string directory, IHistoryRepository repository, int maxFiles = 10000)
        { this.directory = Path.GetFullPath(directory); this.repository = repository; this.maxFiles = maxFiles; Directory.CreateDirectory(this.directory); }
        public int PendingCount => Directory.EnumerateFiles(directory, "*.json").Count();

        public bool Record(HistoryEvent entry)
        {
            HistoryValidation.ValidateEvent(entry);
            var file = Path.Combine(directory, entry.OccurredAt.UtcDateTime.Ticks.ToString("D19") + "_" + entry.EventId.ToString("N") + ".json");
            if (File.Exists(file)) return true;
            if (Directory.EnumerateFiles(directory, "*.json").Take(maxFiles).Count() >= maxFiles)
            {
                System.Diagnostics.Trace.TraceError("Cassandra history outbox is full; new history event was not queued.");
                return false;
            }
            var temporary = file + "." + Guid.NewGuid().ToString("N") + ".tmp";
            try
            {
                var data = Encoding.UTF8.GetBytes(JsonConvert.SerializeObject(entry));
                using (var stream = new FileStream(temporary, FileMode.CreateNew, FileAccess.Write, FileShare.None))
                { stream.Write(data, 0, data.Length); stream.Flush(true); }
                File.Move(temporary, file);
                return true;
            }
            finally { if (File.Exists(temporary)) File.Delete(temporary); }
        }

        public async Task DrainAsync(CancellationToken cancellationToken)
        {
            if (DateTime.UtcNow < retryAfter || !await drainLock.WaitAsync(0, cancellationToken).ConfigureAwait(false)) return;
            try
            {
                foreach (var file in Directory.EnumerateFiles(directory, "*.json").OrderBy(name => name, StringComparer.Ordinal).Take(100))
                {
                    if (cancellationToken.IsCancellationRequested) return;
                    HistoryEvent entry;
                    try
                    {
                        entry = JsonConvert.DeserializeObject<HistoryEvent>(File.ReadAllText(file, Encoding.UTF8));
                        HistoryValidation.ValidateEvent(entry);
                    }
                    catch (Exception ex) when (ex is JsonException || ex is ArgumentException)
                    {
                        var invalid = Path.Combine(directory, "invalid"); Directory.CreateDirectory(invalid);
                        File.Move(file, Path.Combine(invalid, Path.GetFileName(file)));
                        System.Diagnostics.Trace.TraceError("Invalid Cassandra outbox record quarantined: {0}", ex.GetType().Name);
                        continue;
                    }
                    try { await repository.WriteAsync(entry).ConfigureAwait(false); }
                    catch (Exception ex)
                    {
                        retryAfter = DateTime.UtcNow.AddSeconds(10);
                        System.Diagnostics.Trace.TraceWarning("Cassandra history write deferred: {0}", ex.GetType().FullName);
                        return;
                    }
                    File.Delete(file);
                }
            }
            finally { drainLock.Release(); }
        }
    }
}
