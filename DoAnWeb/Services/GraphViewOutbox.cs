using System;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using DoAnWeb.Models.NoSql;
using DoAnWeb.Repositories;
using Newtonsoft.Json;

namespace DoAnWeb.Services
{
    public sealed class GraphViewOutbox
    {
        private readonly string directory;
        private readonly IProductGraphRepository repository;
        private readonly SemaphoreSlim drainLock = new SemaphoreSlim(1, 1);
        private readonly object recordLock = new object();
        public GraphViewOutbox(string directory, IProductGraphRepository repository) { this.directory = Path.GetFullPath(directory); this.repository = repository; Directory.CreateDirectory(this.directory); }
        public bool HasPending => Directory.EnumerateFiles(directory, "*.json").Any();
        public void Record(GraphViewEvent entry)
        {
            Validate(entry);
            lock (recordLock)
            {
                var file = Path.Combine(directory, entry.Id.ToString("N") + ".json");
                if (File.Exists(file)) return;
                if (Directory.EnumerateFiles(directory, "*.json").Take(10000).Count() >= 10000) throw new IOException("Graph view queue is full.");
                var temporary = file + ".tmp";
                try
                {
                    var bytes = Encoding.UTF8.GetBytes(JsonConvert.SerializeObject(entry));
                    using (var stream = new FileStream(temporary, FileMode.CreateNew, FileAccess.Write, FileShare.None)) { stream.Write(bytes, 0, bytes.Length); stream.Flush(true); }
                    File.Move(temporary, file);
                }
                finally { if (File.Exists(temporary)) File.Delete(temporary); }
            }
        }
        private static void Validate(GraphViewEvent entry)
        {
            if (entry == null || entry.Id == Guid.Empty || entry.CustomerId <= 0 || entry.ProductId <= 0 || entry.ViewedAt.Year < 2000 || entry.ViewedAt > DateTimeOffset.UtcNow.AddMinutes(5)) throw new ArgumentException("Invalid graph view event.");
        }
        public async Task DrainAsync(CancellationToken token)
        {
            if (!await drainLock.WaitAsync(0, token).ConfigureAwait(false)) return;
            try
            {
                foreach (var file in Directory.EnumerateFiles(directory, "*.json").Take(100))
                {
                    if (token.IsCancellationRequested) return;
                    GraphViewEvent entry;
                    try { entry = JsonConvert.DeserializeObject<GraphViewEvent>(File.ReadAllText(file, Encoding.UTF8)); Validate(entry); }
                    catch (Exception ex) when (ex is JsonException || ex is ArgumentException)
                    {
                        var invalid = Path.Combine(directory, "invalid"); Directory.CreateDirectory(invalid);
                        File.Move(file, Path.Combine(invalid, Path.GetFileName(file))); continue;
                    }
                    if (entry.ViewedAt >= DateTimeOffset.UtcNow.AddDays(-90)) await repository.RecordViewAsync(entry).ConfigureAwait(false);
                    File.Delete(file);
                }
            }
            finally { drainLock.Release(); }
        }
    }
}
