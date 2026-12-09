using System;
using System.Linq;
using DoAnWeb.Infrastructure;
using DoAnWeb.Models;
using Newtonsoft.Json;
using StackExchange.Redis;

namespace DoAnWeb.Repositories
{
    public sealed class RedisCartSnapshot
    {
        public ShoppingCart Cart { get; set; }
        public string Value { get; set; }
    }

    public sealed class RedisCartRepository
    {
        private readonly IDatabase database;
        private readonly string prefix;
        private readonly TimeSpan lifetime;
        public RedisCartRepository() : this(RedisConnection.Database, RedisConnection.Prefix, RedisConnection.CartLifetime) { }
        public RedisCartRepository(IDatabase database, string prefix, TimeSpan lifetime)
        {
            this.database = database; this.prefix = prefix; this.lifetime = lifetime;
        }
        private RedisKey Key(string owner) => prefix + "cart:" + owner;

        public RedisCartSnapshot Load(string owner)
        {
            var value = database.StringGet(Key(owner));
            if (value.HasValue) database.KeyExpire(Key(owner), lifetime);
            return new RedisCartSnapshot
            {
                Value = value.HasValue ? (string)value : null,
                Cart = value.HasValue ? JsonConvert.DeserializeObject<ShoppingCart>(value) : new ShoppingCart()
            };
        }

        public string Save(string owner, ShoppingCart cart, string expectedValue)
        {
            var value = JsonConvert.SerializeObject(cart);
            var transaction = database.CreateTransaction();
            transaction.AddCondition(expectedValue == null ? Condition.KeyNotExists(Key(owner)) : Condition.StringEqual(Key(owner), expectedValue));
            var write = transaction.StringSetAsync(Key(owner), value, lifetime);
            if (!transaction.Execute())
                throw new InvalidOperationException("Giỏ hàng vừa được cập nhật ở cửa sổ khác. Vui lòng tải lại và thử lại.");
            write.GetAwaiter().GetResult();
            return value;
        }

        public void ImportSession(string owner, string sessionId, ShoppingCart legacy)
        {
            RedisKey marker = prefix + "cart-migration:" + owner + ":" + RedisConnection.Hash(sessionId);
            for (var retry = 0; retry < 5; retry++)
            {
                if (database.KeyExists(marker)) return;
                var current = Load(owner);
                foreach (var item in legacy.Items ?? new System.Collections.Generic.List<CartItem>())
                {
                    // Keep product/color variants and quantities from both carts.
                    var existing = current.Cart.Items.FirstOrDefault(i => i.ProductId == item.ProductId && i.Color == item.Color);
                    if (existing == null) current.Cart.Items.Add(item);
                    else existing.Quantity += item.Quantity;
                }
                var transaction = database.CreateTransaction();
                transaction.AddCondition(Condition.KeyNotExists(marker));
                transaction.AddCondition(current.Value == null ? Condition.KeyNotExists(Key(owner)) : Condition.StringEqual(Key(owner), current.Value));
                var write = transaction.StringSetAsync(Key(owner), JsonConvert.SerializeObject(current.Cart), lifetime);
                var mark = transaction.StringSetAsync(marker, "1", lifetime);
                if (!transaction.Execute()) continue;
                write.GetAwaiter().GetResult(); mark.GetAwaiter().GetResult();
                return;
            }
            throw new InvalidOperationException("Giỏ hàng đang được cập nhật. Vui lòng thử lại.");
        }

        public RedisCartSnapshot CompleteCheckout(string owner, int orderId, ShoppingCart ordered)
        {
            RedisKey marker = prefix + "cart-checkout:" + owner + ":" + orderId;
            for (var retry = 0; retry < 5; retry++)
            {
                if (database.KeyExists(marker)) return Load(owner);
                var current = Load(owner);
                foreach (var item in ordered.Items)
                {
                    var existing = current.Cart.Items.FirstOrDefault(i => i.ProductId == item.ProductId && i.Color == item.Color);
                    if (existing == null) continue;
                    existing.Quantity -= item.Quantity;
                    if (existing.Quantity <= 0) current.Cart.Items.Remove(existing);
                }
                var value = JsonConvert.SerializeObject(current.Cart);
                var transaction = database.CreateTransaction();
                transaction.AddCondition(Condition.KeyNotExists(marker));
                transaction.AddCondition(current.Value == null ? Condition.KeyNotExists(Key(owner)) : Condition.StringEqual(Key(owner), current.Value));
                var write = transaction.StringSetAsync(Key(owner), value, lifetime);
                var mark = transaction.StringSetAsync(marker, "1", lifetime);
                if (!transaction.Execute()) continue;
                write.GetAwaiter().GetResult(); mark.GetAwaiter().GetResult();
                return new RedisCartSnapshot { Cart = current.Cart, Value = value };
            }
            throw new InvalidOperationException("Giỏ hàng đang được cập nhật. Vui lòng tải lại.");
        }
    }
}
