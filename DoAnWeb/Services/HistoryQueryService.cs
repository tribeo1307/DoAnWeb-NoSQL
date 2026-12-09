using System;
using System.Collections.Generic;
using System.Globalization;
using System.Threading.Tasks;
using DoAnWeb.Infrastructure;
using DoAnWeb.Models.NoSql;
using DoAnWeb.Repositories;

namespace DoAnWeb.Services
{
    public sealed class HistoryQueryService
    {
        private readonly IHistoryRepository repository;
        private readonly HistoryCursorCodec cursors;
        public TimeZoneInfo TimeZone { get; }
        public HistoryQueryService(IHistoryRepository repository, HistoryCursorCodec cursors, TimeZoneInfo timeZone)
        { this.repository = repository; this.cursors = cursors; TimeZone = timeZone; }

        public HistoryQuery Normalize(HistoryRequest request, string actorId)
        {
            if (!HistoryValidation.ValidActor(actorId)) throw new ArgumentException("Mã người dùng không hợp lệ.");
            if (request.Kind != "actions" && request.Kind != "views" && request.Kind != "searches") throw new ArgumentException("Loại lịch sử không hợp lệ.");
            if (request.PageSize < 1 || request.PageSize > 100) throw new ArgumentException("Số dòng mỗi trang phải từ 1 đến 100.");
            if (!string.IsNullOrEmpty(request.ActionType) && (!HistoryActions.Labels.ContainsKey(request.ActionType) || request.Kind != "actions"))
                throw new ArgumentException("Bộ lọc thao tác chỉ dùng cho lịch sử thao tác.");
            var today = TimeZoneInfo.ConvertTime(DateTimeOffset.UtcNow, TimeZone).Date;
            DateTime from = today, to = today;
            if (!string.IsNullOrEmpty(request.From) && !DateTime.TryParseExact(request.From, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out from)) throw new ArgumentException("Ngày bắt đầu không hợp lệ.");
            if (!string.IsNullOrEmpty(request.To) && !DateTime.TryParseExact(request.To, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out to)) throw new ArgumentException("Ngày kết thúc không hợp lệ.");
            if (from.Year < 2000 || to.Year > 2100 || to < from || (to - from).TotalDays > 92) throw new ArgumentException("Chọn khoảng thời gian tối đa 93 ngày, ngày kết thúc không trước ngày bắt đầu.");
            request.From = from.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture); request.To = to.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
            request.ActorId = actorId;
            return new HistoryQuery
            {
                ActorId = actorId, Kind = request.Kind, ActionType = request.ActionType, PageSize = request.PageSize, Cursor = request.Cursor,
                FromUtc = new DateTimeOffset(TimeZoneInfo.ConvertTimeToUtc(DateTime.SpecifyKind(from, DateTimeKind.Unspecified), TimeZone)),
                ToUtcExclusive = new DateTimeOffset(TimeZoneInfo.ConvertTimeToUtc(DateTime.SpecifyKind(to.AddDays(1), DateTimeKind.Unspecified), TimeZone))
            };
        }

        public async Task<HistoryPage> QueryAsync(HistoryQuery query)
        {
            var months = Months(query.FromUtc, query.ToUtcExclusive);
            var fingerprint = HistoryValidation.Sha256(string.Join("|", query.ActorId, query.Kind, query.ActionType, query.FromUtc.ToUnixTimeMilliseconds(), query.ToUtcExclusive.ToUnixTimeMilliseconds(), query.PageSize));
            var cursor = string.IsNullOrEmpty(query.Cursor) ? new HistoryCursor { Fingerprint = fingerprint } : cursors.Decode(query.Cursor, fingerprint, months.Count);
            var result = new HistoryPage();
            var reads = 0;
            while (cursor.MonthIndex < months.Count && result.Items.Count < query.PageSize && reads++ < 20)
            {
                var page = await repository.ReadMonthAsync(query, months[cursor.MonthIndex], query.PageSize - result.Items.Count, cursor.PagingState).ConfigureAwait(false);
                result.Items.AddRange(page.Items);
                cursor.PagingState = page.PagingState;
                if (cursor.PagingState == null || cursor.PagingState.Length == 0) { cursor.MonthIndex++; cursor.PagingState = null; }
            }
            if (cursor.MonthIndex < months.Count) result.NextCursor = cursors.Encode(cursor);
            return result;
        }
        public static List<int> Months(DateTimeOffset from, DateTimeOffset until)
        {
            var result = new List<int>();
            var month = new DateTime(until.UtcDateTime.AddTicks(-1).Year, until.UtcDateTime.AddTicks(-1).Month, 1, 0, 0, 0, DateTimeKind.Utc);
            var first = new DateTime(from.UtcDateTime.Year, from.UtcDateTime.Month, 1, 0, 0, 0, DateTimeKind.Utc);
            while (month >= first) { result.Add(month.Year * 100 + month.Month); month = month.AddMonths(-1); }
            return result;
        }
    }
}
