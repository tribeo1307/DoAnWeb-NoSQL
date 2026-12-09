using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;
using DoAnWeb.Models.NoSql;
using MongoDB.Bson;
using MongoDB.Driver;

namespace DoAnWeb.Repositories
{
    public sealed class MongoProductFeedbackRepository : IProductFeedbackRepository
    {
        private readonly IMongoCollection<ProductReviewDocument> reviews;
        private readonly IMongoCollection<ProductCommentDocument> comments;
        private readonly IMongoCollection<BsonDocument> migrations;
        private readonly object indexLock = new object();
        private bool indexesReady;

        public MongoProductFeedbackRepository(IMongoDatabase database)
        {
            reviews = database.GetCollection<ProductReviewDocument>("product_reviews");
            comments = database.GetCollection<ProductCommentDocument>("product_comments");
            migrations = database.GetCollection<BsonDocument>("feedback_migrations");
        }

        public void EnsureIndexes()
        {
            lock (indexLock)
            {
                if (indexesReady) return;
                var r = Builders<ProductReviewDocument>.IndexKeys;
                reviews.Indexes.CreateMany(new[]
                {
                    new CreateIndexModel<ProductReviewDocument>(r.Ascending(x => x.ProductId).Ascending(x => x.IsDeleted).Ascending(x => x.IsVisible).Descending(x => x.CreatedAt).Descending(x => x.Id), new CreateIndexOptions { Name = "reviews_product_date" }),
                    new CreateIndexModel<ProductReviewDocument>(r.Ascending(x => x.ProductId).Ascending(x => x.Rating), new CreateIndexOptions { Name = "reviews_product_rating" }),
                    new CreateIndexModel<ProductReviewDocument>(r.Ascending(x => x.CustomerId), new CreateIndexOptions { Name = "reviews_customer" }),
                    new CreateIndexModel<ProductReviewDocument>(r.Ascending(x => x.LegacySqlReviewId), new CreateIndexOptions<ProductReviewDocument>
                    {
                        Name = "reviews_legacy_sql_id", Unique = true,
                        PartialFilterExpression = new BsonDocument("legacySqlReviewId", new BsonDocument("$type", "int"))
                    })
                });
                var c = Builders<ProductCommentDocument>.IndexKeys;
                comments.Indexes.CreateMany(new[]
                {
                    new CreateIndexModel<ProductCommentDocument>(c.Ascending(x => x.ProductId).Ascending(x => x.IsDeleted).Ascending(x => x.IsVisible).Descending(x => x.CreatedAt).Descending(x => x.Id), new CreateIndexOptions { Name = "comments_product_date" }),
                    new CreateIndexModel<ProductCommentDocument>(c.Ascending(x => x.CustomerId), new CreateIndexOptions { Name = "comments_customer" })
                });
                indexesReady = true;
            }
        }

        private static FilterDefinition<T> Filter<T>(FeedbackQuery query) where T : ProductFeedbackDocument
        {
            var b = Builders<T>.Filter;
            var result = b.Eq(x => x.IsDeleted, false);
            if (!query.IncludeHidden) result &= b.Eq(x => x.IsVisible, true);
            if (query.ProductId.HasValue) result &= b.Eq(x => x.ProductId, query.ProductId.Value);
            if (!string.IsNullOrWhiteSpace(query.Search))
                result &= b.Regex(x => x.Content, new BsonRegularExpression(Regex.Escape(query.Search.Trim()), "i"));
            return result;
        }

        public FeedbackPage<ProductReviewDocument> FindReviews(FeedbackQuery query)
        {
            EnsureIndexes();
            var filter = Filter<ProductReviewDocument>(query);
            if (query.Rating.HasValue) filter &= Builders<ProductReviewDocument>.Filter.Eq(x => x.Rating, query.Rating.Value);
            var s = Builders<ProductReviewDocument>.Sort;
            SortDefinition<ProductReviewDocument> sort;
            switch (query.Sort)
            {
                case "oldest": sort = s.Ascending(x => x.CreatedAt).Ascending(x => x.Id); break;
                case "rating_asc": sort = s.Ascending(x => x.Rating).Descending(x => x.CreatedAt).Descending(x => x.Id); break;
                case "rating_desc": sort = s.Descending(x => x.Rating).Descending(x => x.CreatedAt).Descending(x => x.Id); break;
                default: sort = s.Descending(x => x.CreatedAt).Descending(x => x.Id); break;
            }
            return new FeedbackPage<ProductReviewDocument>
            {
                Items = reviews.Find(filter).Sort(sort).Skip((query.Page - 1) * query.PageSize).Limit(query.PageSize).ToList(),
                Total = reviews.CountDocuments(filter), Page = query.Page, PageSize = query.PageSize
            };
        }

        public FeedbackPage<ProductCommentDocument> FindComments(FeedbackQuery query)
        {
            EnsureIndexes();
            var filter = Filter<ProductCommentDocument>(query);
            var s = Builders<ProductCommentDocument>.Sort;
            var sort = query.Sort == "oldest" ? s.Ascending(x => x.CreatedAt).Ascending(x => x.Id) : s.Descending(x => x.CreatedAt).Descending(x => x.Id);
            return new FeedbackPage<ProductCommentDocument>
            {
                Items = comments.Find(filter).Sort(sort).Skip((query.Page - 1) * query.PageSize).Limit(query.PageSize).ToList(),
                Total = comments.CountDocuments(filter), Page = query.Page, PageSize = query.PageSize
            };
        }

        public ProductReviewDocument GetReview(string id) { return reviews.Find(x => x.Id == id && !x.IsDeleted).FirstOrDefault(); }
        public ProductCommentDocument GetComment(string id) { return comments.Find(x => x.Id == id && !x.IsDeleted).FirstOrDefault(); }
        public void InsertReview(ProductReviewDocument review) { EnsureIndexes(); reviews.InsertOne(review); }
        public void InsertComment(ProductCommentDocument comment) { EnsureIndexes(); comments.InsertOne(comment); }
        public bool UpdateReview(ProductReviewDocument review)
        {
            var update = Builders<ProductReviewDocument>.Update.Set(x => x.Content, review.Content).Set(x => x.Rating, review.Rating)
                .Set(x => x.UpdatedAt, review.UpdatedAt).Set(x => x.IsVisible, review.IsVisible);
            return reviews.UpdateOne(x => x.Id == review.Id && !x.IsDeleted, update).MatchedCount == 1;
        }
        public bool UpdateComment(ProductCommentDocument comment)
        {
            var update = Builders<ProductCommentDocument>.Update.Set(x => x.Content, comment.Content)
                .Set(x => x.UpdatedAt, comment.UpdatedAt).Set(x => x.IsVisible, comment.IsVisible);
            return comments.UpdateOne(x => x.Id == comment.Id && !x.IsDeleted, update).MatchedCount == 1;
        }
        // Keep the legacy key as a tombstone, so re-import cannot resurrect deleted feedback.
        public bool DeleteReview(string id)
        {
            return reviews.UpdateOne(x => x.Id == id && !x.IsDeleted, Builders<ProductReviewDocument>.Update
                .Set(x => x.IsDeleted, true).Set(x => x.IsVisible, false).Set(x => x.UpdatedAt, DateTime.UtcNow)).MatchedCount == 1;
        }
        public bool DeleteComment(string id)
        {
            return comments.UpdateOne(x => x.Id == id && !x.IsDeleted, Builders<ProductCommentDocument>.Update
                .Set(x => x.IsDeleted, true).Set(x => x.IsVisible, false).Set(x => x.UpdatedAt, DateTime.UtcNow)).MatchedCount == 1;
        }

        public FeedbackStatistics GetStatistics(int? productId)
        {
            EnsureIndexes();
            var match = new BsonDocument { { "isDeleted", false }, { "isVisible", true } };
            if (productId.HasValue) match.Add("productId", productId.Value);
            var groups = reviews.Aggregate<BsonDocument>(new[]
            {
                new BsonDocument("$match", match),
                new BsonDocument("$group", new BsonDocument { { "_id", "$rating" }, { "count", new BsonDocument("$sum", 1) } })
            }).ToList();
            var result = new FeedbackStatistics { CommentCount = comments.CountDocuments(match) };
            long weightedTotal = 0;
            foreach (var group in groups)
            {
                var count = group["count"].ToInt64();
                result.ReviewCount += count;
                if (group["_id"].IsNumeric)
                {
                    var rating = group["_id"].ToInt32();
                    if (rating >= 1 && rating <= 5)
                    {
                        result.RatingCounts[rating.ToString(System.Globalization.CultureInfo.InvariantCulture)] = count;
                        result.RatedReviewCount += count;
                        weightedTotal += count * rating;
                    }
                }
            }
            result.AverageRating = result.RatedReviewCount == 0 ? 0 : Math.Round((double)weightedTotal / result.RatedReviewCount, 1);
            return result;
        }

        private static string MigrationId(int productId) { return "sql_reviews_v1:product:" + productId; }
        public bool IsLegacyImportComplete(int productId)
        {
            return migrations.Find(new BsonDocument("_id", MigrationId(productId))).Any();
        }
        public long ImportLegacyReviews(int productId, IEnumerable<ProductReviewDocument> source)
        {
            EnsureIndexes();
            var rows = source.ToList();
            foreach (var row in rows)
            {
                if (row.ProductId != productId || !row.LegacySqlReviewId.HasValue)
                    throw new ArgumentException("Dữ liệu chuyển đổi không hợp lệ.");
                var filter = Builders<ProductReviewDocument>.Filter.Eq(x => x.LegacySqlReviewId, row.LegacySqlReviewId.Value);
                // Concurrent first visits can race on the unique legacy key; retry the winning insert.
                try { reviews.UpdateOne(filter, new BsonDocument("$setOnInsert", row.ToBsonDocument()), new UpdateOptions { IsUpsert = true }); }
                catch (MongoWriteException ex)
                {
                    if (ex.WriteError.Category != ServerErrorCategory.DuplicateKey) throw;
                    if (!reviews.Find(filter).Any()) throw;
                }
            }
            var imported = reviews.CountDocuments(Builders<ProductReviewDocument>.Filter.Eq(x => x.ProductId, productId)
                & Builders<ProductReviewDocument>.Filter.In(x => x.LegacySqlReviewId, rows.Select(x => x.LegacySqlReviewId)));
            if (imported != rows.Count) throw new InvalidOperationException("Số đánh giá đã chuyển không khớp dữ liệu SQL.");
            migrations.UpdateOne(new BsonDocument("_id", MigrationId(productId)),
                new BsonDocument("$set", new BsonDocument { { "completedAt", DateTime.UtcNow }, { "sourceCount", rows.Count } }), new UpdateOptions { IsUpsert = true });
            return imported;
        }
    }
}
