using System;
using System.Collections.Generic;

namespace DoAnWeb.Models.NoSql
{
    public sealed class HistoryEvent
    {
        public Guid EventId { get; set; }
        public string ActorId { get; set; }
        public int? CustomerId { get; set; }
        public DateTimeOffset OccurredAt { get; set; }
        public string ActionType { get; set; }
        public int? ProductId { get; set; }
        public string ProductName { get; set; }
        public string SearchTerm { get; set; }
        public int? ResultCount { get; set; }
        public int? Quantity { get; set; }
        public string ResourceId { get; set; }
        public string Route { get; set; }
        public int MonthBucket => OccurredAt.UtcDateTime.Year * 100 + OccurredAt.UtcDateTime.Month;
    }

    public static class HistoryActions
    {
        public static readonly IReadOnlyDictionary<string, string> Labels = new System.Collections.ObjectModel.ReadOnlyDictionary<string, string>(new Dictionary<string, string>
        {
            ["view_product"] = "Xem sản phẩm", ["search"] = "Tìm kiếm",
            ["login"] = "Đăng nhập", ["logout"] = "Đăng xuất",
            ["cart_add"] = "Thêm vào giỏ", ["cart_update"] = "Cập nhật giỏ", ["cart_remove"] = "Xóa khỏi giỏ", ["cart_clear"] = "Xóa giỏ hàng",
            ["discount_apply"] = "Áp mã giảm giá", ["discount_remove"] = "Bỏ mã giảm giá", ["checkout_completed"] = "Đặt hàng thành công",
            ["review_create"] = "Gửi đánh giá", ["review_update"] = "Sửa đánh giá", ["review_delete"] = "Xóa đánh giá",
            ["comment_create"] = "Gửi bình luận", ["comment_update"] = "Sửa bình luận", ["comment_delete"] = "Xóa bình luận"
        });
        public static string Label(string value) => value != null && Labels.ContainsKey(value) ? Labels[value] : value;
    }

    public sealed class HistoryRequest
    {
        public string Kind { get; set; } = "actions";
        public string ActorId { get; set; }
        public string From { get; set; }
        public string To { get; set; }
        public string ActionType { get; set; }
        public int PageSize { get; set; } = 20;
        public string Cursor { get; set; }
    }

    public sealed class HistoryQuery
    {
        public string Kind { get; set; }
        public string ActorId { get; set; }
        public DateTimeOffset FromUtc { get; set; }
        public DateTimeOffset ToUtcExclusive { get; set; }
        public string ActionType { get; set; }
        public int PageSize { get; set; }
        public string Cursor { get; set; }
    }

    public sealed class HistoryPage
    {
        public List<HistoryEvent> Items { get; set; } = new List<HistoryEvent>();
        public string NextCursor { get; set; }
    }

    public sealed class HistoryPartitionPage
    {
        public List<HistoryEvent> Items { get; set; } = new List<HistoryEvent>();
        public byte[] PagingState { get; set; }
    }

    public sealed class HistoryViewModel
    {
        public HistoryRequest Request { get; set; } = new HistoryRequest();
        public HistoryPage Page { get; set; } = new HistoryPage();
        public bool IsAdmin { get; set; }
        public string ErrorMessage { get; set; }
        public TimeZoneInfo TimeZone { get; set; }
    }
}
