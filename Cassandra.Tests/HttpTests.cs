using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Text.RegularExpressions;
using System.Threading;
using System.Xml;
using Cassandra;
using DoAnWeb;
using DoAnWeb.Infrastructure;
using DoAnWeb.Models.NoSql;
using DoAnWeb.Repositories;
using Newtonsoft.Json.Linq;

internal static class HttpTests
{
    private sealed class Reply { public int Status; public string Body; public string Location; }
    private static void Check(bool condition, string label) => Program.Check(condition, "HTTP: " + label);
    private static HttpClient Client(Uri uri) => new HttpClient(new HttpClientHandler { AllowAutoRedirect = false, UseCookies = true, CookieContainer = new CookieContainer() }) { BaseAddress = uri, Timeout = TimeSpan.FromSeconds(60) };
    private static Reply Request(HttpClient client, string path, Dictionary<string, string> form = null)
    {
        using (var response = form == null ? client.GetAsync(path).GetAwaiter().GetResult() : client.PostAsync(path, new FormUrlEncodedContent(form)).GetAwaiter().GetResult())
            return new Reply { Status = (int)response.StatusCode, Body = response.Content.ReadAsStringAsync().GetAwaiter().GetResult(), Location = response.Headers.Location?.ToString() };
    }
    private static Dictionary<string, string> Form(params string[] values)
    {
        var result = new Dictionary<string, string>(); for (var i = 0; i < values.Length; i += 2) result.Add(values[i], values[i + 1]); return result;
    }
    private static string Token(Reply reply)
    {
        var match = Regex.Match(reply.Body, "<input[^>]*name=\"__RequestVerificationToken\"[^>]*value=\"([^\"]+)\"");
        if (!match.Success) throw new Exception("Missing anti-forgery token (status " + reply.Status + ")");
        return WebUtility.HtmlDecode(match.Groups[1].Value);
    }
    private static JObject Json(Reply reply)
    {
        if (reply.Status != 200) throw new Exception("JSON endpoint returned " + reply.Status + ": " + reply.Body.Substring(0, Math.Min(200, reply.Body.Length)));
        return JObject.Parse(reply.Body);
    }
    private static void Login(HttpClient client, string email, string password)
    {
        var page = Request(client, "/Account/Login");
        Check(Request(client, "/Account/Login", Form("__RequestVerificationToken", Token(page), "Email", email, "Password", password)).Status == 302, "existing SQL login succeeds");
    }
    private static void Wait(Func<bool> predicate, string label)
    {
        var until = DateTime.UtcNow.AddSeconds(30);
        do { if (predicate()) { Check(true, label); return; } Thread.Sleep(200); } while (DateTime.UtcNow < until);
        throw new Exception("FAIL: timed out waiting for " + label);
    }
    public static void Run(string url)
    {
        var uri = new Uri(url);
        if (!uri.IsLoopback || uri.Port != 52740) throw new Exception("HTTP tests require isolated preview localhost:52740.");
        var options = Program.Options();
        var suffix = Guid.NewGuid().ToString("N");
        var email = "ht_" + suffix.Substring(0, 16) + "@example.invalid";
        var otherEmail = "ht2_" + suffix.Substring(0, 16) + "@example.invalid";
        var adminEmail = "hta_" + suffix.Substring(0, 16) + "@example.invalid";
        var password = "HistoryPwd_" + suffix;
        var privateMarker = "DO_NOT_LOG_PASSWORD_" + suffix;
        int userId, otherId, adminId, productId;
        using (var sql = new WebBanHangDienTuEntities())
        {
            var user = new tb_TaiKhoan { TenDangNhap = email, Email = email, HoTen = "History Test", MatKhau = password, HoatDong = true, LaQuanTri = false };
            var other = new tb_TaiKhoan { TenDangNhap = otherEmail, Email = otherEmail, HoTen = "History Other", MatKhau = password, HoatDong = true, LaQuanTri = false };
            var admin = new tb_TaiKhoan { TenDangNhap = adminEmail, Email = adminEmail, HoTen = "History Admin", MatKhau = password, HoatDong = true, LaQuanTri = true };
            sql.tb_TaiKhoan.Add(user); sql.tb_TaiKhoan.Add(other); sql.tb_TaiKhoan.Add(admin); sql.SaveChanges();
            userId = user.Id; otherId = other.Id; adminId = admin.Id;
            productId = sql.tb_SanPham.Where(p => p.HienThi == true && p.SoLuong >= 2).Select(p => p.Id).First();
        }
        try
        {
            using (var connection = new CassandraConnection(options))
            using (var guest = Client(uri))
            using (var owner = Client(uri))
            using (var other = Client(uri))
            using (var admin = Client(uri))
            {
                var session = connection.GetSession();
                var service = Program.Service(new CassandraHistoryRepository(connection));
                var local = TimeZoneInfo.ConvertTime(DateTimeOffset.UtcNow, service.TimeZone).Date;
                var from = local.AddDays(-1).ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
                var to = local.AddDays(1).ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
                var scope = "&From=" + from + "&To=" + to;
                var actor = "customer:" + userId;
                Func<string, string, List<HistoryEvent>> read = (kind, target) => Program.ReadAll(service, new HistoryRequest { Kind = kind, From = from, To = to }, target).GetAwaiter().GetResult();
                Check(Request(guest, "/History").Status == 302, "guest history UI redirects to login");
                Check(Request(guest, "/History/Events").Status == 302, "guest cannot read private history JSON");
                var detail = "/SanPham/ChiTietSP/" + productId;
                Check(Request(guest, detail).Status == 200 && Request(guest, detail).Status == 200, "product detail works on Redis cache miss and hit");
                var guestTerm = "HT_GUEST_" + suffix;
                Check(Request(guest, "/Search/Index?q=" + guestTerm).Status == 200, "guest search still works");
                string guestActor = null;
                Wait(() =>
                {
                    var row = session.Execute("SELECT actor_id, search_term FROM " + options.Keyspace + ".search_history_by_user_month LIMIT 100").FirstOrDefault(r => r.GetValue<string>("search_term") == guestTerm);
                    guestActor = row?.GetValue<string>("actor_id"); return guestActor != null;
                }, "guest search is written automatically to Cassandra");
                Check(Regex.IsMatch(guestActor, "^guest:[a-f0-9]{32}$"), "guest events use a separate visitor identifier");
                Wait(() => read("views", guestActor).Count == 2, "both guest cache-miss/cache-hit views share the same visitor");
                Login(owner, email, password); Login(other, otherEmail, password); Login(admin, adminEmail, password);
                Check(Request(owner, detail).Status == 200 && Request(owner, detail).Status == 200, "logged-in product detail renders");
                var ownerTerm = "HT_OWNER_" + suffix;
                Check(Request(owner, "/Search/Index?q=" + ownerTerm).Status == 200, "full search succeeds");
                Check(Request(owner, "/Search/QuickSearch?q=HT_QUICK_" + suffix).Status == 200, "quick search succeeds");
                Check(Request(owner, "/SanPham/Index?search=HT_LEGACY_" + suffix).Status == 200, "legacy search succeeds");
                var payload = "5 < 10 & \"thử\"_" + suffix;
                Check(Request(owner, "/Search/Index?q=" + Uri.EscapeDataString(payload)).Status == 200, "search accepts valid text with HTML-sensitive characters");
                Check((bool)Json(Request(owner, "/GioHang/AddToCart", Form("productId", productId.ToString(), "quantity", "1", "color", "History Test")))["success"], "existing Redis cart add works");
                Check((bool)Json(Request(owner, "/GioHang/UpdateQuantity", Form("productId", productId.ToString(), "quantity", "2", "color", "History Test")))["success"], "existing Redis cart update works");
                Check((bool)Json(Request(owner, "/GioHang/Remove", Form("productId", productId.ToString(), "color", "History Test")))["success"], "existing Redis cart remove works");
                Check(!(bool)Json(Request(owner, "/GioHang/AddToCart", Form("productId", "0", "quantity", "1")))["success"], "failed cart action still reports failure");
                Wait(() => read("actions", actor).Count >= 10, "successful views, searches, login and cart actions are logged");
                var actions = read("actions", actor);
                Check(actions.Count(e => e.ActionType == "cart_add") == 1 && actions.Any(e => e.ActionType == "cart_update") && actions.Any(e => e.ActionType == "cart_remove"), "only successful cart operations enter action history");
                var ownerViews = read("views", actor);
                Check(ownerViews.Count == 2 && ownerViews.All(e => e.ProductId == productId && e.CustomerId == userId), "view history links actual SQL account/product IDs");
                var searches = read("searches", actor);
                Check(searches.Count == 4 && searches.Any(e => e.Route == "/Search/QuickSearch") && searches.Any(e => e.Route == "/SanPham/Index"), "all supported search routes write search history");
                Check(searches.Any(e => e.SearchTerm == ownerTerm && e.ResultCount == 0), "search term and actual SQL result count stored");
                var apiPath = "/History/Events?Kind=actions&PageSize=2" + scope;
                var api = Json(Request(owner, apiPath));
                Check((bool)api["success"] && ((JArray)api["items"]).Count == 2, "authenticated history API returns bounded page");
                Check(api["items"].All(item => (string)item["actorId"] == actor), "default history API is scoped to current customer");
                var next = (string)api["nextCursor"];
                Check(!string.IsNullOrEmpty(next), "API provides a protected next-page token");
                var page2 = Json(Request(owner, apiPath + "&Cursor=" + Uri.EscapeDataString(next)));
                Check(!page2["items"].Select(item => (string)item["eventId"]).Intersect(api["items"].Select(item => (string)item["eventId"])).Any(), "HTTP paging does not duplicate events");
                Check(Request(owner, apiPath + "&Cursor=" + Uri.EscapeDataString(next.Substring(0, next.Length - 4) + "aaaa")).Status == 400, "tampered HTTP paging token rejected");
                Check(Request(other, apiPath + "&Cursor=" + Uri.EscapeDataString(next)).Status == 400, "another account cannot reuse paging state");
                Check(Request(owner, "/History/Events?ActorId=customer:" + otherId + scope).Status == 403, "regular customer cannot query another customer");
                Check(Request(owner, "/History?ActorId=" + guestActor + scope).Status == 403, "regular customer cannot inspect guest history");
                Check(Request(owner, "/History/Events?PageSize=101" + scope).Status == 400, "HTTP page size limit enforced");
                Check(Request(owner, "/History/Events?From=bad-date").Status == 400, "HTTP invalid dates rejected");
                var filtered = Json(Request(owner, "/History/Events?Kind=actions&ActionType=cart_add" + scope));
                Check(((JArray)filtered["items"]).Count == 1 && (int)filtered["items"][0]["productId"] == productId, "HTTP action filter uses correct user/type data");
                var historyUi = Request(owner, "/History?Kind=searches" + scope);
                Check(historyUi.Status == 200 && WebUtility.HtmlDecode(historyUi.Body).Contains("Lịch sử hoạt động") && historyUi.Body.Contains(ownerTerm), "history UI renders Vietnamese and search data");
                Check(!historyUi.Body.Contains(payload) && historyUi.Body.Contains("5 &lt; 10 &amp;"), "history text is HTML-escaped");
                Check(historyUi.Body.Contains("id=\"historyMonth\""), "history UI exposes month/day filters");
                Check(Request(admin, "/History/Events?ActorId=" + actor + scope).Status == 200, "SQL admin can query another customer's history");
                Check(Request(admin, "/History/Events?ActorId=" + guestActor + scope).Status == 200, "SQL admin can query guest history");
                var adminUi = Request(admin, "/History?ActorId=" + actor + scope);
                Check(adminUi.Status == 200 && adminUi.Body.Contains("name=\"ActorId\""), "admin history UI includes actor selector");
                using (var sql = new WebBanHangDienTuEntities()) { sql.tb_TaiKhoan.Find(adminId).LaQuanTri = false; sql.SaveChanges(); }
                Check(Request(admin, "/History/Events?ActorId=" + actor + scope).Status == 403, "SQL admin revocation overrides stale Session privileges");
                using (var sql = new WebBanHangDienTuEntities()) { sql.tb_TaiKhoan.Find(adminId).LaQuanTri = true; sql.SaveChanges(); }
                var badLogin = Request(guest, "/Account/Login");
                Request(guest, "/Account/Login", Form("__RequestVerificationToken", Token(badLogin), "Email", email, "Password", privateMarker));
                var records = session.Execute("SELECT search_term, product_name, resource_id, route FROM " + options.Keyspace + ".user_actions_by_user_month LIMIT 200");
                Check(records.All(row => new[] { "search_term", "product_name", "resource_id", "route" }.All(column => !(row.GetValue<string>(column) ?? "").Contains(privateMarker))), "failed-login password is absent from persisted history");
                Check(Request(owner, "/Account/Logout").Status == 302, "existing logout succeeds");
                Wait(() => read("actions", actor).Any(e => e.ActionType == "logout"), "logout retains account ID before Session.Clear");
                Check(Request(owner, "/History").Status == 302, "logged-out customer cannot read history");
            }
        }
        finally
        {
            using (var sql = new WebBanHangDienTuEntities())
            {
                sql.tb_TaiKhoan.RemoveRange(sql.tb_TaiKhoan.Where(u => (u.Id == userId && u.Email == email) || (u.Id == otherId && u.Email == otherEmail) || (u.Id == adminId && u.Email == adminEmail)));
                sql.SaveChanges();
            }
        }
    }

    public static void RunOffline(string url, string configPath)
    {
        var uri = new Uri(url);
        var path = Path.GetFullPath(configPath);
        var folder = new DirectoryInfo(Path.GetDirectoryName(path));
        var options = Program.Options();
        if (!uri.IsLoopback || uri.Port != 52740 || folder.Name != "http-site" || folder.Parent.Name != "cassandra" || folder.Parent.Parent.Name != ".task-artifacts")
            throw new Exception("Offline test requires the isolated Cassandra preview.");
        var original = File.ReadAllBytes(path);
        var document = new XmlDocument(); document.Load(path);
        if (document.SelectSingleNode("/configuration/appSettings/add[@key='Cassandra.Keyspace']/@value")?.Value != options.Keyspace)
            throw new Exception("Preview keyspace does not match the private test keyspace.");
        var suffix = Guid.NewGuid().ToString("N");
        var email = "hto_" + suffix.Substring(0, 16) + "@example.invalid";
        var password = "Offline_" + suffix;
        var term = "HT_OFFLINE_" + suffix;
        int userId = 0, productId;
        try
        {
            using (var sql = new WebBanHangDienTuEntities())
            {
                var user = new tb_TaiKhoan { TenDangNhap = email, Email = email, HoTen = "History Offline", MatKhau = password, HoatDong = true, LaQuanTri = false };
                sql.tb_TaiKhoan.Add(user); sql.SaveChanges(); userId = user.Id;
                productId = sql.tb_SanPham.Where(p => p.HienThi == true).Select(p => p.Id).First();
            }
            document.SelectSingleNode("/configuration/connectionStrings/add[@name='Cassandra']/@connectionString").Value = "Contact Points=127.0.0.1;Port=39042";
            document.SelectSingleNode("/configuration/appSettings/add[@key='Cassandra.TimeoutMilliseconds']/@value").Value = "250";
            document.Save(path);
            using (var client = Client(uri))
            {
                Wait(() => Request(client, "/").Status == 200, "home remains available when Cassandra is unreachable");
                Login(client, email, password);
                Check(Request(client, "/SanPham/ChiTietSP/" + productId).Status == 200, "product detail remains available during Cassandra outage");
                Check(Request(client, "/Search/Index?q=" + term).Status == 200, "SQL product search remains available during Cassandra outage");
                Check(Request(client, "/GioHang/GetCartCount").Status == 200, "Redis cart remains available during Cassandra outage");
                var unavailable = Request(client, "/History/Events");
                Check(unavailable.Status == 503 && !unavailable.Body.Contains("39042") && !unavailable.Body.Contains("StackTrace"), "history API returns a generic 503 during outage");
                var unavailableUi = Request(client, "/History");
                Check(unavailableUi.Status == 503 && WebUtility.HtmlDecode(unavailableUi.Body).Contains("Tạm thời chưa tải được lịch sử"), "history UI displays a readable temporary error");
                var outbox = Path.Combine(folder.FullName, "App_Data", "CassandraOutbox");
                Check(Directory.GetFiles(outbox, "*.json").Any(file => File.ReadAllText(file).Contains(term)), "history is preserved in durable outbox while offline");
            }
            File.WriteAllBytes(path, original);
            using (var restarted = Client(uri)) Wait(() => Request(restarted, "/").Status == 200, "website restarts after restoring Cassandra connection");
            using (var connection = new CassandraConnection(options))
            {
                var service = Program.Service(new CassandraHistoryRepository(connection));
                var day = TimeZoneInfo.ConvertTime(DateTimeOffset.UtcNow, service.TimeZone).Date;
                Func<List<HistoryEvent>> read = () => Program.ReadAll(service, new HistoryRequest { Kind = "searches", From = day.AddDays(-1).ToString("yyyy-MM-dd"), To = day.AddDays(1).ToString("yyyy-MM-dd") }, "customer:" + userId).GetAwaiter().GetResult();
                Wait(() => read().Any(e => e.SearchTerm == term), "buffered history automatically reaches Cassandra after recovery");
                Check(read().Count(e => e.SearchTerm == term) == 1, "outbox replay does not duplicate the search event");
            }
        }
        finally
        {
            File.WriteAllBytes(path, original);
            if (userId != 0) using (var sql = new WebBanHangDienTuEntities())
            {
                sql.tb_TaiKhoan.RemoveRange(sql.tb_TaiKhoan.Where(u => u.Id == userId && u.Email == email)); sql.SaveChanges();
            }
        }
    }
}
