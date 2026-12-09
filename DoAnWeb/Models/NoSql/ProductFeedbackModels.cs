using System;
using System.Collections.Generic;
using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;
using Newtonsoft.Json;

namespace DoAnWeb.Models.NoSql
{
    [BsonIgnoreExtraElements(Inherited = true)]
    public abstract class ProductFeedbackDocument
    {
        [BsonId, BsonRepresentation(BsonType.ObjectId)]
        public string Id { get; set; }
        [BsonElement("productId")]
        public int ProductId { get; set; }
        [BsonElement("customerId"), BsonIgnoreIfNull]
        public int? CustomerId { get; set; }
        [BsonElement("authorName")]
        public string AuthorName { get; set; }
        [BsonElement("email"), BsonIgnoreIfNull, JsonIgnore]
        public string Email { get; set; }
        [BsonElement("guestOwnerHash"), BsonIgnoreIfNull, JsonIgnore]
        public string GuestOwnerHash { get; set; }
        [BsonElement("content")]
        public string Content { get; set; }
        [BsonElement("createdAt"), BsonDateTimeOptions(Kind = DateTimeKind.Utc)]
        public DateTime CreatedAt { get; set; }
        [BsonElement("updatedAt"), BsonDateTimeOptions(Kind = DateTimeKind.Utc)]
        public DateTime UpdatedAt { get; set; }
        [BsonElement("isVisible")]
        public bool IsVisible { get; set; }
        [BsonElement("isDeleted")]
        public bool IsDeleted { get; set; }
    }

    public sealed class ProductReviewDocument : ProductFeedbackDocument
    {
        // Nullable to preserve legacy SQL reviews without a rating.
        [BsonElement("rating")]
        public int? Rating { get; set; }
        [BsonElement("legacySqlReviewId"), BsonIgnoreIfNull]
        public int? LegacySqlReviewId { get; set; }
    }

    public sealed class ProductCommentDocument : ProductFeedbackDocument { }

    public sealed class FeedbackActor
    {
        public int? CustomerId { get; set; }
        public string Name { get; set; }
        public string Email { get; set; }
        public bool IsAdmin { get; set; }
        public string GuestOwnerHash { get; set; }
    }

    public sealed class FeedbackQuery
    {
        public int? ProductId { get; set; }
        public int? Rating { get; set; }
        public string Search { get; set; }
        public string Sort { get; set; }
        public bool IncludeHidden { get; set; }
        public int Page { get; set; } = 1;
        public int PageSize { get; set; } = 5;
    }

    public sealed class FeedbackPage<T>
    {
        public List<T> Items { get; set; } = new List<T>();
        public long Total { get; set; }
        public int Page { get; set; }
        public int PageSize { get; set; }
        public long TotalPages { get { return (long)Math.Ceiling((double)Total / PageSize); } }
    }

    public sealed class FeedbackItemViewModel
    {
        public string Id { get; set; }
        public int ProductId { get; set; }
        public string AuthorName { get; set; }
        public string Content { get; set; }
        public int? Rating { get; set; }
        public string CreatedAt { get; set; }
        public bool IsVisible { get; set; }
        public bool CanManage { get; set; }
    }

    public sealed class FeedbackStatistics
    {
        public long ReviewCount { get; set; }
        public long CommentCount { get; set; }
        public long RatedReviewCount { get; set; }
        public double AverageRating { get; set; }
        // MVC 5 JavaScriptSerializer requires string dictionary keys.
        public Dictionary<string, long> RatingCounts { get; set; } = new Dictionary<string, long>
        {
            { "1", 0 }, { "2", 0 }, { "3", 0 }, { "4", 0 }, { "5", 0 }
        };
    }

    public sealed class ProductFeedbackPanelViewModel
    {
        public int ProductId { get; set; }
        public FeedbackPage<FeedbackItemViewModel> Reviews { get; set; } = new FeedbackPage<FeedbackItemViewModel> { Page = 1, PageSize = 5 };
        public FeedbackPage<FeedbackItemViewModel> Comments { get; set; } = new FeedbackPage<FeedbackItemViewModel> { Page = 1, PageSize = 5 };
        public FeedbackStatistics Statistics { get; set; } = new FeedbackStatistics();
        public string ErrorMessage { get; set; }
        public bool ManageAll { get; set; }
    }

    public static class FeedbackDates
    {
        private static readonly TimeZoneInfo Vietnam = TimeZoneInfo.FindSystemTimeZoneById("SE Asia Standard Time");
        public static DateTime FromSql(DateTime value)
        {
            if (value.Kind == DateTimeKind.Utc) return value;
            return TimeZoneInfo.ConvertTimeToUtc(DateTime.SpecifyKind(value, DateTimeKind.Unspecified), Vietnam);
        }
        public static string Format(DateTime value)
        {
            return TimeZoneInfo.ConvertTimeFromUtc(DateTime.SpecifyKind(value, DateTimeKind.Utc), Vietnam).ToString("dd/MM/yyyy HH:mm");
        }
    }
}
