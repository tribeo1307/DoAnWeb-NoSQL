using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using DoAnWeb.Models;
using DoAnWeb.Infrastructure;
using DoAnWeb.Models.NoSql;

namespace DoAnWeb.Controllers
{
    /// <summary>
    /// Controller xử lý các chức năng liên quan đến sản phẩm
    /// </summary>
    public class SanPhamController : BaseController
    {
        private const int PAGE_SIZE = 12; // Số sản phẩm trên mỗi trang
        /// <summary>
        /// GET: Hiển thị danh sách sản phẩm với filter và pagination
        /// </summary>
        /// <param name="danhMucId">ID danh mục (optional)</param>
        /// <param name="thuongHieuId">ID thương hiệu (optional)</param>
        /// <param name="giaMin">Giá tối thiểu (optional)</param>
        /// <param name="giaMax">Giá tối đa (optional)</param>
        /// <param name="loc">Bộ lọc: moi, banchay, khuyenmai (optional)</param>
        /// <param name="search">Từ khóa tìm kiếm (optional)</param>
        /// <param name="page">Số trang hiện tại (optional, default = 1)</param>
        public ActionResult Index(int? danhMucId, int? thuongHieuId, decimal? giaMin, decimal? giaMax,
            string loc, string search, int? page)
        {
            // Query cơ bản: Lấy sản phẩm đang hiển thị và còn hàng (SoLuong > 0)
            var query = db.tb_SanPham.Where(sp => sp.HienThi == true && sp.SoLuong > 0);

            // Biến lưu tên category để hiển thị
            string categoryName = "Tất cả sản phẩm";

            // Filter theo danh mục
            if (danhMucId.HasValue)
            {
                query = query.Where(sp => sp.DanhMucId == danhMucId.Value);

                // Lấy tên danh mục để hiển thị
                var danhMuc = db.tb_DanhMuc.Find(danhMucId.Value);
                if (danhMuc != null)
                {
                    categoryName = danhMuc.TenDanhMuc;
                }
            }

            // Filter theo thương hiệu
            if (thuongHieuId.HasValue)
            {
                query = query.Where(sp => sp.ThuongHieuId == thuongHieuId.Value);

                // Lấy tên thương hiệu để hiển thị
                var thuongHieu = db.tb_ThuongHieu.Find(thuongHieuId.Value);
                if (thuongHieu != null)
                {
                    categoryName = danhMucId.HasValue
                        ? $"{categoryName} - {thuongHieu.TenThuongHieu}"
                        : thuongHieu.TenThuongHieu;
                }
            }

            // Filter theo giá
            if (giaMin.HasValue)
            {
                query = query.Where(sp => sp.Gia >= giaMin.Value ||
                    (sp.GiaKhuyenMai.HasValue && sp.GiaKhuyenMai >= giaMin.Value));
            }

            if (giaMax.HasValue)
            {
                query = query.Where(sp => sp.Gia <= giaMax.Value ||
                    (sp.GiaKhuyenMai.HasValue && sp.GiaKhuyenMai <= giaMax.Value));
            }

            // Filter theo loại đặc biệt
            if (!string.IsNullOrEmpty(loc))
            {
                switch (loc.ToLower())
                {
                    case "moi":
                        query = query.Where(sp => sp.LaSanPhamMoi == true);
                        categoryName = "Sản phẩm mới";
                        break;
                    case "banchay":
                        query = query.Where(sp => sp.LaSanPhamBanChay == true);
                        categoryName = "Sản phẩm bán chạy";
                        break;
                    case "khuyenmai":
                        query = query.Where(sp => sp.GiaKhuyenMai.HasValue && sp.GiaKhuyenMai < sp.Gia);
                        categoryName = "Sản phẩm khuyến mãi";
                        break;
                }
            }

            // Search theo tên sản phẩm
            if (!string.IsNullOrEmpty(search))
            {
                query = query.Where(sp => sp.TenSanPham.Contains(search) ||
                    (sp.MoTa != null && sp.MoTa.Contains(search)));
                categoryName = $"Kết quả tìm kiếm: \"{search}\"";
            }

            // Sắp xếp
            if (!string.IsNullOrEmpty(loc))
            {
                switch (loc.ToLower())
                {
                    case "moi":
                        query = query.OrderByDescending(sp => sp.NgayTao);
                        break;
                    case "banchay":
                        query = query.OrderByDescending(sp => sp.LuotXem);
                        break;
                    case "gia-tang":
                        // Sort by price ascending (use promotional price if available, otherwise regular price)
                        query = query.OrderBy(sp => sp.GiaKhuyenMai ?? sp.Gia);
                        break;
                    case "gia-giam":
                        // Sort by price descending (use promotional price if available, otherwise regular price)
                        query = query.OrderByDescending(sp => sp.GiaKhuyenMai ?? sp.Gia);
                        break;
                    default:
                        query = query.OrderByDescending(sp => sp.NgayTao);
                        break;
                }
            }
            else
            {
                // Sắp xếp mặc định: Sản phẩm mới nhất
                query = query.OrderByDescending(sp => sp.NgayTao);
            }

            // Đếm tổng số sản phẩm trước khi phân trang
            int totalProducts = query.Count();

            // Tính toán phân trang
            int currentPage = page ?? 1;
            int totalPages = (int)Math.Ceiling((double)totalProducts / PAGE_SIZE);

            // Đảm bảo currentPage hợp lệ
            if (currentPage < 1) currentPage = 1;
            if (currentPage > totalPages && totalPages > 0) currentPage = totalPages;

            // Lấy dữ liệu theo trang
            var products = query
                .Skip((currentPage - 1) * PAGE_SIZE)
                .Take(PAGE_SIZE)
                .ToList();

            // Tạo ViewModel
            var viewModel = new ProductListViewModel
            {
                Products = products,
                CurrentCategoryName = categoryName,
                CurrentPage = currentPage,
                TotalPages = totalPages,
                TotalProducts = totalProducts,
                PageSize = PAGE_SIZE,
                DanhMucId = danhMucId,
                ThuongHieuId = thuongHieuId,
                SearchKeyword = search,
                FilterType = loc
            };

            // Lưu thông tin vào ViewBag cho breadcrumb
            ViewBag.DanhMucId = danhMucId;
            ViewBag.ThuongHieuId = thuongHieuId;

            if (danhMucId.HasValue)
            {
                var danhMuc = db.tb_DanhMuc.Find(danhMucId.Value);
                ViewBag.TenDanhMuc = danhMuc?.TenDanhMuc;
            }

            if (thuongHieuId.HasValue)
            {
                var thuongHieu = db.tb_ThuongHieu.Find(thuongHieuId.Value);
                ViewBag.TenThuongHieu = thuongHieu?.TenThuongHieu;
            }

            return View(viewModel);
        }

        /// <summary>
        /// GET: Chi tiết sản phẩm
        /// </summary>
        /// <param name="id">ID sản phẩm</param>
        [HttpGet]
        public ActionResult ChiTietSP(int id)
        {
            var details = new DoAnWeb.Services.ProductCacheService().Get(db, id);
            if (details == null) return HttpNotFound("Sản phẩm không tồn tại hoặc đã bị ẩn");
            var sanPham = details.Product;
            // SQL keeps authoritative visibility and an atomic view count, including cache hits.
            var views = db.Database.SqlQuery<int?>(
                "UPDATE tb_SanPham SET LuotXem = ISNULL(LuotXem, 0) + 1 OUTPUT INSERTED.LuotXem WHERE Id = @p0 AND (HienThi = 1 OR HienThi IS NULL)", id)
                .FirstOrDefault();
            if (!views.HasValue)
            {
                DoAnWeb.Services.ProductCacheService.Invalidate();
                return HttpNotFound("Sản phẩm không tồn tại hoặc đã bị ẩn");
            }
            sanPham.LuotXem = views;
            var viewModel = new ProductDetailViewModel
            {
                SanPham = sanPham, SanPhamLienQuan = details.Related, DanhSachAnh = details.Images
            };

            // SQL owns products; MongoDB owns reviews and comments.
            try
            {
                var feedback = MongoFeedbackFactory.Create(db);
                var actor = feedback.GetActor(CurrentUser?.Id, FeedbackOwnerCookie.GetHash(HttpContext));
                viewModel.Feedback = feedback.Panel(id, actor);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceError("Product feedback unavailable: {0}", ex.GetType().FullName);
                viewModel.Feedback = new ProductFeedbackPanelViewModel
                {
                    ProductId = id, ErrorMessage = "Tạm thời chưa tải được đánh giá và bình luận. Vui lòng thử lại sau."
                };
            }
            ViewBag.SoLuotDanhGia = viewModel.Feedback.Statistics.ReviewCount;
            ViewBag.SaoTrungBinh = viewModel.Feedback.Statistics.AverageRating;
            viewModel.TongSoDanhGia = viewModel.Feedback.Statistics.ReviewCount;
            viewModel.DiemTrungBinh = viewModel.Feedback.Statistics.AverageRating;

            // Lưu thông tin cho breadcrumb
            ViewBag.TenDanhMuc = sanPham.tb_DanhMuc?.TenDanhMuc;
            ViewBag.DanhMucId = sanPham.DanhMucId;

            return View(viewModel);
        }

        /// <summary>
        /// POST: Thêm sản phẩm vào giỏ hàng
        /// </summary>
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult ThemVaoGioHang(int sanPhamId, int soLuong = 1, string color = "")
        {
            try
            {
                if (soLuong <= 0 || soLuong > 100000)
                {
                    TempData["ErrorMessage"] = "Số lượng không hợp lệ";
                    return RedirectToAction("ChiTietSP", new { id = sanPhamId });
                }
                // Tìm sản phẩm
                var product = db.tb_SanPham.Find(sanPhamId);

                if (product == null || product.HienThi == false)
                {
                    TempData["ErrorMessage"] = "Sản phẩm không tồn tại";
                    return RedirectToAction("Index", "Home");
                }

                // Kiểm tra số lượng tồn kho
                if (product.SoLuong.HasValue && product.SoLuong.Value < soLuong)
                {
                    TempData["ErrorMessage"] = $"Chỉ còn {product.SoLuong.Value} sản phẩm trong kho";
                    return RedirectToAction("ChiTietSP", new { id = sanPhamId });
                }

                // Lấy giỏ hàng
                var cart = GetCart();

                if (product.SoLuong.HasValue && (long)(cart.GetItem(sanPhamId, color)?.Quantity ?? 0) + soLuong > product.SoLuong.Value)
                {
                    TempData["ErrorMessage"] = "Tổng số lượng trong giỏ vượt quá tồn kho.";
                    return RedirectToAction("ChiTietSP", new { id = sanPhamId });
                }

                // Tạo cart item
                var cartItem = new CartItem
                {
                    ProductId = product.Id,
                    ProductName = product.TenSanPham,
                    ProductImage = product.HinhAnh,
                    // Ưu tiên giá khuyến mãi
                    Price = product.GiaKhuyenMai.HasValue && product.GiaKhuyenMai.Value > 0
                        ? product.GiaKhuyenMai.Value
                        : product.Gia ?? 0,
                    Quantity = soLuong,
                    Color = color
                };

                // Thêm vào giỏ
                cart.AddItem(cartItem);
                SaveCart(cart);

                TempData["SuccessMessage"] = "Đã thêm sản phẩm vào giỏ hàng!";
                return RedirectToAction("ChiTietSP", new { id = sanPhamId });
            }
            catch (Exception ex)
            {
                TempData["ErrorMessage"] = "Có lỗi xảy ra: " + ex.Message;
                return RedirectToAction("ChiTietSP", new { id = sanPhamId });
            }
        }

        /// <summary>
        /// POST: Thêm đánh giá sản phẩm
        /// </summary>
        [HttpPost]
        [ValidateAntiForgeryToken]
        public JsonResult ThemDanhGia(int sanPhamId, int sao, string noiDung, string tenNguoiGui, string email)
        {
            try
            {
                if (!ModelState.IsValid) throw new ArgumentException("Dữ liệu đánh giá không hợp lệ.");
                var feedback = MongoFeedbackFactory.Create(db);
                var actor = feedback.GetActor(CurrentUser?.Id, FeedbackOwnerCookie.GetHash(HttpContext));
                var danhGia = feedback.CreateReview(sanPhamId, sao, noiDung, tenNguoiGui, email, actor);

                return Json(new
                {
                    success = true,
                    message = "Cảm ơn bạn đã đánh giá sản phẩm!",
                    review = new
                    {
                        id = danhGia.Id,
                        tenNguoiGui = danhGia.AuthorName,
                        sao = danhGia.Rating,
                        noiDung = danhGia.Content,
                        ngayTao = danhGia.CreatedAt
                    }
                });
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceError("Create review failed: {0}", ex.GetType().FullName);
                var expected = ex is ArgumentException || ex is KeyNotFoundException || ex is UnauthorizedAccessException;
                return Json(new { success = false, message = expected ? ex.Message : "Chưa lưu được đánh giá. Vui lòng thử lại sau." });
            }
        }

        /// <summary>
        /// GET: Lấy danh sách đánh giá sản phẩm (AJAX)
        /// </summary>
        [HttpGet]
        public JsonResult LayDanhGia(int sanPhamId, int page = 1, int pageSize = 5, int? sao = null, string search = null, string sort = "newest")
        {
            try
            {
                if (!ModelState.IsValid) throw new ArgumentException("Bộ lọc không hợp lệ.");
                var feedback = MongoFeedbackFactory.Create(db);
                var actor = feedback.GetActor(CurrentUser?.Id, FeedbackOwnerCookie.GetHash(HttpContext));
                var result = feedback.Reviews(new FeedbackQuery { ProductId = sanPhamId, Page = page, PageSize = pageSize, Rating = sao, Search = search, Sort = sort }, actor);
                var statistics = feedback.Statistics(sanPhamId, actor);
                var reviews = result.Items.Select(dg => new
                {
                    id = dg.Id, tenNguoiGui = dg.AuthorName, sao = dg.Rating,
                    noiDung = dg.Content, ngayTao = dg.CreatedAt, canManage = dg.CanManage
                }).ToList();

                return Json(new
                {
                    success = true,
                    reviews = reviews,
                    totalReviews = result.Total,
                    currentPage = page,
                    totalPages = result.TotalPages,
                    avgRating = statistics.AverageRating
                }, JsonRequestBehavior.AllowGet);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceError("Read reviews failed: {0}", ex.GetType().FullName);
                return Json(new { success = false, message = "Có lỗi xảy ra" }, JsonRequestBehavior.AllowGet);
            }
        }
    }
}
