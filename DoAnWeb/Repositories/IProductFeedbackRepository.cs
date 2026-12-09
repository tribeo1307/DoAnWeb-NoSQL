using System.Collections.Generic;
using DoAnWeb.Models.NoSql;

namespace DoAnWeb.Repositories
{
    public interface IProductFeedbackRepository
    {
        void EnsureIndexes();
        FeedbackPage<ProductReviewDocument> FindReviews(FeedbackQuery query);
        FeedbackPage<ProductCommentDocument> FindComments(FeedbackQuery query);
        ProductReviewDocument GetReview(string id);
        ProductCommentDocument GetComment(string id);
        void InsertReview(ProductReviewDocument review);
        void InsertComment(ProductCommentDocument comment);
        bool UpdateReview(ProductReviewDocument review);
        bool UpdateComment(ProductCommentDocument comment);
        bool DeleteReview(string id);
        bool DeleteComment(string id);
        FeedbackStatistics GetStatistics(int? productId);
        bool IsLegacyImportComplete(int productId);
        long ImportLegacyReviews(int productId, IEnumerable<ProductReviewDocument> reviews);
    }
}
