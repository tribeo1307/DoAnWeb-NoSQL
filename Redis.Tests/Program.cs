using System;
using System.Collections;
using System.Collections.Generic;
using System.Configuration;
using System.Data.Entity;
using System.Linq;
using System.Threading;
using System.Web;
using DoAnWeb;
using DoAnWeb.Infrastructure;
using DoAnWeb.Models;
using DoAnWeb.Repositories;
using DoAnWeb.Services;
using StackExchange.Redis;

internal static class Program
{
    private static int checks;
    internal static void Check(bool condition, string name)
    {
        if (!condition) throw new Exception("FAIL: " + name);
        checks++; Console.WriteLine("PASS: " + name);
    }
    private static CartItem Item(int id, int quantity, string color = "") => new CartItem
    { ProductId = id, ProductName = "Sản phẩm tiếng Việt", ProductImage = "sample.png", Price = 123456.78m, Quantity = quantity, Color = color };

    private static int Main(string[] args)
    {
        var prefix = RedisConnection.Prefix;
        if (!prefix.StartsWith("DoAnWeb:redis_tests:", StringComparison.Ordinal)) throw new Exception("Tests require an isolated Redis prefix.");
        try
        {
            if (args.Length == 3 && args[0] == "--http") HttpTests.Run(args[1], args[2]);
            else Run();
            Console.WriteLine("SUCCESS: " + checks + " Redis assertions.");
            return 0;
        }
        catch (Exception ex) { Console.Error.WriteLine(ex); return 1; }
        finally
        {
            // Only remove this run's keys, never FLUSHDB/FLUSHALL or application keys.
            var connection = ConnectionMultiplexer.Connect(ConfigurationManager.ConnectionStrings["Redis"].ConnectionString);
            using (connection)
            {
                foreach (var endpoint in connection.GetEndPoints())
                {
                    var keys = connection.GetServer(endpoint).Keys(pattern: prefix + "*").ToArray();
                    if (keys.Length > 0) connection.GetDatabase().KeyDelete(keys);
                }
            }
        }
    }

    private static void Run()
    {
        var database = RedisConnection.Database;
        var prefix = RedisConnection.Prefix;
        Check(database.Ping() < TimeSpan.FromSeconds(3), "real Redis responds using net472 driver");
        var carts = new RedisCartRepository(database, prefix, TimeSpan.FromDays(7));
        var initial = carts.Load("customer:101");
        Check(initial.Value == null && initial.Cart.IsEmpty(), "new customer has an empty cart");
        initial.Cart.AddItem(Item(31, 2, "Đỏ")); initial.Cart.AddItem(Item(31, 1, "Xanh"));
        var first = carts.Save("customer:101", initial.Cart, initial.Value);
        var reloaded = carts.Load("customer:101");
        Check(reloaded.Cart.Items.Count == 2 && reloaded.Cart.GetTotalQuantity() == 3, "cart preserves product/color variants and quantities");
        Check(reloaded.Cart.GetTotal() == 370370.34m && reloaded.Cart.Items[0].ProductName == "Sản phẩm tiếng Việt", "cart preserves decimal totals and Vietnamese");
        var ttl = database.KeyTimeToLive(prefix + "cart:customer:101");
        Check(ttl > TimeSpan.FromDays(6.9) && ttl <= TimeSpan.FromDays(7), "cart has seven-day TTL");
        database.KeyExpire(prefix + "cart:customer:101", TimeSpan.FromSeconds(10)); carts.Load("customer:101");
        Check(database.KeyTimeToLive(prefix + "cart:customer:101") > TimeSpan.FromDays(6.9), "reading cart renews inactivity TTL");
        Check(carts.Load("customer:102").Cart.IsEmpty(), "customer keys are isolated");
        reloaded.Cart.UpdateQuantity(31, 4, "Đỏ"); carts.Save("customer:101", reloaded.Cart, first);
        var staleRejected = false;
        try { carts.Save("customer:101", new ShoppingCart(), first); } catch (InvalidOperationException) { staleRejected = true; }
        Check(staleRejected && carts.Load("customer:101").Cart.GetTotalQuantity() == 5, "stale write cannot overwrite another window's update");
        var checkoutCart = new ShoppingCart(); checkoutCart.AddItem(Item(31, 4, "Đỏ")); checkoutCart.AddItem(Item(32, 1, "Xanh"));
        carts.Save("customer:checkout", checkoutCart, null);
        var ordered = new ShoppingCart(); ordered.AddItem(Item(31, 2, "Đỏ"));
        var remaining = carts.CompleteCheckout("customer:checkout", 90001, ordered);
        Check(remaining.Cart.GetTotalQuantity() == 3 && remaining.Cart.GetItem(31, "Đỏ").Quantity == 2, "checkout retains quantities and variants added from another session");
        Check(carts.CompleteCheckout("customer:checkout", 90001, ordered).Cart.GetTotalQuantity() == 3, "checkout cleanup is idempotent per SQL order");
        var legacy = new ShoppingCart(); legacy.AddItem(Item(31, 2, "Đỏ")); legacy.AddItem(Item(32, 1));
        carts.ImportSession("customer:101", "old-session", legacy);
        Check(carts.Load("customer:101").Cart.GetTotalQuantity() == 8, "legacy Session cart merges with Redis cart");
        carts.ImportSession("customer:101", "old-session", legacy);
        Check(carts.Load("customer:101").Cart.GetTotalQuantity() == 8, "legacy import is idempotent");

        var service = new RedisCartService(carts);
        var context = new TestContext(); context.State["User"] = new UserSessionViewModel { Id = 201 }; context.State["Cart"] = legacy;
        Check(service.Get(context).GetTotalQuantity() == 3 && context.State["Cart"] == null, "service removes Session cart after confirmed Redis import");
        service.Clear(context);
        Check(carts.Load("customer:201").Cart.IsEmpty(), "checkout service clears stored Redis cart");
        var guest = new TestContext();
        var guestCart = service.Get(guest); guestCart.AddItem(Item(31, 2)); service.Save(guest, guestCart);
        guest.ClearRequest(); guest.State["User"] = new UserSessionViewModel { Id = 202 };
        Check(service.Get(guest).GetTotalQuantity() == 2, "guest Redis cart transfers after login");
        guest.ClearRequest();
        Check(service.Get(guest).GetTotalQuantity() == 2, "login transfer does not duplicate cart");
        using (var disconnected = ConnectionMultiplexer.Connect("127.0.0.1:6399,abortConnect=false,connectTimeout=100,syncTimeout=100,connectRetry=0"))
        {
            var unavailableContext = new TestContext(); unavailableContext.State["Cart"] = legacy;
            var failed = false;
            try { new RedisCartService(new RedisCartRepository(disconnected.GetDatabase(), prefix, TimeSpan.FromDays(7))).Get(unavailableContext); }
            catch (RedisException) { failed = true; }
            Check(failed && ReferenceEquals(unavailableContext.State["Cart"], legacy), "Redis failure retains original Session cart for retry");
        }

        var cache = new RedisProductCacheRepository(database, prefix, TimeSpan.FromSeconds(30));
        var generation = cache.Generation();
        Check(cache.Get<CachedProductDetails>(31, generation) == null, "product cache miss");
        cache.Set(31, generation, new CachedProductDetails { Product = new tb_SanPham { Id = 31, TenSanPham = "Điện tử", Gia = 123.45m } });
        Check(cache.Get<CachedProductDetails>(31, generation).Product.Gia == 123.45m, "product cache hit returns snapshot");
        cache.Invalidate();
        Check(cache.Get<CachedProductDetails>(31, cache.Generation()) == null, "catalog generation invalidates previous cache");

        using (var sql = new WebBanHangDienTuEntities())
        {
            var productId = sql.tb_SanPham.Where(p => p.HienThi == true).Select(p => p.Id).First();
            var loader = new ProductCacheService();
            var details = loader.Get(sql, productId);
            var hit = loader.Get(sql, productId);
            Check(details != null && hit.Product.TenSanPham == details.Product.TenSanPham, "real SQL product survives cache miss and hit");
            Check(hit.Product.tb_DanhMuc != null && hit.Product.tb_ThongSo.Count == details.Product.tb_ThongSo.Count, "cached navigation data supports existing detail view");
            var before = cache.Generation();
            using (var transaction = sql.Database.BeginTransaction())
            {
                var tracked = sql.tb_SanPham.Find(productId);
                tracked.MoTa = "__redis_test_rolled_back__";
                sql.SaveChanges();
                Check(cache.Generation() != before, "EF product update invalidates catalog cache automatically");
                transaction.Rollback();
            }
        }

        var secret = Convert.ToBase64String(Enumerable.Range(1, 32).Select(i => (byte)i).ToArray());
        string receivedCode = null; var sent = 0;
        var otpRepository = new RedisOtpRepository(database, prefix, TimeSpan.FromSeconds(300));
        var otp = new PasswordResetService(otpRepository, secret, (email, name, code, minutes) => { receivedCode = code; sent++; });
        const string emailAddress = "otp@example.invalid";
        otp.Request(emailAddress, 301, "Test", "127.0.0.1");
        var otpKey = prefix + "otp:reset:" + RedisConnection.Hash(emailAddress);
        Check(sent == 1 && System.Text.RegularExpressions.Regex.IsMatch(receivedCode, "^[0-9]{6}$"), "CSPRNG OTP contains six digits");
        Check(database.KeyTimeToLive(otpKey) > TimeSpan.FromSeconds(290) && database.KeyTimeToLive(otpKey) <= TimeSpan.FromSeconds(300), "OTP TTL is five minutes");
        Check(database.HashGet(otpKey, "signature") != receivedCode && !database.HashGetAll(otpKey).Any(e => e.Value == receivedCode), "Redis does not contain plaintext OTP");
        otp.Request(emailAddress, 301, "Test", "127.0.0.1");
        Check(sent == 1, "resend cooldown suppresses duplicate email");
        Check(otp.Consume("another@example.invalid", receivedCode) == 0, "OTP cannot reset another email");
        Check(otp.Consume(emailAddress.ToUpperInvariant(), receivedCode) == 301, "valid OTP returns linked SQL account ID");
        Check(otp.Consume(emailAddress, receivedCode) == 0 && !database.KeyExists(otpKey), "consumed OTP cannot be replayed");
        otp.Request("attempts@example.invalid", 302, "Test", "127.0.0.1");
        var valid = receivedCode; var wrong = valid == "000000" ? "111111" : "000000";
        for (var i = 0; i < 5; i++) Check(otp.Consume("attempts@example.invalid", wrong) == 0, "wrong OTP rejected (attempt " + (i + 1) + ")");
        Check(otp.Consume("attempts@example.invalid", valid) == 0, "five wrong attempts invalidate OTP");
        var expiry = new PasswordResetService(new RedisOtpRepository(database, prefix, TimeSpan.FromSeconds(1)), secret, (email, name, code, minutes) => receivedCode = code);
        expiry.Request("expiry@example.invalid", 303, "Test", "127.0.0.2"); Thread.Sleep(1200);
        Check(expiry.Consume("expiry@example.invalid", receivedCode) == 0, "expired OTP rejected by real Redis TTL");
        var smtpFailure = new PasswordResetService(otpRepository, secret, (email, name, code, minutes) => { throw new InvalidOperationException("SMTP test failure"); });
        var sendFailed = false;
        try { smtpFailure.Request("smtp-failure@example.invalid", 304, "Test", "127.0.0.3"); } catch (InvalidOperationException) { sendFailed = true; }
        Check(sendFailed && !database.KeyExists(prefix + "otp:reset:" + RedisConnection.Hash("smtp-failure@example.invalid")), "SMTP failure cancels newly issued OTP");
        var beforeUnknown = sent; otp.Request("unknown@example.invalid", 0, null, "127.0.0.4");
        Check(sent == beforeUnknown, "unregistered account does not receive an OTP email");
        var limitRepo = new RedisOtpRepository(database, prefix + "limits:", TimeSpan.FromSeconds(300), 1);
        for (var i = 0; i < 20; i++) Check(limitRepo.Issue("ip-limit-" + i, 301, "signature", "single-ip"), "IP request within hourly limit " + (i + 1));
        Check(!limitRepo.Issue("ip-limit-blocked", 301, "signature", "single-ip"), "IP hourly OTP limit blocks further requests");
    }

    private sealed class TestSession : HttpSessionStateBase
    {
        private readonly Dictionary<string, object> values = new Dictionary<string, object>();
        private readonly string id = Guid.NewGuid().ToString("N");
        public override object this[string name] { get { object value; return values.TryGetValue(name, out value) ? value : null; } set { values[name] = value; } }
        public override string SessionID => id;
        public override void Remove(string name) { values.Remove(name); }
    }
    private sealed class TestContext : HttpContextBase
    {
        public readonly TestSession State = new TestSession(); private readonly Hashtable items = new Hashtable();
        public override HttpSessionStateBase Session => State;
        public override IDictionary Items => items;
        public void ClearRequest() { items.Clear(); }
    }
}
