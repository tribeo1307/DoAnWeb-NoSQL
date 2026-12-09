using System;
using System.Web;
using System.Web.Security;
using DoAnWeb.Models;

namespace DoAnWeb.Infrastructure
{
    public sealed class HistoryActor
    {
        public string Id { get; set; }
        public int? CustomerId { get; set; }
    }
    public static class HistoryActorCookie
    {
        private const string Name = "DoAnWeb.HistoryVisitor";
        public static HistoryActor Current(HttpContextBase context)
        {
            var customer = context.Session?["User"] as UserSessionViewModel;
            if (customer != null) return new HistoryActor { Id = "customer:" + customer.Id, CustomerId = customer.Id };
            var cookie = context.Request.Cookies[Name]?.Value;
            byte[] id = null;
            if (cookie != null && cookie.Length < 512)
            {
                try { id = MachineKey.Unprotect(HttpServerUtility.UrlTokenDecode(cookie), "DoAnWeb.HistoryVisitor.v1"); }
                catch (Exception ex) when (ex is System.Security.Cryptography.CryptographicException || ex is ArgumentException || ex is FormatException) { }
            }
            if (id == null || id.Length != 16)
            {
                id = Guid.NewGuid().ToByteArray();
                context.Response.Cookies.Add(new HttpCookie(Name, HttpServerUtility.UrlTokenEncode(MachineKey.Protect(id, "DoAnWeb.HistoryVisitor.v1")))
                { HttpOnly = true, Secure = context.Request.IsSecureConnection, SameSite = SameSiteMode.Lax, Path = "/", Expires = DateTime.UtcNow.AddDays(180) });
            }
            return new HistoryActor { Id = "guest:" + new Guid(id).ToString("N") };
        }
    }
}
