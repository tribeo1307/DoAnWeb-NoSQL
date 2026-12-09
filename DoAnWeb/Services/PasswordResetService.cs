using System;
using System.Configuration;
using System.Globalization;
using System.Net.Configuration;
using System.Net.Mail;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using DoAnWeb.Infrastructure;
using DoAnWeb.Repositories;

namespace DoAnWeb.Services
{
    public sealed class PasswordResetService
    {
        private readonly RedisOtpRepository repository;
        private readonly byte[] secret;
        private readonly Action<string, string, string, int> send;
        private readonly int lifetimeMinutes;
        public PasswordResetService() : this(new RedisOtpRepository(), ConfigurationManager.AppSettings["Redis.OtpSecret"], SendEmail,
            (int)Math.Ceiling(RedisConnection.OtpLifetime.TotalMinutes)) { }
        public PasswordResetService(RedisOtpRepository repository, string secret, Action<string, string, string, int> send, int lifetimeMinutes = 5)
        {
            this.repository = repository;
            this.secret = Convert.FromBase64String(secret ?? "");
            if (this.secret.Length < 32) throw new ConfigurationErrorsException("Redis.OtpSecret must contain at least 32 random bytes (Base64).");
            this.send = send; this.lifetimeMinutes = lifetimeMinutes;
        }
        public static string Normalize(string email) => (email ?? "").Trim().ToLowerInvariant();
        private string Signature(string email, string code)
        {
            using (var hmac = new HMACSHA256(secret))
                return Convert.ToBase64String(hmac.ComputeHash(Encoding.UTF8.GetBytes(Normalize(email) + "\0" + code)));
        }

        public void Request(string email, int customerId, string displayName, string clientIp)
        {
            email = Normalize(email);
            var code = GenerateCode();
            var signature = Signature(email, code);
            if (!repository.Issue(email, customerId, signature, clientIp ?? "unknown")) return;
            // Return the same UI response for an unregistered email or a rate-limited request.
            if (customerId <= 0) return;
            try { send(email, displayName, code, lifetimeMinutes); }
            catch
            {
                try { repository.Cancel(email, signature); }
                catch (Exception ex) { RedisConnection.LogUnavailable(ex); }
                throw;
            }
        }

        public int Consume(string email, string code)
        {
            if (code == null || !System.Text.RegularExpressions.Regex.IsMatch(code, "^[0-9]{6}$")) return 0;
            return repository.Consume(Normalize(email), Signature(email, code));
        }

        private static string GenerateCode()
        {
            var bytes = new byte[4]; uint value;
            using (var random = RandomNumberGenerator.Create())
                do { random.GetBytes(bytes); value = BitConverter.ToUInt32(bytes, 0); } while (value >= 4294000000U);
            return (value % 1000000).ToString("D6", CultureInfo.InvariantCulture);
        }

        private static void SendEmail(string email, string name, string code, int minutes)
        {
            var smtp = (SmtpSection)ConfigurationManager.GetSection("system.net/mailSettings/smtp");
            using (var message = new MailMessage())
            using (var client = new SmtpClient())
            {
                message.From = new MailAddress(smtp.From, "TECH SHOP");
                message.To.Add(email);
                message.Subject = "Mã OTP đặt lại mật khẩu - TECH SHOP";
                message.SubjectEncoding = Encoding.UTF8;
                message.BodyEncoding = Encoding.UTF8;
                message.IsBodyHtml = true;
                message.Body = "<p>Xin chào " + HttpUtility.HtmlEncode(name) + ",</p><p>Mã OTP đặt lại mật khẩu của bạn:</p><h2>" +
                    code + "</h2><p>Mã có hiệu lực trong " + minutes + " phút và chỉ dùng một lần. Không chia sẻ mã này với người khác.</p>";
                client.Send(message);
            }
        }
    }
}
