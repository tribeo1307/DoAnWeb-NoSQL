using System;
using System.Configuration;
using System.IO;
using System.Threading;
using System.Web.Hosting;
using DoAnWeb.Models.NoSql;
using DoAnWeb.Repositories;
using DoAnWeb.Services;

namespace DoAnWeb.Infrastructure
{
    public static class CassandraHistoryRuntime
    {
        private static readonly object Gate = new object();
        private static readonly Lazy<CassandraConnection> Connection = new Lazy<CassandraConnection>(() => new CassandraConnection(CassandraOptions.FromConfiguration()));
        private static readonly Lazy<IHistoryRepository> Repository = new Lazy<IHistoryRepository>(() => new CassandraHistoryRepository(Connection.Value));
        private static HistoryOutbox outbox;
        private static Timer timer;
        private static bool stopped;
        public static void Start()
        {
            if (!CassandraOptions.Enabled || stopped) return;
            lock (Gate)
            {
                if (outbox != null) return;
                try
                {
                    var root = Path.GetFullPath(AppDomain.CurrentDomain.BaseDirectory);
                    var directory = Path.GetFullPath(Path.Combine(root, ConfigurationManager.AppSettings["Cassandra.OutboxDirectory"] ?? "App_Data/CassandraOutbox"));
                    if (!directory.StartsWith(root.TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase))
                        throw new ConfigurationErrorsException("Cassandra outbox must stay inside the application directory.");
                    outbox = new HistoryOutbox(directory, Repository.Value, CassandraOptions.Number("Cassandra.OutboxMaxFiles", 10000, 100, 100000));
                    timer = new Timer(_ => Schedule(), null, TimeSpan.FromSeconds(5), TimeSpan.FromSeconds(5));
                }
                catch (Exception ex) { Log(ex); }
            }
        }
        public static void Record(HistoryEvent entry)
        {
            if (!CassandraOptions.Enabled || stopped) return;
            try { Start(); if (outbox != null && outbox.Record(entry)) Schedule(); }
            catch (Exception ex) { Log(ex); }
        }
        private static void Schedule()
        {
            try
            {
                if (stopped || outbox == null || outbox.PendingCount == 0) return;
                HostingEnvironment.QueueBackgroundWorkItem(async token =>
                {
                    try { await outbox.DrainAsync(token).ConfigureAwait(false); }
                    catch (OperationCanceledException) { }
                    catch (Exception ex) { Log(ex); }
                });
            }
            catch (Exception ex) { Log(ex); }
        }
        public static HistoryQueryService QueryService()
        {
            if (!CassandraOptions.Enabled) throw new HistoryUnavailableException();
            return new HistoryQueryService(Repository.Value, new HistoryCursorCodec(ConfigurationManager.AppSettings["Cassandra.CursorSecret"]),
                TimeZoneInfo.FindSystemTimeZoneById(ConfigurationManager.AppSettings["Cassandra.TimeZone"] ?? "SE Asia Standard Time"));
        }
        public static void Stop()
        {
            stopped = true; timer?.Dispose();
            if (Connection.IsValueCreated) Connection.Value.Dispose();
        }
        private static void Log(Exception ex) => System.Diagnostics.Trace.TraceWarning("Cassandra history unavailable: {0}", ex.GetType().FullName);
    }
}
