using System;
using System.Configuration;
using System.Security.Cryptography;
using System.Text;
using StackExchange.Redis;

namespace DoAnWeb.Infrastructure
{
    public static class RedisConnection
    {
        // Share a multiplexed connection across requests; reconnect after a server restart.
        private static readonly Lazy<ConnectionMultiplexer> Connection = new Lazy<ConnectionMultiplexer>(() =>
        {
            var connectionString = ConfigurationManager.ConnectionStrings["Redis"]?.ConnectionString;
            if (string.IsNullOrWhiteSpace(connectionString))
                throw new ConfigurationErrorsException("Missing Redis connection string.");
            var options = ConfigurationOptions.Parse(connectionString);
            options.AbortOnConnectFail = false;
            options.ConnectRetry = 1;
            return ConnectionMultiplexer.Connect(options);
        });

        public static IDatabase Database => Connection.Value.GetDatabase();
        public static string Prefix => ConfigurationManager.AppSettings["Redis.KeyPrefix"] ?? "DoAnWeb:";
        public static TimeSpan CartLifetime => TimeSpan.FromDays(Number("Redis.CartTtlDays", 7, 1, 90));
        public static TimeSpan ProductLifetime => TimeSpan.FromSeconds(Number("Redis.ProductCacheTtlSeconds", 300, 1, 3600));
        public static TimeSpan OtpLifetime => TimeSpan.FromSeconds(Number("Redis.OtpTtlSeconds", 300, 30, 600));
        public static int Number(string key, int fallback, int min, int max)
        {
            int value;
            return int.TryParse(ConfigurationManager.AppSettings[key], out value) && value >= min && value <= max ? value : fallback;
        }

        public static string Hash(string value)
        {
            using (var algorithm = SHA256.Create())
                return BitConverter.ToString(algorithm.ComputeHash(Encoding.UTF8.GetBytes(value ?? ""))).Replace("-", "").ToLowerInvariant();
        }

        public static void LogUnavailable(Exception exception)
        {
            // Never log connection credentials, OTPs or serialized customer data.
            System.Diagnostics.Trace.TraceWarning("Redis operation unavailable: {0}", exception.GetType().FullName);
        }
    }
}
