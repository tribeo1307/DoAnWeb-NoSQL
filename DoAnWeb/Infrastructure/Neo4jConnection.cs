using System;
using System.Configuration;
using System.Data.Common;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;
using Neo4j.Driver;

namespace DoAnWeb.Infrastructure
{
    public sealed class Neo4jOptions
    {
        public string ConnectionString { get; set; }
        public string Dataset { get; set; } = "doanweb";
        public int TimeoutMilliseconds { get; set; } = 1500;
        public static bool Enabled => !string.Equals(ConfigurationManager.AppSettings["Neo4j.Enabled"], "false", StringComparison.OrdinalIgnoreCase);
        public static Neo4jOptions FromConfiguration() => new Neo4jOptions
        {
            ConnectionString = ConfigurationManager.ConnectionStrings["Neo4j"]?.ConnectionString,
            Dataset = ConfigurationManager.AppSettings["Neo4j.Dataset"] ?? "doanweb",
            TimeoutMilliseconds = Number("Neo4j.TimeoutMilliseconds", 1500, 200, 30000)
        };
        public static int Number(string key, int fallback, int min, int max)
        {
            int number; return int.TryParse(ConfigurationManager.AppSettings[key], out number) && number >= min && number <= max ? number : fallback;
        }
    }

    public sealed class Neo4jConnection : IDisposable
    {
        private readonly IDriver driver;
        private readonly string database;
        private readonly TimeSpan timeout;
        private readonly SemaphoreSlim schemaLock = new SemaphoreSlim(1, 1);
        private bool schemaReady;
        private long retryAfterTicks;
        public string Dataset { get; }
        public Neo4jConnection(Neo4jOptions options)
        {
            if (!Regex.IsMatch(options.Dataset ?? "", "^[a-z][a-z0-9_]{0,79}$")) throw new ConfigurationErrorsException("Invalid Neo4j dataset.");
            var settings = new DbConnectionStringBuilder { ConnectionString = options.ConnectionString ?? "" };
            object value;
            var address = settings.TryGetValue("Uri", out value) ? Convert.ToString(value) : null;
            Uri uri;
            if (!Uri.TryCreate(address, UriKind.Absolute, out uri) || !Regex.IsMatch(uri.Scheme, "^(bolt|neo4j)(\\+s|\\+ssc)?$")) throw new ConfigurationErrorsException("Invalid Neo4j URI.");
            var username = settings.TryGetValue("Username", out value) ? Convert.ToString(value) : "";
            var password = settings.TryGetValue("Password", out value) ? Convert.ToString(value) : "";
            database = settings.TryGetValue("Database", out value) ? Convert.ToString(value) : "neo4j";
            Dataset = options.Dataset; timeout = TimeSpan.FromMilliseconds(options.TimeoutMilliseconds);
            driver = GraphDatabase.Driver(uri, string.IsNullOrEmpty(username) ? AuthTokens.None : AuthTokens.Basic(username, password), config => config
                .WithConnectionTimeout(timeout).WithConnectionAcquisitionTimeout(timeout).WithMaxTransactionRetryTime(TimeSpan.Zero).WithMaxConnectionPoolSize(10));
        }
        private IAsyncSession Session() => driver.AsyncSession(config => config.WithDatabase(database));
        private void Available()
        {
            if (DateTime.UtcNow.Ticks < Interlocked.Read(ref retryAfterTicks)) throw new InvalidOperationException("Neo4j temporarily unavailable.");
        }
        private void Failed() => Interlocked.Exchange(ref retryAfterTicks, DateTime.UtcNow.AddSeconds(10).Ticks);
        public async Task EnsureSchemaAsync()
        {
            Available();
            if (schemaReady) return;
            await schemaLock.WaitAsync().ConfigureAwait(false);
            try
            {
                if (schemaReady) return;
                var session = Session();
                try
                {
                    foreach (var label in new[] { "Customer", "Product", "Category" })
                    {
                        var cursor = await session.RunAsync("CREATE CONSTRAINT doanweb_" + label.ToLowerInvariant() + "_key IF NOT EXISTS FOR (n:" + label + ") REQUIRE (n.dataset, n.sqlId) IS UNIQUE").ConfigureAwait(false);
                        await cursor.ConsumeAsync().ConfigureAwait(false);
                    }
                    schemaReady = true;
                }
                finally { await session.CloseAsync().ConfigureAwait(false); }
            }
            catch { Failed(); throw; }
            finally { schemaLock.Release(); }
        }
        public async Task<T> ReadAsync<T>(Func<IAsyncQueryRunner, Task<T>> action)
        {
            await EnsureSchemaAsync().ConfigureAwait(false);
            var session = Session();
            try { return await session.ExecuteReadAsync(action, config => config.WithTimeout(timeout)).ConfigureAwait(false); }
            catch { Failed(); throw; }
            finally { await session.CloseAsync().ConfigureAwait(false); }
        }
        public async Task WriteAsync(Func<IAsyncQueryRunner, Task> action)
        {
            await EnsureSchemaAsync().ConfigureAwait(false);
            var session = Session();
            try { await session.ExecuteWriteAsync(action, config => config.WithTimeout(TimeSpan.FromSeconds(30))).ConfigureAwait(false); }
            catch { Failed(); throw; }
            finally { await session.CloseAsync().ConfigureAwait(false); }
        }
        public void Dispose() => driver.Dispose();
    }
}
