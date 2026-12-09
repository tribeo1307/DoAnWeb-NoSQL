using System;
using DoAnWeb.Infrastructure;
using Newtonsoft.Json;
using StackExchange.Redis;

namespace DoAnWeb.Repositories
{
    public sealed class RedisProductCacheRepository
    {
        private readonly IDatabase database;
        private readonly string prefix;
        private readonly TimeSpan lifetime;
        public RedisProductCacheRepository() : this(RedisConnection.Database, RedisConnection.Prefix, RedisConnection.ProductLifetime) { }
        public RedisProductCacheRepository(IDatabase database, string prefix, TimeSpan lifetime)
        { this.database = database; this.prefix = prefix; this.lifetime = lifetime; }
        public string Generation() => database.StringGet(prefix + "products:generation").ToString();
        private RedisKey Key(int id, string generation) => prefix + "product:" + (string.IsNullOrEmpty(generation) ? "initial" : generation) + ":" + id;
        public T Get<T>(int id, string generation) where T : class
        {
            var value = database.StringGet(Key(id, generation));
            return value.HasValue ? JsonConvert.DeserializeObject<T>(value) : null;
        }
        public void Set<T>(int id, string generation, T value) => database.StringSet(Key(id, generation), JsonConvert.SerializeObject(value), lifetime);
        public void Invalidate() => database.StringSet(prefix + "products:generation", Guid.NewGuid().ToString("N"));
    }
}
