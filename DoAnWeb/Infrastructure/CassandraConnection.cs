using System;
using System.Configuration;
using System.Data.Common;
using System.Linq;
using System.Text.RegularExpressions;
using Cassandra;

namespace DoAnWeb.Infrastructure
{
    public sealed class CassandraOptions
    {
        public string ConnectionString { get; set; }
        public string Keyspace { get; set; }
        public string LocalDatacenter { get; set; } = "datacenter1";
        public int RetentionDays { get; set; } = 180;
        public int ReplicationFactor { get; set; } = 1;
        public int TimeoutMilliseconds { get; set; } = 2000;
        public bool AutoCreateSchema { get; set; } = true;
        public static bool Enabled => !string.Equals(ConfigurationManager.AppSettings["Cassandra.Enabled"], "false", StringComparison.OrdinalIgnoreCase);
        public static CassandraOptions FromConfiguration() => new CassandraOptions
        {
            ConnectionString = ConfigurationManager.ConnectionStrings["Cassandra"]?.ConnectionString,
            Keyspace = ConfigurationManager.AppSettings["Cassandra.Keyspace"] ?? "doanweb_history",
            LocalDatacenter = ConfigurationManager.AppSettings["Cassandra.LocalDatacenter"] ?? "datacenter1",
            RetentionDays = Number("Cassandra.RetentionDays", 180, 1, 730),
            ReplicationFactor = Number("Cassandra.ReplicationFactor", 1, 1, 5),
            TimeoutMilliseconds = Number("Cassandra.TimeoutMilliseconds", 2000, 200, 10000),
            AutoCreateSchema = !string.Equals(ConfigurationManager.AppSettings["Cassandra.AutoCreateSchema"], "false", StringComparison.OrdinalIgnoreCase)
        };
        public static int Number(string key, int fallback, int min, int max)
        {
            int value;
            return int.TryParse(ConfigurationManager.AppSettings[key], out value) && value >= min && value <= max ? value : fallback;
        }
    }

    public sealed class HistoryUnavailableException : Exception
    {
        public HistoryUnavailableException(Exception inner = null) : base("Tạm thời chưa truy cập được lịch sử. Vui lòng thử lại sau.", inner) { }
    }

    public sealed class CassandraConnection : IDisposable
    {
        private readonly CassandraOptions options;
        private readonly object gate = new object();
        private ICluster cluster;
        private ISession session;
        private DateTime retryAfter;
        public CassandraConnection(CassandraOptions options) { this.options = options; CassandraSchema.ValidateKeyspace(options.Keyspace); }
        public string Keyspace => options.Keyspace;
        public int RetentionDays => options.RetentionDays;

        public ISession GetSession()
        {
            lock (gate)
            {
                if (session != null) return session;
                if (DateTime.UtcNow < retryAfter) throw new HistoryUnavailableException();
                try
                {
                    if (string.IsNullOrWhiteSpace(options.ConnectionString)) throw new ConfigurationErrorsException("Missing Cassandra connection string.");
                    var configuration = new DbConnectionStringBuilder { ConnectionString = options.ConnectionString };
                    object value;
                    var hosts = configuration.TryGetValue("Contact Points", out value) ? Convert.ToString(value).Split(',').Select(h => h.Trim()).Where(h => h.Length > 0).ToArray() : new string[0];
                    if (hosts.Length == 0 || hosts.Length > 10) throw new ConfigurationErrorsException("Invalid Cassandra contact points.");
                    var port = configuration.TryGetValue("Port", out value) ? Convert.ToInt32(value) : 9042;
                    var builder = Cluster.Builder().AddContactPoints(hosts).WithPort(port)
                        .WithLoadBalancingPolicy(new DCAwareRoundRobinPolicy(options.LocalDatacenter))
                        .WithMaxProtocolVersion(ProtocolVersion.V4)
                        .WithSocketOptions(new SocketOptions().SetConnectTimeoutMillis(options.TimeoutMilliseconds).SetReadTimeoutMillis(options.TimeoutMilliseconds))
                        .WithQueryTimeout(options.TimeoutMilliseconds)
                        .WithQueryOptions(new QueryOptions().SetConsistencyLevel(ConsistencyLevel.LocalOne))
                        .WithReconnectionPolicy(new ExponentialReconnectionPolicy(1000, 30000));
                    if (configuration.TryGetValue("Username", out value) && !string.IsNullOrWhiteSpace(Convert.ToString(value)))
                    {
                        var user = Convert.ToString(value);
                        var password = configuration.TryGetValue("Password", out value) ? Convert.ToString(value) : "";
                        builder.WithCredentials(user, password);
                    }
                    if (configuration.TryGetValue("SSL", out value) && Convert.ToBoolean(value)) builder.WithSSL();
                    cluster = builder.Build();
                    var connected = cluster.Connect();
                    if (options.AutoCreateSchema) CassandraSchema.Ensure(connected, options);
                    session = connected;
                    return session;
                }
                catch (Exception ex)
                {
                    retryAfter = DateTime.UtcNow.AddSeconds(10);
                    if (cluster != null) { try { cluster.Dispose(); } catch { } cluster = null; }
                    System.Diagnostics.Trace.TraceWarning("Cassandra connection unavailable: {0}", ex.GetType().FullName);
                    throw new HistoryUnavailableException(ex);
                }
            }
        }
        public void Dispose()
        {
            lock (gate) { session?.Dispose(); cluster?.Dispose(); session = null; cluster = null; }
        }
    }

    public static class CassandraSchema
    {
        public static void ValidateKeyspace(string keyspace)
        {
            if (!Regex.IsMatch(keyspace ?? "", "^[a-z][a-z0-9_]{0,47}$")) throw new ConfigurationErrorsException("Invalid Cassandra keyspace identifier.");
        }
        public static void Ensure(ISession session, CassandraOptions options)
        {
            ValidateKeyspace(options.Keyspace);
            if (!Regex.IsMatch(options.LocalDatacenter ?? "", "^[A-Za-z][A-Za-z0-9_-]{0,47}$")) throw new ConfigurationErrorsException("Invalid Cassandra datacenter identifier.");
            session.Execute("CREATE KEYSPACE IF NOT EXISTS " + options.Keyspace + " WITH replication = {'class':'NetworkTopologyStrategy','" + options.LocalDatacenter + "':" + options.ReplicationFactor + "}");
            foreach (var table in new[] { "product_views_by_user_month", "search_history_by_user_month", "user_actions_by_user_month", "user_actions_by_type_month" })
            {
                var partition = table == "user_actions_by_type_month" ? "actor_id, action_type, month_bucket" : "actor_id, month_bucket";
                session.Execute("CREATE TABLE IF NOT EXISTS " + options.Keyspace + "." + table + " (actor_id text, month_bucket int, occurred_at timestamp, event_id uuid, customer_id int, action_type text, product_id int, product_name text, search_term text, result_count int, quantity int, resource_id text, route text, PRIMARY KEY ((" + partition + "), occurred_at, event_id)) WITH CLUSTERING ORDER BY (occurred_at DESC, event_id DESC) AND default_time_to_live = " + (options.RetentionDays * 86400) + " AND compaction = {'class':'TimeWindowCompactionStrategy','compaction_window_unit':'DAYS','compaction_window_size':'1'}");
            }
        }
    }
}
