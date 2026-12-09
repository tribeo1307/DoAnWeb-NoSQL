using System;
using System.Security.Cryptography;
using System.Text;
using Newtonsoft.Json;

namespace DoAnWeb.Infrastructure
{
    public sealed class HistoryCursor
    {
        public int MonthIndex { get; set; }
        public byte[] PagingState { get; set; }
        public string Fingerprint { get; set; }
        public long CreatedAt { get; set; }
    }
    public sealed class HistoryCursorCodec
    {
        private readonly byte[] key;
        private readonly Func<DateTimeOffset> clock;
        public HistoryCursorCodec(string secret, Func<DateTimeOffset> clock = null)
        {
            this.clock = clock ?? (() => DateTimeOffset.UtcNow);
            key = Convert.FromBase64String(secret ?? "");
            if (key.Length < 32) throw new System.Configuration.ConfigurationErrorsException("Cassandra.CursorSecret must contain 32 random bytes (Base64).");
        }
        public string Encode(HistoryCursor cursor)
        {
            cursor.CreatedAt = clock().ToUnixTimeSeconds();
            var payload = Encoding.UTF8.GetBytes(JsonConvert.SerializeObject(cursor));
            byte[] signature;
            using (var hmac = new HMACSHA256(key)) signature = hmac.ComputeHash(payload);
            var token = new byte[payload.Length + signature.Length];
            Buffer.BlockCopy(payload, 0, token, 0, payload.Length); Buffer.BlockCopy(signature, 0, token, payload.Length, signature.Length);
            return Convert.ToBase64String(token).TrimEnd('=').Replace('+', '-').Replace('/', '_');
        }
        public HistoryCursor Decode(string token, string fingerprint, int monthCount)
        {
            try
            {
                if (string.IsNullOrEmpty(token) || token.Length > 8192) throw new FormatException();
                var text = token.Replace('-', '+').Replace('_', '/');
                var bytes = Convert.FromBase64String(text.PadRight(text.Length + (4 - text.Length % 4) % 4, '='));
                if (bytes.Length <= 32) throw new FormatException();
                var payload = new byte[bytes.Length - 32]; Buffer.BlockCopy(bytes, 0, payload, 0, payload.Length);
                byte[] expected; using (var hmac = new HMACSHA256(key)) expected = hmac.ComputeHash(payload);
                var difference = 0; for (var i = 0; i < 32; i++) difference |= expected[i] ^ bytes[payload.Length + i];
                if (difference != 0) throw new FormatException();
                var cursor = JsonConvert.DeserializeObject<HistoryCursor>(Encoding.UTF8.GetString(payload));
                var age = clock().ToUnixTimeSeconds() - cursor.CreatedAt;
                if (cursor.Fingerprint != fingerprint || cursor.MonthIndex < 0 || cursor.MonthIndex >= monthCount || age < 0 || age > 1200) throw new FormatException();
                return cursor;
            }
            catch (Exception ex) when (ex is FormatException || ex is JsonException || ex is NullReferenceException)
            { throw new ArgumentException("Trang lịch sử đã hết hạn hoặc không hợp lệ. Vui lòng lọc lại."); }
        }
    }
}
