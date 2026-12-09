using System;
using System.Configuration;
using System.Data.Entity;
using System.Linq;
using DoAnWeb.Models.NoSql;
using MongoDB.Driver;

namespace DoAnWeb.Services
{
    public sealed class GraphSnapshotSource
    {
        private static readonly Lazy<IMongoCollection<ProductReviewDocument>> Reviews = new Lazy<IMongoCollection<ProductReviewDocument>>(() =>
        {
            var settings = MongoClientSettings.FromConnectionString(ConfigurationManager.ConnectionStrings["MongoDB"].ConnectionString);
            settings.ServerSelectionTimeout = TimeSpan.FromSeconds(2); settings.ConnectTimeout = TimeSpan.FromSeconds(2); settings.SocketTimeout = TimeSpan.FromSeconds(3);
            return new MongoClient(settings).GetDatabase(ConfigurationManager.AppSettings["MongoDB.DatabaseName"]).GetCollection<ProductReviewDocument>("product_reviews");
        });
        public GraphSnapshot Read()
        {
            GraphSnapshot snapshot;
            using (var db = new WebBanHangDienTuEntities())
            {
                db.Configuration.LazyLoadingEnabled = false;
                snapshot = new GraphSnapshot
                {
                    Categories = db.tb_DanhMuc.AsNoTracking().Select(c => new GraphCategory { Id = c.Id, Name = c.TenDanhMuc }).ToList(),
                    Customers = db.tb_TaiKhoan.AsNoTracking().Select(c => new GraphCustomer { Id = c.Id, Active = c.HoatDong == true }).ToList(),
                    Products = db.tb_SanPham.AsNoTracking().Select(p => new GraphProduct { Id = p.Id, Name = p.TenSanPham, CategoryId = p.DanhMucId, Available = p.HienThi != false && p.SoLuong > 0 && p.tb_DanhMuc.HienThi != false }).ToList()
                };
                var lines = db.tb_ChiTietDonHang.AsNoTracking().Where(line => line.tb_DonHang.TaiKhoanId != null && line.tb_DonHang.TrangThai >= 2 && line.tb_DonHang.TrangThai <= 5)
                    .Select(line => new { CustomerId = line.tb_DonHang.TaiKhoanId.Value, ProductId = line.SanPhamId, OrderId = line.DonHangId, Quantity = line.SoLuong }).ToList();
                snapshot.Purchases = lines.GroupBy(line => new { line.CustomerId, line.ProductId }).Select(group => new GraphPurchase
                { CustomerId = group.Key.CustomerId, ProductId = group.Key.ProductId, Quantity = group.Sum(line => line.Quantity), OrderCount = group.Select(line => line.OrderId).Distinct().Count() }).ToList();
            }
            try
            {
                var projection = Builders<ProductReviewDocument>.Projection.Include(r => r.Id).Include(r => r.CustomerId).Include(r => r.ProductId).Include(r => r.Rating);
                snapshot.Reviews = Reviews.Value.Find(review => review.CustomerId > 0 && review.IsVisible && !review.IsDeleted && review.Rating >= 1 && review.Rating <= 5)
                    .Project<ProductReviewDocument>(projection).ToList().Select(review => new GraphReview { Id = review.Id, CustomerId = review.CustomerId.Value, ProductId = review.ProductId, Rating = review.Rating.Value }).ToList();
            }
            catch (Exception ex) { System.Diagnostics.Trace.TraceWarning("Graph review synchronization deferred: {0}", ex.GetType().FullName); }
            return snapshot;
        }
    }
}
