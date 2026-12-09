using System;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Text.RegularExpressions;
using System.Threading;
using System.Xml;
using DoAnWeb;
using DoAnWeb.Infrastructure;
using DoAnWeb.Models.NoSql;
using DoAnWeb.Repositories;
using DoAnWeb.Services;
using MongoDB.Driver;
using Newtonsoft.Json.Linq;

internal static class HttpTests
{
    private sealed class Reply { public int Status; public string Body, Cache; }
    private static void Check(bool value, string label) => Program.Check(value, "HTTP: " + label);
    private static HttpClient Client(string url)
    {
        var uri = new Uri(url); if (!uri.IsLoopback || uri.Port != 52740) throw new Exception("Only isolated preview localhost:52740 is allowed.");
        return new HttpClient(new HttpClientHandler { AllowAutoRedirect = false, UseCookies = true, CookieContainer = new CookieContainer() }) { BaseAddress = uri, Timeout = TimeSpan.FromSeconds(60) };
    }
    private static Reply Request(HttpClient client, string path, Dictionary<string, string> form = null)
    {
        using (var response = form == null ? client.GetAsync(path).GetAwaiter().GetResult() : client.PostAsync(path, new FormUrlEncodedContent(form)).GetAwaiter().GetResult())
            return new Reply { Status = (int)response.StatusCode, Body = response.Content.ReadAsStringAsync().GetAwaiter().GetResult(), Cache = response.Headers.CacheControl?.ToString() ?? "" };
    }
    private static Dictionary<string, string> Form(params string[] values) { var form = new Dictionary<string, string>(); for (var i = 0; i < values.Length; i += 2) form.Add(values[i], values[i + 1]); return form; }
    private static string Token(Reply page)
    {
        var match = Regex.Match(page.Body, "<input[^>]*name=\"__RequestVerificationToken\"[^>]*value=\"([^\"]+)\""); if (!match.Success) throw new Exception("Missing CSRF token: HTTP " + page.Status);
        return WebUtility.HtmlDecode(match.Groups[1].Value);
    }
    private static void Login(HttpClient client, string email, string password) => Check(Request(client, "/Account/Login", Form("__RequestVerificationToken", Token(Request(client, "/Account/Login")), "Email", email, "Password", password)).Status == 302, "existing SQL account login works");
    private static List<int> Ids(Reply reply) => Regex.Matches(reply.Body, "data-recommended-product=\"(\\d+)\"").Cast<Match>().Select(m => int.Parse(m.Groups[1].Value)).ToList();
    private static void Wait(Func<bool> predicate, string label)
    {
        var until = DateTime.UtcNow.AddSeconds(45); do { if (predicate()) { Check(true, label); return; } Thread.Sleep(250); } while (DateTime.UtcNow < until);
        throw new Exception("FAIL: timed out waiting for " + label);
    }
    private static IMongoCollection<ProductReviewDocument> Reviews() => new MongoClient(ConfigurationManager.ConnectionStrings["MongoDB"].ConnectionString).GetDatabase(ConfigurationManager.AppSettings["MongoDB.DatabaseName"]).GetCollection<ProductReviewDocument>("product_reviews");
    public static void Run(string url)
    {
        var suffix = Guid.NewGuid().ToString("N"); var tag = "graph-http-test-" + suffix; var email = "ng_" + suffix.Substring(0, 16) + "@example.invalid"; var peerEmail = "ngp_" + suffix.Substring(0, 16) + "@example.invalid"; var password = "GraphPwd_" + suffix;
        var users = new List<int>(); var products = new List<int>(); var categories = new List<int>(); var orders = new List<int>();
        try
        {
            using (var sql = new WebBanHangDienTuEntities())
            {
                foreach (var address in new[] { email, peerEmail }) { var u = new tb_TaiKhoan { TenDangNhap = address, Email = address, HoTen = "Graph Test", MatKhau = password, HoatDong = true, LaQuanTri = address == peerEmail }; sql.tb_TaiKhoan.Add(u); sql.SaveChanges(); users.Add(u.Id); }
                foreach (var name in new[] { "A", "B" }) { var c = new tb_DanhMuc { TenDanhMuc = tag + name, BiDanh = tag + name, HienThi = true }; sql.tb_DanhMuc.Add(c); sql.SaveChanges(); categories.Add(c.Id); }
                for (var i = 0; i < 4; i++) { var p = new tb_SanPham { TenSanPham = i == 1 ? "Điện trở <script>alert(1)</script>" : tag + i, BiDanh = tag + i, MaSanPham = "NG" + suffix.Substring(0, 8) + i, DanhMucId = i == 2 ? categories[1] : categories[0], Gia = 123456 + i, SoLuong = 20, HienThi = true, NgayTao = DateTime.Now, LuotXem = 0 }; sql.tb_SanPham.Add(p); sql.SaveChanges(); products.Add(p.Id); }
                for (var i = 0; i < 2; i++) { var o = new tb_DonHang { MaDonHang = "NG" + suffix.Substring(0, 12) + i, Email = i == 0 ? email : peerEmail, TenKhachHang = "Graph Test", SoDienThoai = "0900000000", DiaChi = "Local test fixture", TaiKhoanId = users[i], TrangThai = i == 0 ? 2 : 5, TongTien = 123456, SoLuongSanPham = 1, NgayTao = DateTime.Now }; sql.tb_DonHang.Add(o); sql.SaveChanges(); orders.Add(o.Id); }
                sql.tb_ChiTietDonHang.Add(new tb_ChiTietDonHang { DonHangId = orders[0], SanPhamId = products[3], Gia = 123456, SoLuong = 1 });
                foreach (var index in new[] { 0, 2 }) sql.tb_ChiTietDonHang.Add(new tb_ChiTietDonHang { DonHangId = orders[1], SanPhamId = products[index], Gia = 123456, SoLuong = 1 }); sql.SaveChanges();
            }
            using (var connection = new Neo4jConnection(Program.Options()))
            using (var guest = Client(url))
            using (var owner = Client(url))
            using (var admin = Client(url))
            {
                var repository = new Neo4jProductGraphRepository(connection); repository.SynchronizeAsync(new GraphSnapshotSource().Read()).GetAwaiter().GetResult();
                Check(Program.Count(connection, "(:Customer {dataset:$dataset,sqlId:" + users[1] + "})-[:PURCHASED]->()").GetAwaiter().GetResult() == 2, "confirmed/completed SQL orders become PURCHASED relationships");
                Check(Request(guest, "/Recommendations/ForProduct?productId=0").Status == 400, "invalid product ID rejected");
                Check(Request(guest, "/Recommendations/ForProduct?productId=" + products[0] + "&count=9").Status == 400, "HTTP recommendation count bounded");
                Check(Request(guest, "/Recommendations/ForProduct?productId=2147483647").Status == 404, "missing SQL product returns 404");
                var detailPath = "/SanPham/ChiTietSP/" + products[0]; var detail = Request(guest, detailPath);
                Check(detail.Status == 200 && WebUtility.HtmlDecode(detail.Body).Contains("Sản phẩm gợi ý cho bạn") && detail.Body.Contains("/Recommendations/ForProduct"), "detail contains Vietnamese recommendation section and loader");
                var endpoint = "/Recommendations/ForProduct?productId=" + products[0]; var publicPanel = Request(guest, endpoint);
                Check(publicPanel.Status == 200 && Ids(publicPanel).Contains(products[2]), "guest receives graph-connected cross-category product");
                Check(publicPanel.Cache.Contains("no-store"), "personal recommendations cannot enter shared response cache");
                Check(!publicPanel.Body.Contains("<script>alert(1)</script>") && publicPanel.Body.Contains("&lt;script&gt;"), "SQL product name is HTML-escaped in cards");
                Check(Ids(publicPanel).Distinct().Count() == Ids(publicPanel).Count && !Ids(publicPanel).Contains(products[0]), "recommendations contain no duplicates or current product");
                Login(owner, email, password); var ownerPanel = Request(owner, endpoint);
                Check(!Ids(ownerPanel).Contains(products[3]), "customer recommendations exclude actual SQL purchases");
                Check(Ids(Request(owner, endpoint + "&customerId=" + users[1])).SequenceEqual(Ids(ownerPanel)), "request cannot select another recommendation account");
                Request(owner, detailPath); Request(owner, detailPath);
                Wait(() => Program.Count(connection, "(:Customer {dataset:$dataset,sqlId:" + users[0] + "})-[:VIEWED]->(:Product {sqlId:" + products[0] + "})").GetAwaiter().GetResult() == 1, "cache-miss/cache-hit views automatically update one Neo4j relationship");
                var token = Token(Request(owner, detailPath));
                var created = JObject.Parse(Request(owner, "/ProductFeedback/CreateReview", Form("__RequestVerificationToken", token, "productId", products[2].ToString(), "rating", "5", "content", tag, "authorName", "Graph Test")).Body);
                Check((bool)created["success"], "existing Mongo review creation works"); var reviewId = (string)created["item"]["Id"];
                repository.SynchronizeAsync(new GraphSnapshotSource().Read()).GetAwaiter().GetResult();
                Check(Program.Count(connection, "(:Customer {dataset:$dataset,sqlId:" + users[0] + "})-[r:REVIEWED]->(:Product {sqlId:" + products[2] + "})", "r.rating=5").GetAwaiter().GetResult() == 1, "Mongo review becomes REVIEWED with real SQL IDs");
                Check((bool)JObject.Parse(Request(owner, "/ProductFeedback/UpdateReview", Form("__RequestVerificationToken", token, "id", reviewId, "content", tag, "rating", "2")).Body)["success"], "existing Mongo review rating update works");
                repository.SynchronizeAsync(new GraphSnapshotSource().Read()).GetAwaiter().GetResult();
                Check(Program.Count(connection, "(:Customer {dataset:$dataset,sqlId:" + users[0] + "})-[r:REVIEWED]->(:Product {sqlId:" + products[2] + "})", "r.rating=2").GetAwaiter().GetResult() == 1, "Mongo rating change updates the existing graph relationship");
                Login(admin, peerEmail, password);
                var adminToken = Token(Request(admin, detailPath));
                Check((bool)JObject.Parse(Request(admin, "/ProductFeedback/UpdateReview", Form("__RequestVerificationToken", adminToken, "id", reviewId, "content", tag, "rating", "2", "isVisible", "false")).Body)["success"], "existing SQL admin can moderate Mongo review visibility");
                repository.SynchronizeAsync(new GraphSnapshotSource().Read()).GetAwaiter().GetResult();
                Check(Program.Count(connection, "(:Customer {dataset:$dataset,sqlId:" + users[0] + "})-[:REVIEWED]->(:Product {sqlId:" + products[2] + "})").GetAwaiter().GetResult() == 0, "hidden Mongo review disappears from graph");
                using (var sql = new WebBanHangDienTuEntities()) { sql.tb_DonHang.Find(orders[1]).TrangThai = -1; sql.SaveChanges(); }
                repository.SynchronizeAsync(new GraphSnapshotSource().Read()).GetAwaiter().GetResult();
                Check(Program.Count(connection, "(:Customer {dataset:$dataset,sqlId:" + users[1] + "})-[:PURCHASED]->()").GetAwaiter().GetResult() == 0, "cancelled SQL order no longer contributes graph purchases");
                using (var sql = new WebBanHangDienTuEntities()) { sql.tb_SanPham.Find(products[1]).HienThi = false; sql.tb_SanPham.Find(products[2]).SoLuong = 0; sql.SaveChanges(); }
                var fresh = Ids(Request(owner, endpoint)); Check(!fresh.Contains(products[1]) && !fresh.Contains(products[2]), "SQL revalidation immediately blocks stale graph visibility and stock");
                Check(Request(owner, "/Recommendations/ForProduct?productId=" + products[1]).Status == 404, "hidden source product returns 404");
            }
        }
        finally
        {
            if (products.Count > 0) Reviews().DeleteMany(review => products.Contains(review.ProductId));
            using (var sql = new WebBanHangDienTuEntities())
            {
                sql.tb_ChiTietDonHang.RemoveRange(sql.tb_ChiTietDonHang.Where(line => orders.Contains(line.DonHangId))); sql.SaveChanges();
                sql.tb_DonHang.RemoveRange(sql.tb_DonHang.Where(o => orders.Contains(o.Id) && (o.Email == email || o.Email == peerEmail))); sql.SaveChanges();
                sql.tb_SanPham.RemoveRange(sql.tb_SanPham.Where(p => products.Contains(p.Id) && p.BiDanh.StartsWith(tag))); sql.SaveChanges();
                sql.tb_DanhMuc.RemoveRange(sql.tb_DanhMuc.Where(c => categories.Contains(c.Id) && c.BiDanh.StartsWith(tag))); sql.SaveChanges();
                sql.tb_TaiKhoan.RemoveRange(sql.tb_TaiKhoan.Where(u => users.Contains(u.Id) && (u.Email == email || u.Email == peerEmail))); sql.SaveChanges();
            }
        }
    }
    public static void RunOffline(string url, string configPath)
    {
        var options = Program.Options(); var path = Path.GetFullPath(configPath); var folder = new DirectoryInfo(Path.GetDirectoryName(path));
        if (folder.Name != "http-site" || folder.Parent.Name != "neo4j" || folder.Parent.Parent.Name != ".task-artifacts") throw new Exception("Only private Neo4j preview config is allowed.");
        var original = File.ReadAllBytes(path); var config = new XmlDocument(); config.Load(path);
        if (config.SelectSingleNode("/configuration/appSettings/add[@key='Neo4j.Dataset']/@value")?.Value != options.Dataset) throw new Exception("Incorrect private dataset.");
        var email = "ngo_" + Guid.NewGuid().ToString("N").Substring(0, 16) + "@example.invalid"; var password = "Offline_" + Guid.NewGuid().ToString("N"); int userId = 0, productId;
        try
        {
            using (var sql = new WebBanHangDienTuEntities()) { var u = new tb_TaiKhoan { TenDangNhap = email, Email = email, MatKhau = password, HoTen = "Graph Offline", HoatDong = true, LaQuanTri = false }; sql.tb_TaiKhoan.Add(u); sql.SaveChanges(); userId = u.Id; productId = sql.tb_SanPham.Where(p => p.HienThi == true && p.SoLuong > 0).Select(p => p.Id).First(); }
            config.SelectSingleNode("/configuration/connectionStrings/add[@name='Neo4j']/@connectionString").Value = "Uri=bolt://127.0.0.1:37687;Username=neo4j;Password=unused;Database=neo4j";
            config.SelectSingleNode("/configuration/appSettings/add[@key='Neo4j.TimeoutMilliseconds']/@value").Value = "250"; config.Save(path);
            using (var client = Client(url))
            {
                Check(Request(client, "/").Status == 200, "home remains available while Neo4j is offline"); Login(client, email, password);
                Check(Request(client, "/SanPham/ChiTietSP/" + productId).Status == 200, "SQL/Mongo/Redis product detail works during Neo4j outage");
                var fallback = Request(client, "/Recommendations/ForProduct?productId=" + productId);
                Check(fallback.Status == 200 && Ids(fallback).Count > 0 && !fallback.Body.Contains("37687"), "graph outage falls back to useful SQL recommendations");
                Check(Request(client, "/Search/Index?q=dien").Status == 200 && Request(client, "/GioHang/GetCartCount").Status == 200, "search and Redis cart remain available");
                Check(Directory.GetFiles(Path.Combine(folder.FullName, "App_Data", "Neo4jOutbox"), "*.json").Any(file => File.ReadAllText(file).Contains("\"CustomerId\":" + userId + ",")), "view event durably retained during graph outage");
            }
            File.WriteAllBytes(path, original);
            using (var restarted = Client(url)) Check(Request(restarted, "/").Status == 200, "website restarts with restored Neo4j connection");
            using (var connection = new Neo4jConnection(options)) Wait(() => Program.Count(connection, "(:Customer {dataset:$dataset,sqlId:" + userId + "})-[:VIEWED]->(:Product {sqlId:" + productId + "})").GetAwaiter().GetResult() == 1, "queued view automatically reaches Neo4j once after recovery");
        }
        finally { File.WriteAllBytes(path, original); if (userId != 0) using (var sql = new WebBanHangDienTuEntities()) { sql.tb_TaiKhoan.RemoveRange(sql.tb_TaiKhoan.Where(u => u.Id == userId && u.Email == email)); sql.SaveChanges(); } }
    }
}
