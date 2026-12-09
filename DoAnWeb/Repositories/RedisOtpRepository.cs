using System;
using DoAnWeb.Infrastructure;
using StackExchange.Redis;

namespace DoAnWeb.Repositories
{
    public sealed class RedisOtpRepository
    {
        private readonly IDatabase database;
        private readonly string prefix;
        private readonly TimeSpan lifetime;
        private readonly int cooldownSeconds;
        private readonly int maxAttempts;
        public RedisOtpRepository() : this(RedisConnection.Database, RedisConnection.Prefix, RedisConnection.OtpLifetime) { }
        public RedisOtpRepository(IDatabase database, string prefix, TimeSpan lifetime, int cooldownSeconds = 60, int maxAttempts = 5)
        {
            this.database = database; this.prefix = prefix; this.lifetime = lifetime;
            this.cooldownSeconds = cooldownSeconds; this.maxAttempts = maxAttempts;
        }
        private string Key(string email) => prefix + "otp:reset:" + RedisConnection.Hash(email);

        public bool Issue(string email, int customerId, string signature, string clientIp)
        {
            // Issue, TTL and email/IP limits are atomic across all web workers.
            const string script = @"
                if redis.call('EXISTS', KEYS[2]) == 1 then return 0 end
                if tonumber(redis.call('GET', KEYS[3]) or '0') >= 5 then return 0 end
                if tonumber(redis.call('GET', KEYS[4]) or '0') >= 20 then return 0 end
                for i=3,4 do
                    if redis.call('INCR', KEYS[i]) == 1 then redis.call('EXPIRE', KEYS[i], 3600) end
                end
                redis.call('HSET', KEYS[1], 'signature', ARGV[1], 'customerId', ARGV[2], 'attempts', 0)
                redis.call('EXPIRE', KEYS[1], ARGV[3])
                redis.call('SET', KEYS[2], '1', 'EX', ARGV[4])
                return 1";
            return (int)database.ScriptEvaluate(script,
                new RedisKey[] { Key(email), Key(email) + ":cooldown", Key(email) + ":hour", prefix + "otp:ip:" + RedisConnection.Hash(clientIp) },
                new RedisValue[] { signature, customerId, (int)lifetime.TotalSeconds, cooldownSeconds }) == 1;
        }

        public int Consume(string email, string signature)
        {
            const string script = @"
                local expected = redis.call('HGET', KEYS[1], 'signature')
                if not expected then return 0 end
                if expected ~= ARGV[1] then
                    if redis.call('HINCRBY', KEYS[1], 'attempts', 1) >= tonumber(ARGV[2]) then redis.call('DEL', KEYS[1]) end
                    return 0
                end
                local customer = tonumber(redis.call('HGET', KEYS[1], 'customerId') or '0')
                redis.call('DEL', KEYS[1])
                return customer";
            return (int)database.ScriptEvaluate(script, new RedisKey[] { Key(email) }, new RedisValue[] { signature, maxAttempts });
        }

        public void Cancel(string email, string signature)
        {
            database.ScriptEvaluate("if redis.call('HGET', KEYS[1], 'signature') == ARGV[1] then return redis.call('DEL', KEYS[1]) end return 0",
                new RedisKey[] { Key(email) }, new RedisValue[] { signature });
        }
    }
}
