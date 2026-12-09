using System;
using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using DoAnWeb.Models.NoSql;

namespace DoAnWeb.Infrastructure
{
    public static class HistoryValidation
    {
        public static bool ValidActor(string actor)
        {
            int id;
            return Regex.IsMatch(actor ?? "", "^guest:[a-f0-9]{32}$") ||
                ((actor ?? "").StartsWith("customer:", StringComparison.Ordinal) && int.TryParse(actor.Substring(9), NumberStyles.None, CultureInfo.InvariantCulture, out id) && id > 0 && actor == "customer:" + id);
        }
        public static void ValidateEvent(HistoryEvent entry)
        {
            if (entry == null || entry.EventId == Guid.Empty || !ValidActor(entry.ActorId)) throw new ArgumentException("Invalid history event identity.");
            if (entry.ActorId.StartsWith("customer:", StringComparison.Ordinal) ? entry.ActorId != "customer:" + entry.CustomerId : entry.CustomerId.HasValue)
                throw new ArgumentException("History customer ID does not match its actor.");
            if (!HistoryActions.Labels.ContainsKey(entry.ActionType ?? "")) throw new ArgumentException("Unknown history action.");
            if (entry.OccurredAt.Year < 2000 || entry.OccurredAt > DateTimeOffset.UtcNow.AddMinutes(5)) throw new ArgumentException("Invalid history timestamp.");
            if (entry.ProductId <= 0 || entry.Quantity < 0 || entry.ResultCount < 0) throw new ArgumentException("Invalid history numeric value.");
            if (entry.ActionType == "view_product" && !entry.ProductId.HasValue) throw new ArgumentException("Product view requires a SQL product ID.");
            if (entry.ActionType == "search" && string.IsNullOrWhiteSpace(entry.SearchTerm)) throw new ArgumentException("Search requires a term.");
            if ((entry.ProductName?.Length ?? 0) > 500 || (entry.SearchTerm?.Length ?? 0) > 200 || (entry.Route?.Length ?? 0) > 100 ||
                (entry.ResourceId != null && !Regex.IsMatch(entry.ResourceId, "^[A-Za-z0-9_:.\\-]{1,100}$"))) throw new ArgumentException("History field exceeds its allowed size.");
        }
        public static string Limit(string value, int max)
        {
            if (value == null) return null;
            value = value.Trim(); return value.Length <= max ? value : value.Substring(0, max);
        }
        public static string Sha256(string value)
        {
            using (var sha = SHA256.Create()) return Convert.ToBase64String(sha.ComputeHash(Encoding.UTF8.GetBytes(value)));
        }
    }
}
