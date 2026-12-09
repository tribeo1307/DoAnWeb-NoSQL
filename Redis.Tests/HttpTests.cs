using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Text;
using System.Text.RegularExpressions;
using DoAnWeb;
using DoAnWeb.Infrastructure;
using Newtonsoft.Json.Linq;

internal static class HttpTests
{
    private sealed class Reply { public int Status; public string Body; public string Location; }
    private static void Check(bool condition, string label) => Program.Check(condition, "HTTP: " + label);
    private static HttpClient Client(Uri uri)
    {
        return new HttpClient(new HttpClientHandler { AllowAutoRedirect = false, UseCookies = true, CookieContainer = new CookieContainer() })
        { BaseAddress = uri, Timeout = TimeSpan.FromSeconds(60) };
    }
    private static Reply Request(HttpClient client, string path, Dictionary<string, string> form = null)
    {
        using (var response = form == null ? client.GetAsync(path).GetAwaiter().GetResult() : client.PostAsync(path, new FormUrlEncodedContent(form)).GetAwaiter().GetResult())
            return new Reply { Status = (int)response.StatusCode, Body = response.Content.ReadAsStringAsync().GetAwaiter().GetResult(), Location = response.Headers.Location?.ToString() };
    }
    private static Dictionary<string, string> Form(params string[] values)
    {
        var form = new Dictionary<string, string>();
        for (var i = 0; i < values.Length; i += 2) form.Add(values[i], values[i + 1]);
        return form;
    }
    private static string Token(Reply response)
    {
        var match = Regex.Match(response.Body, "<input[^>]*name=\"__RequestVerificationToken\"[^>]*value=\"([^\"]+)\"");
        if (!match.Success) throw new Exception("No MVC anti-forgery token on page (status " + response.Status + ")");
        return WebUtility.HtmlDecode(match.Groups[1].Value);
    }
    private static JObject Json(Reply response)
    {
        if (response.Status != 200) throw new Exception("HTTP JSON endpoint returned " + response.Status);
        return JObject.Parse(response.Body);
    }
    private static void Login(HttpClient client, string email, string password)
    {
        var page = Request(client, "/Account/Login");
        var result = Request(client, "/Account/Login", Form("__RequestVerificationToken", Token(page), "Email", email, "Password", password));
        Check(result.Status == 302, "existing SQL login works");
    }

    public static void Run(string url, string pickupDirectory)
    {
        var uri = new Uri(url);
        if (!uri.IsLoopback) throw new Exception("HTTP tests must use a local isolated preview.");
        var suffix = Guid.NewGuid().ToString("N");
        var email = "rt_" + suffix.Substring(0, 16) + "@example.invalid";
        var secondEmail = "rt2_" + suffix.Substring(0, 16) + "@example.invalid";
        var password = "OldPwd_" + suffix;
        var newPassword = "NewPwd_" + suffix;
        int customerId = 0, secondCustomerId = 0, discountId = 0, testProductId = 0, shippingId = 0;
        var discountCode = "RT" + suffix.Substring(0, 12);
        using (var sql = new WebBanHangDienTuEntities())
        {
            var first = new tb_TaiKhoan { TenDangNhap = email, Email = email, HoTen = "Redis HTTP Test", MatKhau = password, HoatDong = true, LaQuanTri = false };
            var second = new tb_TaiKhoan { TenDangNhap = secondEmail, Email = secondEmail, HoTen = "Redis Isolation Test", MatKhau = password, HoatDong = true, LaQuanTri = false };
            var discount = new tb_MaGiamGia { MaCode = discountCode, PhanTramGiam = 10, SoLuong = 1, HienThi = true, NgayTao = DateTime.Now, NgayKetThuc = DateTime.Now.AddDays(1) };
            var testProduct = new tb_SanPham { TenSanPham = "Redis HTTP Test " + suffix, MaSanPham = "RT" + suffix, BiDanh = "redis-http-test-" + suffix, DanhMucId = sql.tb_DanhMuc.Select(c => c.Id).First(), HienThi = true, SoLuong = 10, Gia = 123456.78m, LuotXem = 0 };
            shippingId = sql.tb_PhuongThucVanChuyen.Select(s => s.Id).First();
            sql.tb_TaiKhoan.Add(first); sql.tb_TaiKhoan.Add(second); sql.tb_MaGiamGia.Add(discount); sql.tb_SanPham.Add(testProduct); sql.SaveChanges();
            customerId = first.Id; secondCustomerId = second.Id; discountId = discount.Id;
            testProductId = testProduct.Id;
        }
        try
        {
            using (var guest = Client(uri))
            using (var owner = Client(uri))
            using (var otherWindow = Client(uri))
            using (var otherUser = Client(uri))
            {
                var home = Request(guest, "/Home/Index");
                Check(home.Status == 200, "existing homepage renders");
                var productId = testProductId;
                var product = productId.ToString();
                var detailPath = "/SanPham/ChiTietSP/" + product;
                var detail = Request(guest, detailPath);
                Check(detail.Status == 200 && WebUtility.HtmlDecode(detail.Body).Contains("Đánh giá sản phẩm"), "cached product detail and Vietnamese render");
                Check(detail.Body.Contains("id=\"productFeedback\""), "Mongo feedback panel still renders");
                var firstKeys = Keys(RedisConnection.Prefix + "product:*");
                Check(firstKeys.Length > 0, "detail page writes a Redis product cache entry");
                var ttlBefore = RedisConnection.Database.KeyTimeToLive(firstKeys.First());
                Request(guest, detailPath);
                Check(Keys(RedisConnection.Prefix + "product:*").Length == firstKeys.Length && RedisConnection.Database.KeyTimeToLive(firstKeys.First()) <= ttlBefore, "repeated views reuse product cache without extending fixed TTL");
                Check((bool)Json(Request(guest, "/GioHang/AddToCart", Form("productId", product, "quantity", "1")))["requireLogin"], "guest cart AJAX login contract remains");
                Login(owner, email, password); Login(otherWindow, email, password); Login(otherUser, secondEmail, password);
                var added = Json(Request(owner, "/GioHang/AddToCart", Form("productId", product, "quantity", "2", "color", "Đỏ")));
                Check((bool)added["success"] && (int)added["cartCount"] == 2, "add product through existing AJAX route");
                var cartKey = RedisConnection.Prefix + "cart:customer:" + customerId;
                Check(RedisConnection.Database.StringGet(cartKey).ToString().Contains("Đỏ"), "cart JSON is stored in Redis with chosen color");
                Check(RedisConnection.Database.KeyTimeToLive(cartKey) > TimeSpan.FromDays(6.9), "HTTP cart has seven-day TTL");
                Check((int)Json(Request(otherWindow, "/GioHang/GetCartCount"))["count"] == 2, "same customer sees cart in another login session");
                Check((int)Json(Request(otherUser, "/GioHang/GetCartCount"))["count"] == 0, "different customer has an isolated cart");
                var updated = Json(Request(owner, "/GioHang/UpdateQuantity", Form("productId", product, "quantity", "3", "color", "Đỏ")));
                Check((bool)updated["success"] && (int)updated["cartCount"] == 3, "update quantity in Redis cart");
                var negative = Json(Request(owner, "/GioHang/AddToCart", Form("productId", product, "quantity", "-1")));
                Check(!(bool)negative["success"], "invalid add quantity rejected");
                var discounted = Json(Request(owner, "/GioHang/ApplyDiscount", Form("discountCode", discountCode)));
                Check((bool)discounted["success"] && (decimal)discounted["discountAmount"] > 0, "existing discount applies to Redis cart");
                var checkout = Request(owner, "/ThanhToan/Index");
                Check(checkout.Status == 200 && checkout.Body.Contains(discountCode), "checkout reads Redis items and Session discount");
                Check(Request(owner, "/GioHang/Index").Status == 200, "existing cart UI renders Redis contents");
                Check((bool)Json(Request(owner, "/GioHang/RemoveDiscount", Form()))["success"], "remove discount still works");
                var removed = Json(Request(owner, "/GioHang/Remove", Form("productId", product, "color", "Đỏ")));
                Check((bool)removed["success"] && (int)removed["cartCount"] == 0, "remove product from Redis cart");
                var formDetail = Request(owner, detailPath);
                var legacyAdd = Request(owner, "/SanPham/ThemVaoGioHang", Form("__RequestVerificationToken", Token(formDetail), "sanPhamId", product, "soLuong", "1", "color", "Xanh"));
                Check(legacyAdd.Status == 302 && (int)Json(Request(owner, "/GioHang/GetCartCount"))["count"] == 1, "legacy product form uses same Redis cart");
                Check((bool)Json(Request(owner, "/GioHang/ClearCart", Form()))["success"] && (int)Json(Request(owner, "/GioHang/GetCartCount"))["count"] == 0, "clear cart removes Redis items");
                Check(Request(owner, "/ThanhToan/Index").Status == 302, "checkout rejects empty Redis cart");

                Json(Request(owner, "/GioHang/AddToCart", Form("productId", product, "quantity", "1")));
                var orderForm = Request(owner, "/ThanhToan/Index");
                var order = Request(owner, "/ThanhToan/Index", Form("__RequestVerificationToken", Token(orderForm), "HoTen", "Redis HTTP Test", "Email", email,
                    "SoDienThoai", "0900000000", "TinhThanhPho", "TP Test", "QuanHuyen", "Quan Test", "PhuongXa", "Phuong Test", "DiaChiNha", "Test address",
                    "PaymentMethod", "1", "ShippingMethod", shippingId.ToString()));
                Check(order.Status == 302 && order.Location.Contains("Success"), "existing COD order completes using Redis cart and local email pickup");
                using (var sql = new WebBanHangDienTuEntities())
                {
                    var savedOrder = sql.tb_DonHang.Single(o => o.TaiKhoanId == customerId && o.Email == email);
                    Check(savedOrder.TongTien == 123456.78m && savedOrder.SoLuongSanPham == 1, "SQL order total and quantity match Redis cart");
                    Check(sql.tb_SanPham.Find(testProductId).SoLuong == 9, "checkout decrements only temporary test SKU stock");
                }
                Check((int)Json(Request(owner, "/GioHang/GetCartCount"))["count"] == 0, "successful checkout removes purchased items from Redis cart");
                Check(Request(owner, order.Location).Status == 200, "existing order-success page renders");

                var mailBeforeOtp = Directory.GetFiles(pickupDirectory, "*.eml");
                var forgot = Request(guest, "/Account/ForgotPassword");
                Check(forgot.Status == 200 && WebUtility.HtmlDecode(forgot.Body).Contains("Gửi mã OTP"), "OTP request UI displays Vietnamese correctly");
                Check(Request(guest, "/Account/ForgotPassword", Form("Email", email)).Status != 200, "OTP request requires anti-forgery token");
                var requested = Request(guest, "/Account/ForgotPassword", Form("__RequestVerificationToken", Token(forgot), "Email", email));
                Check(requested.Status == 302 && requested.Location.Contains("ResetPassword"), "request OTP redirects to verification form");
                using (var sql = new WebBanHangDienTuEntities()) Check(sql.tb_TaiKhoan.Find(customerId).MatKhau == password, "requesting OTP leaves SQL password unchanged");
                var otpKey = RedisConnection.Prefix + "otp:reset:" + RedisConnection.Hash(email);
                Check(RedisConnection.Database.KeyTimeToLive(otpKey) > TimeSpan.FromSeconds(280), "HTTP OTP stored with five-minute TTL");
                var files = Directory.GetFiles(pickupDirectory, "*.eml").Except(mailBeforeOtp).ToArray();
                Check(files.Length == 1, "SMTP email captured locally without external delivery");
                var mail = File.ReadAllText(files[0]);
                var encoded = Regex.Match(mail, "Content-Transfer-Encoding: base64\\r?\\n\\r?\\n([A-Za-z0-9+/=\\r\\n]+)", RegexOptions.IgnoreCase);
                var mailBody = encoded.Success ? Encoding.UTF8.GetString(Convert.FromBase64String(encoded.Groups[1].Value)) : mail.Replace("=\r\n", "");
                var match = Regex.Match(mailBody, "<h2>([0-9]{6})</h2>");
                Check(match.Success, "captured email contains OTP");
                var code = match.Groups[1].Value;
                Request(guest, "/Account/ForgotPassword", Form("__RequestVerificationToken", Token(forgot), "Email", email));
                Check(Directory.GetFiles(pickupDirectory, "*.eml").Length == mailBeforeOtp.Length + 1, "HTTP resend respects cooldown");
                var reset = Request(guest, requested.Location);
                Check(reset.Status == 200 && WebUtility.HtmlDecode(reset.Body).Contains("Mã OTP"), "OTP verification UI renders");
                Check(Request(guest, "/Account/ResetPassword", Form("Email", email, "Otp", code, "NewPassword", newPassword, "ConfirmPassword", newPassword)).Status != 200, "password reset requires anti-forgery token");
                var wrong = code == "000000" ? "111111" : "000000";
                var invalid = Request(guest, "/Account/ResetPassword", Form("__RequestVerificationToken", Token(reset), "Email", email, "Otp", wrong, "NewPassword", newPassword, "ConfirmPassword", newPassword));
                Check(invalid.Status == 200 && WebUtility.HtmlDecode(invalid.Body).Contains("Mã OTP không hợp lệ"), "wrong OTP rejected over HTTP");
                using (var sql = new WebBanHangDienTuEntities()) Check(sql.tb_TaiKhoan.Find(customerId).MatKhau == password, "wrong OTP does not change SQL password");
                var validReset = Request(guest, "/Account/ResetPassword", Form("__RequestVerificationToken", Token(reset), "Email", email, "Otp", code, "NewPassword", newPassword, "ConfirmPassword", newPassword));
                Check(validReset.Status == 302 && validReset.Location.Contains("Login"), "valid OTP resets password through existing SQL account");
                Check(!RedisConnection.Database.KeyExists(otpKey), "used OTP removed from Redis");
                using (var sql = new WebBanHangDienTuEntities()) Check(sql.tb_TaiKhoan.Find(customerId).MatKhau == newPassword, "SQL stores new password only after OTP succeeds");
                var replay = Request(guest, "/Account/ResetPassword", Form("__RequestVerificationToken", Token(reset), "Email", email, "Otp", code, "NewPassword", password, "ConfirmPassword", password));
                Check(replay.Status == 200 && WebUtility.HtmlDecode(replay.Body).Contains("Mã OTP không hợp lệ"), "OTP replay rejected over HTTP");
                using (var newSession = Client(uri)) Login(newSession, email, newPassword);
                var unknown = Request(guest, "/Account/ForgotPassword", Form("__RequestVerificationToken", Token(forgot), "Email", "unknown_" + suffix + "@example.invalid"));
                Check(unknown.Status == 302 && unknown.Location.Contains("ResetPassword") && Directory.GetFiles(pickupDirectory, "*.eml").Length == mailBeforeOtp.Length + 1, "unknown email gets same response without sending email");
                Check(Request(guest, "/Search/Index?q=iphone").Status == 200, "existing SQL search still renders");
            }
        }
        finally
        {
            using (var sql = new WebBanHangDienTuEntities())
            {
                var orderIds = sql.tb_DonHang.Where(o => o.TaiKhoanId == customerId && o.Email == email).Select(o => o.Id).ToArray();
                sql.tb_ChiTietDonHang.RemoveRange(sql.tb_ChiTietDonHang.Where(d => orderIds.Contains(d.DonHangId)));
                sql.tb_DonHang.RemoveRange(sql.tb_DonHang.Where(o => orderIds.Contains(o.Id)));
                sql.tb_SanPham.RemoveRange(sql.tb_SanPham.Where(p => p.Id == testProductId && p.MaSanPham == "RT" + suffix));
                sql.tb_TaiKhoan.RemoveRange(sql.tb_TaiKhoan.Where(u => (u.Id == customerId && u.Email == email) || (u.Id == secondCustomerId && u.Email == secondEmail)));
                sql.tb_MaGiamGia.RemoveRange(sql.tb_MaGiamGia.Where(d => d.Id == discountId && d.MaCode == discountCode));
                sql.SaveChanges();
            }
        }
    }

    private static StackExchange.Redis.RedisKey[] Keys(string pattern)
    {
        using (var connection = StackExchange.Redis.ConnectionMultiplexer.Connect(System.Configuration.ConfigurationManager.ConnectionStrings["Redis"].ConnectionString))
            return connection.GetServer(connection.GetEndPoints().First()).Keys(pattern: pattern).ToArray();
    }
}
