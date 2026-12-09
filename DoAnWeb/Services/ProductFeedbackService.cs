using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using DoAnWeb.Models.NoSql;
using DoAnWeb.Repositories;
using MongoDB.Bson;

namespace DoAnWeb.Services
{
    public interface IFeedbackSqlLookup
    {
        bool ProductExists(int productId, bool includeHidden);
        FeedbackActor FindActiveCustomer(int customerId);
        List<ProductReviewDocument> ReadLegacyReviews(int productId);
        List<int> LegacyProductIds();
    }

    public sealed class SqlFeedbackLookup : IFeedbackSqlLookup
    {
        private readonly WebBanHangDienTuEntities db;
        public SqlFeedbackLookup(WebBanHangDienTuEntities db) { this.db = db; }
        public bool ProductExists(int productId, bool includeHidden)
        {
            return db.tb_SanPham.Any(x => x.Id == productId && (includeHidden || x.HienThi != false));
        }
        public FeedbackActor FindActiveCustomer(int customerId)
        {
            var customer = db.tb_TaiKhoan.AsNoTracking().FirstOrDefault(x => x.Id == customerId && x.HoatDong == true);
            return customer == null ? null : new FeedbackActor
            {
                CustomerId = customer.Id, Name = customer.HoTen, Email = customer.Email,
                IsAdmin = customer.LaQuanTri == true && (customer.QuyenId ?? 1) == 1
            };
        }
        public List<ProductReviewDocument> ReadLegacyReviews(int productId)
        {
            return db.tb_DanhGia.AsNoTracking().Where(x => x.SanPhamId == productId).ToList().Select(x => new ProductReviewDocument
            {
                Id = ObjectId.GenerateNewId().ToString(), ProductId = x.SanPhamId,
                LegacySqlReviewId = x.Id, CustomerId = null,
                // A supplied email is not proof of account ownership.
                AuthorName = string.IsNullOrWhiteSpace(x.TenNguoiGui) ? "Khách hàng" : x.TenNguoiGui,
                Email = x.Email, Content = x.NoiDung ?? "", Rating = x.Sao,
                IsVisible = x.HienThi == true, IsDeleted = false,
                CreatedAt = FeedbackDates.FromSql(x.NgayTao ?? new DateTime(2000, 1, 1)),
                UpdatedAt = FeedbackDates.FromSql(x.NgayTao ?? new DateTime(2000, 1, 1))
            }).ToList();
        }
        public List<int> LegacyProductIds() { return db.tb_DanhGia.Select(x => x.SanPhamId).Distinct().ToList(); }
    }

    public sealed class ProductFeedbackService
    {
        private readonly IProductFeedbackRepository repository;
        private readonly IFeedbackSqlLookup sql;
        public ProductFeedbackService(IProductFeedbackRepository repository, IFeedbackSqlLookup sql)
        {
            this.repository = repository; this.sql = sql;
        }

        public FeedbackActor GetActor(int? customerId, string guestOwnerHash)
        {
            var actor = customerId.HasValue ? sql.FindActiveCustomer(customerId.Value) : new FeedbackActor();
            if (actor == null) throw new UnauthorizedAccessException("Tài khoản không còn hoạt động. Vui lòng đăng nhập lại.");
            actor.GuestOwnerHash = guestOwnerHash;
            return actor;
        }

        private void ValidateProduct(int productId, FeedbackActor actor)
        {
            if (productId <= 0 || !sql.ProductExists(productId, actor.IsAdmin))
                throw new KeyNotFoundException("Sản phẩm không tồn tại hoặc đã bị ẩn.");
        }
        private void EnsureImported(int productId)
        {
            repository.EnsureIndexes();
            if (!repository.IsLegacyImportComplete(productId))
                repository.ImportLegacyReviews(productId, sql.ReadLegacyReviews(productId));
        }
        private static FeedbackQuery Normalize(FeedbackQuery query, FeedbackActor actor)
        {
            query = query ?? new FeedbackQuery();
            if (query.Page < 1 || query.Page > 10000 || query.PageSize < 1 || query.PageSize > 50)
                throw new ArgumentException("Trang không hợp lệ; số bản ghi mỗi trang phải từ 1 đến 50.");
            if (query.Rating.HasValue && (query.Rating < 1 || query.Rating > 5))
                throw new ArgumentException("Số sao phải từ 1 đến 5.");
            if (query.Search != null && query.Search.Length > 200)
                throw new ArgumentException("Từ khóa tối đa 200 ký tự.");
            if (!new[] { null, "", "newest", "oldest", "rating_asc", "rating_desc" }.Contains(query.Sort))
                throw new ArgumentException("Kiểu sắp xếp không hợp lệ.");
            query.IncludeHidden = actor.IsAdmin && query.IncludeHidden;
            if (!query.ProductId.HasValue && !actor.IsAdmin) throw new ArgumentException("Vui lòng chọn sản phẩm.");
            return query;
        }

        public FeedbackPage<FeedbackItemViewModel> Reviews(FeedbackQuery query, FeedbackActor actor)
        {
            query = Normalize(query, actor);
            if (query.ProductId.HasValue) { ValidateProduct(query.ProductId.Value, actor); EnsureImported(query.ProductId.Value); }
            var page = repository.FindReviews(query);
            return new FeedbackPage<FeedbackItemViewModel>
            {
                Items = page.Items.Select(x => ToView(x, actor)).ToList(), Total = page.Total, Page = page.Page, PageSize = page.PageSize
            };
        }
        public FeedbackPage<FeedbackItemViewModel> Comments(FeedbackQuery query, FeedbackActor actor)
        {
            query = Normalize(query, actor);
            if (query.ProductId.HasValue) ValidateProduct(query.ProductId.Value, actor);
            var page = repository.FindComments(query);
            return new FeedbackPage<FeedbackItemViewModel>
            {
                Items = page.Items.Select(x => ToView(x, actor)).ToList(), Total = page.Total, Page = page.Page, PageSize = page.PageSize
            };
        }
        public FeedbackStatistics Statistics(int? productId, FeedbackActor actor)
        {
            if (productId.HasValue) { ValidateProduct(productId.Value, actor); EnsureImported(productId.Value); }
            else if (!actor.IsAdmin) throw new UnauthorizedAccessException("Không có quyền xem thống kê tổng.");
            return repository.GetStatistics(productId);
        }
        public ProductFeedbackPanelViewModel Panel(int productId, FeedbackActor actor)
        {
            return new ProductFeedbackPanelViewModel
            {
                ProductId = productId,
                Reviews = Reviews(new FeedbackQuery { ProductId = productId }, actor),
                Comments = Comments(new FeedbackQuery { ProductId = productId }, actor),
                Statistics = Statistics(productId, actor)
            };
        }

        private static string ValidateContent(string content)
        {
            if (string.IsNullOrWhiteSpace(content) || content.Trim().Length > 5000)
                throw new ArgumentException("Nội dung phải có từ 1 đến 5000 ký tự.");
            return content.Trim();
        }
        private static void FillNew(ProductFeedbackDocument row, int productId, string content, string name, string email, FeedbackActor actor)
        {
            name = actor.CustomerId.HasValue ? actor.Name : name;
            email = actor.CustomerId.HasValue ? actor.Email : email;
            if (string.IsNullOrWhiteSpace(name) || name.Trim().Length > 100)
                throw new ArgumentException("Họ tên phải có từ 1 đến 100 ký tự.");
            if (!string.IsNullOrWhiteSpace(email) && (email.Length > 254 || !new EmailAddressAttribute().IsValid(email)))
                throw new ArgumentException("Email không hợp lệ.");
            if (!actor.CustomerId.HasValue && string.IsNullOrWhiteSpace(actor.GuestOwnerHash))
                throw new ArgumentException("Không xác định được người gửi. Vui lòng tải lại trang.");
            row.Id = ObjectId.GenerateNewId().ToString(); row.ProductId = productId;
            row.CustomerId = actor.CustomerId; row.AuthorName = name.Trim(); row.Email = email?.Trim();
            row.GuestOwnerHash = actor.CustomerId.HasValue ? null : actor.GuestOwnerHash;
            row.Content = ValidateContent(content); row.IsVisible = true;
            row.CreatedAt = row.UpdatedAt = DateTime.UtcNow;
        }
        public FeedbackItemViewModel CreateReview(int productId, int rating, string content, string name, string email, FeedbackActor actor)
        {
            ValidateProduct(productId, actor);
            if (rating < 1 || rating > 5) throw new ArgumentException("Số sao phải từ 1 đến 5.");
            var row = new ProductReviewDocument { Rating = rating };
            FillNew(row, productId, content, name, email, actor);
            EnsureImported(productId); repository.InsertReview(row);
            return ToView(row, actor);
        }
        public FeedbackItemViewModel CreateComment(int productId, string content, string name, string email, FeedbackActor actor)
        {
            ValidateProduct(productId, actor);
            var row = new ProductCommentDocument();
            FillNew(row, productId, content, name, email, actor); repository.InsertComment(row);
            return ToView(row, actor);
        }

        private static void ValidateId(string id)
        {
            ObjectId parsed;
            if (!ObjectId.TryParse(id, out parsed)) throw new ArgumentException("Mã phản hồi không hợp lệ.");
        }
        public static bool CanManage(ProductFeedbackDocument row, FeedbackActor actor)
        {
            return actor.IsAdmin || (row.CustomerId.HasValue && actor.CustomerId == row.CustomerId)
                || (!row.CustomerId.HasValue && !string.IsNullOrEmpty(row.GuestOwnerHash)
                    && !string.IsNullOrEmpty(actor.GuestOwnerHash) && row.GuestOwnerHash == actor.GuestOwnerHash);
        }
        private static void Authorize(ProductFeedbackDocument row, FeedbackActor actor)
        {
            if (row == null) throw new KeyNotFoundException("Phản hồi không tồn tại hoặc đã bị xóa.");
            if (!CanManage(row, actor)) throw new UnauthorizedAccessException("Bạn không có quyền sửa hoặc xóa phản hồi này.");
        }
        public FeedbackItemViewModel UpdateReview(string id, string content, int rating, bool? isVisible, FeedbackActor actor)
        {
            ValidateId(id); var row = repository.GetReview(id); Authorize(row, actor);
            ValidateProduct(row.ProductId, actor);
            if (rating < 1 || rating > 5) throw new ArgumentException("Số sao phải từ 1 đến 5.");
            row.Content = ValidateContent(content); row.Rating = rating; row.UpdatedAt = DateTime.UtcNow;
            if (isVisible.HasValue && actor.IsAdmin) row.IsVisible = isVisible.Value;
            if (!repository.UpdateReview(row)) throw new KeyNotFoundException("Phản hồi vừa bị xóa.");
            return ToView(row, actor);
        }
        public FeedbackItemViewModel UpdateComment(string id, string content, bool? isVisible, FeedbackActor actor)
        {
            ValidateId(id); var row = repository.GetComment(id); Authorize(row, actor);
            ValidateProduct(row.ProductId, actor);
            row.Content = ValidateContent(content); row.UpdatedAt = DateTime.UtcNow;
            if (isVisible.HasValue && actor.IsAdmin) row.IsVisible = isVisible.Value;
            if (!repository.UpdateComment(row)) throw new KeyNotFoundException("Phản hồi vừa bị xóa.");
            return ToView(row, actor);
        }
        public void DeleteReview(string id, FeedbackActor actor)
        {
            ValidateId(id); var row = repository.GetReview(id); Authorize(row, actor);
            if (!repository.DeleteReview(id)) throw new KeyNotFoundException("Phản hồi vừa bị xóa.");
        }
        public void DeleteComment(string id, FeedbackActor actor)
        {
            ValidateId(id); var row = repository.GetComment(id); Authorize(row, actor);
            if (!repository.DeleteComment(id)) throw new KeyNotFoundException("Phản hồi vừa bị xóa.");
        }
        public long ImportAllLegacy(FeedbackActor actor)
        {
            if (!actor.IsAdmin) throw new UnauthorizedAccessException("Chỉ quản trị viên được chuyển dữ liệu.");
            long total = 0;
            foreach (var productId in sql.LegacyProductIds()) total += repository.ImportLegacyReviews(productId, sql.ReadLegacyReviews(productId));
            return total;
        }
        private static FeedbackItemViewModel ToView(ProductFeedbackDocument row, FeedbackActor actor)
        {
            var review = row as ProductReviewDocument;
            return new FeedbackItemViewModel
            {
                Id = row.Id, ProductId = row.ProductId, AuthorName = row.AuthorName, Content = row.Content,
                Rating = review?.Rating, CreatedAt = FeedbackDates.Format(row.CreatedAt), IsVisible = row.IsVisible,
                CanManage = CanManage(row, actor)
            };
        }
    }
}
