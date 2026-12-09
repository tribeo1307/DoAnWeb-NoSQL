using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Reflection;
using System.Web.Mvc;
using System.Xml;
using DoAnWeb.Controllers;
using DoAnWeb.Models.NoSql;
using DoAnWeb.Repositories;
using DoAnWeb.Services;
using MongoDB.Bson;
using MongoDB.Driver;
using Newtonsoft.Json;

internal static class Program
{
    private static int assertions;
    private static void Check(bool condition, string label)
    {
        if (!condition) throw new Exception("FAIL: " + label);
        assertions++; Console.WriteLine("PASS: " + label);
    }
    private static void Reject<T>(Action action, string label) where T : Exception
    {
        try { action(); } catch (T) { Check(true, label); return; }
        throw new Exception("FAIL: " + label + " (request was accepted)");
    }
    private static FeedbackQuery Query(int id, string search = null, int? rating = null, string sort = "newest", int page = 1, int size = 5, bool hidden = false)
    {
        return new FeedbackQuery { ProductId = id, Search = search, Rating = rating, Sort = sort, Page = page, PageSize = size, IncludeHidden = hidden };
    }
    public static int Main(string[] args)
    {
        if (args.Length > 0 && args[0] == "--probe-sql") return ProbeSql(args[1]);
        var settings = MongoClientSettings.FromConnectionString(args.Length > 0 ? args[0] : "mongodb://127.0.0.1:27017");
        settings.ServerSelectionTimeout = TimeSpan.FromSeconds(3);
        var client = new MongoClient(settings);
        var databaseName = "doanweb_feedback_test_" + Guid.NewGuid().ToString("N");
        try
        {
            var database = client.GetDatabase(databaseName);
            database.RunCommand<BsonDocument>(new BsonDocument("ping", 1));
            var repository = new MongoProductFeedbackRepository(database);
            var sql = new FakeSql();
            var service = new ProductFeedbackService(repository, sql);
            var alice = service.GetActor(1, "alice-browser");
            var bob = service.GetActor(2, "bob-browser");
            var admin = service.GetActor(99, "admin-browser");
            var guest = service.GetActor(null, "guest-owner");
            var stranger = service.GetActor(null, "other-browser");
            Check(!bob.IsAdmin && admin.IsAdmin, "roles come from SQL lookup");
            Reject<UnauthorizedAccessException>(() => service.GetActor(7, "x"), "inactive/missing SQL customer rejected");
            Reject<KeyNotFoundException>(() => service.CreateReview(999, 5, "x", "x", null, alice), "unknown SQL product rejected");
            Reject<ArgumentException>(() => service.CreateReview(10, 6, "x", "x", null, alice), "out-of-range rating rejected");
            Reject<ArgumentException>(() => service.CreateComment(10, "  ", "x", null, alice), "blank content rejected");
            Reject<ArgumentException>(() => service.CreateComment(10, "x", "guest", "invalid-email", guest), "invalid guest email rejected");
            Reject<ArgumentException>(() => service.CreateComment(10, new string('x', 5001), "x", null, alice), "oversized content rejected");

            var initial = service.Panel(10, guest);
            Check(initial.Reviews.Total == 2 && initial.Statistics.ReviewCount == 2, "SQL visible legacy reviews imported");
            Check(initial.Statistics.RatedReviewCount == 1 && initial.Statistics.AverageRating == 2, "legacy null rating excluded from average");
            Check(sql.LegacyReads == 1 && sql.Rows.Count == 3, "read-only SQL migration executes once");
            Check(repository.IsLegacyImportComplete(10), "migration completion persisted");
            var legacy = repository.FindReviews(Query(10, hidden: true)).Items.Single(x => x.LegacySqlReviewId == 50);
            Check(legacy.CustomerId == null && legacy.GuestOwnerHash == null, "legacy email does not confer ownership");
            Reject<UnauthorizedAccessException>(() => service.UpdateReview(legacy.Id, "hijack", 5, null, alice), "matching legacy email cannot claim old review");

            var a = service.CreateReview(10, 5, "Điện trở tốt", "forged name", "forged@example.com", alice);
            var b = service.CreateReview(10, 3, "Tụ điện tốt", "ignored", null, bob);
            Check(a.AuthorName == "Alice", "logged-in author overrides submitted name");
            var rawA = database.GetCollection<BsonDocument>("product_reviews").Find(new BsonDocument("_id", ObjectId.Parse(a.Id))).Single();
            Check(rawA["productId"] == 10 && rawA["customerId"] == 1 && rawA["email"] == "alice@example.com", "SQL IDs and authoritative email persisted");
            Check(rawA["createdAt"].IsBsonDateTime && rawA["updatedAt"].IsBsonDateTime, "timestamps stored as BSON dates");
            var stats = service.Statistics(10, guest);
            Check(stats.ReviewCount == 4 && stats.RatedReviewCount == 3 && stats.AverageRating == 3.3, "Mongo aggregation counts and average");
            Check(stats.RatingCounts["5"] == 1 && stats.RatingCounts["3"] == 1 && stats.RatingCounts["2"] == 1, "per-star histogram");
            Check(new System.Web.Script.Serialization.JavaScriptSerializer().Serialize(stats).Contains("RatingCounts"), "MVC 5 serializer accepts statistics dictionary");
            Check(service.Reviews(Query(10, rating: 5), guest).Items.Single().Id == a.Id, "filter by product and rating");
            Check(service.Reviews(Query(10, search: "điện trở"), guest).Total == 1, "case-insensitive Unicode search");
            Check(service.Reviews(Query(10, sort: "rating_desc"), guest).Items.First().Id == a.Id, "rating descending sort");
            Check(service.Reviews(Query(10, sort: "rating_asc"), guest).Items.First().Rating == null, "rating ascending handles legacy nulls");
            Check(service.Reviews(Query(10, sort: "oldest"), guest).Items.First().Id == legacy.Id, "oldest-first time sort");
            var page = service.Reviews(Query(10, page: 2, size: 1), guest);
            Check(page.Total == 4 && page.Items.Count == 1 && page.TotalPages == 4 && page.Page == 2, "bounded pagination and total");
            Check(sql.LegacyReads == 1, "later reads use persistent migration marker");
            Reject<ArgumentException>(() => service.Reviews(Query(10, page: 0), guest), "invalid page rejected");
            Reject<ArgumentException>(() => service.Reviews(Query(10, size: 0), guest), "zero page size rejected");
            Reject<ArgumentException>(() => service.Reviews(Query(10, size: 51), guest), "unbounded page size rejected");
            Reject<ArgumentException>(() => service.Reviews(Query(10, search: new string('x', 201)), guest), "long search rejected");
            Reject<ArgumentException>(() => service.Reviews(Query(10, sort: "inject"), guest), "unknown sort rejected");
            Reject<ArgumentException>(() => service.DeleteReview("not-an-object-id", alice), "malformed document ID rejected");
            Reject<UnauthorizedAccessException>(() => service.UpdateReview(a.Id, "stolen", 1, null, bob), "other SQL customer cannot edit review");
            Reject<UnauthorizedAccessException>(() => service.DeleteReview(a.Id, bob), "other SQL customer cannot delete review");

            service.UpdateReview(a.Id, "Đã sửa", 4, false, admin);
            Check(service.Reviews(Query(10), guest).Total == 3, "hidden review excluded from public reads");
            Check(service.Reviews(Query(10, hidden: true), guest).Total == 3, "public IncludeHidden cannot bypass visibility");
            Check(service.Reviews(Query(10, hidden: true), admin).Total == 5, "admin can inspect hidden reviews");
            service.UpdateReview(a.Id, "Chủ sở hữu sửa", 4, true, alice);
            Check(!repository.GetReview(a.Id).IsVisible, "owner cannot override admin visibility");
            service.UpdateReview(a.Id, "Hiển thị lại", 5, true, admin);
            Check(service.Statistics(10, guest).AverageRating == 3.3, "edit/show recalculates statistics");

            var guestReview = service.CreateReview(20, 5, "literal [x].* <script>alert(1)</script>", "Khách", null, guest);
            Check(service.Reviews(Query(20, search: "[x].*"), guest).Total == 1, "search regex metacharacters treated literally");
            Reject<UnauthorizedAccessException>(() => service.DeleteReview(guestReview.Id, stranger), "other browser cannot delete guest review");
            service.UpdateReview(guestReview.Id, "Khách đã sửa", 4, null, guest);
            Check(service.Reviews(Query(20), guest).Items.Single().Content == "Khách đã sửa", "guest owner can edit review");
            service.DeleteReview(guestReview.Id, guest);
            Check(service.Reviews(Query(20), guest).Total == 0, "guest owner can delete review");
            Reject<KeyNotFoundException>(() => service.DeleteReview(guestReview.Id, guest), "deleted feedback cannot be mutated again");

            var comment = service.CreateComment(10, "Bình luận đầu tiên", "ignored", null, alice);
            var otherComment = service.CreateComment(20, "Khách bình luận", "Khách", null, guest);
            Check(service.Comments(Query(10, search: "bình luận"), guest).Total == 1, "comments use separate collection and search");
            Check(service.Statistics(10, guest).CommentCount == 1 && service.Statistics(20, guest).CommentCount == 1, "comment statistics scoped by product");
            Reject<UnauthorizedAccessException>(() => service.UpdateComment(comment.Id, "stolen", null, bob), "comment edit ownership checked");
            service.UpdateComment(comment.Id, "Bình luận đã sửa", null, alice);
            Check(service.Comments(Query(10), guest).Items.Single().Content == "Bình luận đã sửa", "comment update persisted");
            service.UpdateComment(comment.Id, "Bình luận đã sửa", false, admin);
            Check(service.Comments(Query(10), guest).Total == 0 && service.Comments(Query(10, hidden: true), admin).Total == 1, "comment moderation and visibility");
            service.DeleteComment(comment.Id, alice);
            service.DeleteComment(otherComment.Id, guest);
            Check(service.Statistics(10, guest).CommentCount == 0, "comment delete updates counts");

            service.UpdateReview(legacy.Id, "Legacy edited in MongoDB", 4, true, admin);
            repository.ImportLegacyReviews(10, sql.ReadLegacyReviews(10));
            Check(repository.GetReview(legacy.Id).Content == "Legacy edited in MongoDB", "re-import does not overwrite Mongo edits");
            service.DeleteReview(legacy.Id, admin);
            repository.ImportLegacyReviews(10, sql.ReadLegacyReviews(10));
            Check(repository.GetReview(legacy.Id) == null, "re-import does not resurrect deleted legacy review");
            Check(database.GetCollection<BsonDocument>("product_reviews").CountDocuments(new BsonDocument("legacySqlReviewId", 50)) == 1, "unique SQL migration key prevents duplicate imports");
            Reject<UnauthorizedAccessException>(() => service.ImportAllLegacy(bob), "bulk migration restricted to admin");
            Reject<UnauthorizedAccessException>(() => service.Statistics(null, guest), "global statistics restricted to admin");
            Check(service.Statistics(null, admin).ReviewCount == service.Statistics(10, guest).ReviewCount, "admin global statistics valid");

            var json = JsonConvert.SerializeObject(service.Reviews(Query(10), alice));
            Check(!json.Contains("alice@example.com") && !json.Contains("guest-owner") && !json.Contains("GuestOwnerHash"), "public response excludes private email and owner token");
            var collections = database.ListCollectionNames().ToList();
            Check(collections.Contains("product_reviews") && collections.Contains("product_comments") && collections.Contains("feedback_migrations"), "required collections and migration metadata exist");
            Check(database.GetCollection<BsonDocument>("product_reviews").Indexes.List().ToList().Any(x => x["name"] == "reviews_legacy_sql_id" && x["unique"].AsBoolean), "unique partial legacy index installed");
            foreach (var method in typeof(ProductFeedbackController).GetMethods(BindingFlags.Public | BindingFlags.Instance | BindingFlags.DeclaredOnly).Where(x => x.IsDefined(typeof(HttpPostAttribute), true)))
                Check(method.IsDefined(typeof(ValidateAntiForgeryTokenAttribute), true), "anti-forgery on " + method.Name);
            Check(typeof(SanPhamController).GetMethod("ThemDanhGia").IsDefined(typeof(ValidateAntiForgeryTokenAttribute), true), "legacy review route retains anti-forgery");
            Console.WriteLine("SUCCESS: " + assertions + " assertions against MongoDB; SQL lookup is isolated test data.");
            return 0;
        }
        catch (Exception ex) { Console.Error.WriteLine(ex); return 1; }
        finally
        {
            // This unique database was created exclusively by this run.
            client.DropDatabase(databaseName);
        }
    }

    private static int ProbeSql(string configPath)
    {
        try
        {
            var xml = new XmlDocument(); xml.Load(configPath);
            var connection = xml.SelectSingleNode("/configuration/connectionStrings/add[@name='WebBanHangDienTuEntities']").Attributes["connectionString"].Value;
            var entity = new System.Data.Entity.Core.EntityClient.EntityConnectionStringBuilder(connection);
            var builder = new SqlConnectionStringBuilder(entity.ProviderConnectionString) { ConnectTimeout = 3 };
            using (var sql = new SqlConnection(builder.ConnectionString))
            {
                sql.Open();
                using (var command = new SqlCommand("SELECT COUNT(*) FROM dbo.tb_SanPham", sql))
                    Console.WriteLine("SQL available; products=" + command.ExecuteScalar());
            }
            return 0;
        }
        catch (Exception ex) { Console.WriteLine("SQL unavailable: " + ex.GetType().Name); return 2; }
    }

    private sealed class FakeSql : IFeedbackSqlLookup
    {
        public int LegacyReads;
        public readonly List<ProductReviewDocument> Rows = new List<ProductReviewDocument>
        {
            Legacy(50, 2, true, "alice@example.com"), Legacy(51, null, true, null), Legacy(52, 4, false, null)
        };
        private static ProductReviewDocument Legacy(int id, int? rating, bool visible, string email)
        {
            return new ProductReviewDocument { Id = ObjectId.GenerateNewId().ToString(), ProductId = 10, LegacySqlReviewId = id, AuthorName = "Legacy", Email = email,
                Content = "Legacy SQL " + id, Rating = rating, IsVisible = visible, CreatedAt = new DateTime(2020, 1, 1, 0, id - 50, 0, DateTimeKind.Utc), UpdatedAt = DateTime.UtcNow };
        }
        public bool ProductExists(int id, bool hidden) { return id == 10 || id == 20; }
        public FeedbackActor FindActiveCustomer(int id)
        {
            if (id != 1 && id != 2 && id != 99) return null;
            return new FeedbackActor { CustomerId = id, Name = id == 1 ? "Alice" : "Bob", Email = id == 1 ? "alice@example.com" : "bob@example.com", IsAdmin = id == 99 };
        }
        public List<ProductReviewDocument> ReadLegacyReviews(int id)
        {
            LegacyReads++;
            return Rows.Where(x => x.ProductId == id).Select(x => new ProductReviewDocument
            {
                Id = ObjectId.GenerateNewId().ToString(), ProductId = x.ProductId, LegacySqlReviewId = x.LegacySqlReviewId, AuthorName = x.AuthorName, Email = x.Email,
                Content = x.Content, Rating = x.Rating, IsVisible = x.IsVisible, CreatedAt = x.CreatedAt, UpdatedAt = x.UpdatedAt
            }).ToList();
        }
        public List<int> LegacyProductIds() { return new List<int> { 10 }; }
    }
}
