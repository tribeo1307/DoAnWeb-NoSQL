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
    public static class Neo4jGraphRuntime
    {
        private static readonly Lazy<Neo4jConnection> Connection = new Lazy<Neo4jConnection>(() => new Neo4jConnection(Neo4jOptions.FromConfiguration()));
        private static readonly Lazy<IProductGraphRepository> Repository = new Lazy<IProductGraphRepository>(() => new Neo4jProductGraphRepository(Connection.Value));
        private static readonly object Gate = new object();
        private static GraphViewOutbox outbox;
        private static Timer timer;
        private static int scheduled;
        private static volatile bool stopped;
        private static DateTime nextSync;
        public static IProductGraphRepository GetRepository() => Neo4jOptions.Enabled ? Repository.Value : null;
        public static void Start()
        {
            if (!Neo4jOptions.Enabled || stopped) return;
            lock (Gate)
            {
                if (timer != null) return;
                try
                {
                    var root = Path.GetFullPath(AppDomain.CurrentDomain.BaseDirectory);
                    var path = Path.GetFullPath(Path.Combine(root, ConfigurationManager.AppSettings["Neo4j.OutboxDirectory"] ?? "App_Data/Neo4jOutbox"));
                    if (!path.StartsWith(root.TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase)) throw new ConfigurationErrorsException("Neo4j outbox must stay inside the application.");
                    outbox = new GraphViewOutbox(path, Repository.Value);
                    timer = new Timer(_ => Schedule(), null, TimeSpan.FromSeconds(1), TimeSpan.FromSeconds(10));
                }
                catch (Exception ex) { Log(ex); }
            }
        }
        public static void RecordView(int customerId, int productId)
        {
            if (!Neo4jOptions.Enabled || stopped || customerId <= 0) return;
            try { Start(); outbox?.Record(new GraphViewEvent { CustomerId = customerId, ProductId = productId }); }
            catch (Exception ex) { Log(ex); }
        }
        private static void Schedule()
        {
            if (stopped || Interlocked.CompareExchange(ref scheduled, 1, 0) != 0) return;
            try
            {
                HostingEnvironment.QueueBackgroundWorkItem(async token =>
                {
                    try
                    {
                        // Synchronize before a view batch so a newly registered customer/product already exists.
                        if (DateTime.UtcNow >= nextSync || (outbox != null && outbox.HasPending))
                        {
                            await Repository.Value.SynchronizeAsync(new GraphSnapshotSource().Read()).ConfigureAwait(false);
                            nextSync = DateTime.UtcNow.AddSeconds(Neo4jOptions.Number("Neo4j.SyncIntervalSeconds", 60, 10, 3600));
                        }
                        if (outbox != null) await outbox.DrainAsync(token).ConfigureAwait(false);
                    }
                    catch (OperationCanceledException) { }
                    catch (Exception ex) { nextSync = DateTime.MinValue; Log(ex); }
                    finally { Interlocked.Exchange(ref scheduled, 0); }
                });
            }
            catch (Exception ex) { Interlocked.Exchange(ref scheduled, 0); Log(ex); }
        }
        public static void Stop() { stopped = true; timer?.Dispose(); if (Connection.IsValueCreated) Connection.Value.Dispose(); }
        private static void Log(Exception ex) => System.Diagnostics.Trace.TraceWarning("Neo4j synchronization deferred: {0}", ex.GetType().FullName);
    }
}
