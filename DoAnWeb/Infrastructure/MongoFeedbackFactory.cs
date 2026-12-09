using System;
using System.Configuration;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using DoAnWeb.Repositories;
using DoAnWeb.Services;
using MongoDB.Driver;

namespace DoAnWeb.Infrastructure
{
    public static class MongoFeedbackFactory
    {
        private static readonly Lazy<MongoProductFeedbackRepository> Repository = new Lazy<MongoProductFeedbackRepository>(() =>
        {
            var connection = ConfigurationManager.ConnectionStrings["MongoDB"];
            var databaseName = ConfigurationManager.AppSettings["MongoDB.DatabaseName"];
            if (connection == null || string.IsNullOrWhiteSpace(connection.ConnectionString) || string.IsNullOrWhiteSpace(databaseName))
                throw new ConfigurationErrorsException("Thiếu cấu hình MongoDB hoặc MongoDB.DatabaseName.");
            var settings = MongoClientSettings.FromConnectionString(connection.ConnectionString);
            settings.ApplicationName = "DoAnWeb";
            settings.ServerSelectionTimeout = TimeSpan.FromSeconds(3);
            settings.ConnectTimeout = TimeSpan.FromSeconds(3);
            settings.SocketTimeout = TimeSpan.FromSeconds(5);
            return new MongoProductFeedbackRepository(new MongoClient(settings).GetDatabase(databaseName));
        });

        public static ProductFeedbackService Create(WebBanHangDienTuEntities db)
        {
            return new ProductFeedbackService(Repository.Value, new SqlFeedbackLookup(db));
        }
    }

    public static class FeedbackOwnerCookie
    {
        private const string CookieName = "DoAnWeb.FeedbackOwner";
        public static string GetHash(HttpContextBase context)
        {
            var token = context.Request.Cookies[CookieName]?.Value;
            if (string.IsNullOrEmpty(token) || token.Length != 64 || !System.Text.RegularExpressions.Regex.IsMatch(token, "\\A[a-f0-9]{64}\\z"))
            {
                var bytes = new byte[32];
                using (var rng = RandomNumberGenerator.Create()) rng.GetBytes(bytes);
                token = BitConverter.ToString(bytes).Replace("-", "").ToLowerInvariant();
                context.Response.Cookies.Add(new HttpCookie(CookieName, token)
                {
                    HttpOnly = true,
                    Secure = context.Request.IsSecureConnection,
                    SameSite = SameSiteMode.Lax,
                    Path = "/",
                    Expires = DateTime.UtcNow.AddYears(1)
                });
            }
            using (var hash = SHA256.Create())
                return Convert.ToBase64String(hash.ComputeHash(Encoding.UTF8.GetBytes(token)));
        }
    }
}
