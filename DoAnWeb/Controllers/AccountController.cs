using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Mail;
using System.Text;
using System.Web;
using System.Web.Mvc;
using System.Web.Security;
using DoAnWeb.Models;

namespace DoAnWeb.Controllers
{
    /// <summary>
    /// Controller xử lý đăng nhập, đăng ký, đăng xuất, quên mật khẩu
    /// </summary>
    public class AccountController : Controller
    {
        // Khởi tạo DbContext
        private WebBanHangDienTuEntities db = new WebBanHangDienTuEntities();

        #region Đăng nhập

        /// <summary>
        /// GET: Hiển thị trang đăng nhập
        /// </summary>
        [HttpGet]
        public ActionResult Login(string returnUrl)
        {
            // Nếu đã đăng nhập rồi thì redirect về trang chủ
            if (Session["User"] != null)
            {
                return RedirectToAction("Index", "Home");
            }

            ViewBag.ReturnUrl = returnUrl;
            return View();
        }

        /// <summary>
        /// POST: Xử lý đăng nhập
        /// </summary>
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Login(LoginViewModel model, string returnUrl)
        {
            if (ModelState.IsValid)
            {
                // Tìm user trong database theo email
                var user = db.tb_TaiKhoan
                    .FirstOrDefault(u => u.Email == model.Email && u.HoatDong == true);

                if (user != null)
                {
                    // Kiểm tra mật khẩu (nên dùng hash, nhưng ở đây demo đơn giản)
                    if (user.MatKhau == model.Password)
                    {
                        // Lưu thông tin user vào session
                        var userSession = new UserSessionViewModel
                        {
                            Id = user.Id,
                            HoTen = user.HoTen,
                            Email = user.Email,
                            LaQuanTri = user.LaQuanTri ?? false
                        };

                        Session["User"] = userSession;
                        Session["UserId"] = user.Id;
                        Session["UserName"] = user.HoTen;
                        Session["IsAdmin"] = user.LaQuanTri ?? false;
                        
                        // Store user's role ID for RBAC (Role-Based Access Control)
                        // Default: Admin users get role 1, regular users get role 2 (Staff)
                        int roleId = user.QuyenId ?? (user.LaQuanTri == true ? 1 : 2);
                        Session["Role"] = roleId;
                        
                        // Debug: Log role assignment
                        System.Diagnostics.Debug.WriteLine($"Login Success - User: {user.HoTen}, Role: {roleId}, QuyenId: {user.QuyenId}, IsAdmin: {user.LaQuanTri}");

                        // Redirect logic based on returnUrl and user role
                        if (!string.IsNullOrEmpty(returnUrl) && Url.IsLocalUrl(returnUrl))
                        {
                            return Redirect(returnUrl);
                        }
                        
                        // Check if user is Admin or Staff
                        if (user.LaQuanTri == true)
                        {
                            // Redirect based on role:
                            // Role 1 (Admin) → TongQuan (Full Dashboard)
                            // Role 2 (Staff) → QLSP (Product Management - first accessible page)
                            if (roleId == 1)
                            {
                                return RedirectToAction("TongQuan", "Admin");
                            }
                            else
                            {
                                return RedirectToAction("QLSP", "Admin");
                            }
                        }
                        
                        // Default for Customers → Home page
                        return RedirectToAction("Index", "Home");
                    }
                    else
                    {
                        ModelState.AddModelError("", "Mật khẩu không đúng");
                    }
                }
                else
                {
                    ModelState.AddModelError("", "Email không tồn tại hoặc tài khoản đã bị khóa");
                }
            }

            ViewBag.ReturnUrl = returnUrl;
            return View(model);
        }

        #endregion

        #region Đăng ký

        /// <summary>
        /// POST: Xử lý đăng ký tài khoản mới
        /// </summary>
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Register(RegisterViewModel model)
        {
            if (ModelState.IsValid)
            {
                // Kiểm tra email đã tồn tại chưa
                var existingUser = db.tb_TaiKhoan.FirstOrDefault(u => u.Email == model.Email);
                if (existingUser != null)
                {
                    ModelState.AddModelError("Email", "Email này đã được đăng ký");
                    return View("Login", model);
                }

                // Tạo tài khoản mới
                var newUser = new tb_TaiKhoan
                {
                    HoTen = model.FullName,
                    Email = model.Email,
                    TenDangNhap = model.Email, // Dùng email làm tên đăng nhập
                    MatKhau = model.Password, // Nên hash mật khẩu trong thực tế
                    SoDienThoai = model.PhoneNumber,
                    LaQuanTri = false, // User thường
                    HoatDong = true // Kích hoạt ngay
                };

                try
                {
                    db.tb_TaiKhoan.Add(newUser);
                    db.SaveChanges();

                    // Thông báo thành công
                    TempData["SuccessMessage"] = "Đăng ký thành công! Vui lòng đăng nhập.";
                    return RedirectToAction("Login");
                }
                catch (Exception ex)
                {
                    ModelState.AddModelError("", "Có lỗi xảy ra: " + ex.Message);
                }
            }

            // Nếu có lỗi, trả về view Login với dữ liệu đã nhập
            return View("Login");
        }

        #endregion

        #region Quên mật khẩu

        [HttpGet]
        public ActionResult ForgotPassword() { return View(); }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult ForgotPassword(ForgotPasswordViewModel model)
        {
            if (!ModelState.IsValid) return View(model);
            var email = DoAnWeb.Services.PasswordResetService.Normalize(model.Email);
            try
            {
                var user = db.tb_TaiKhoan.FirstOrDefault(u => u.Email == email && u.HoatDong == true);
                new DoAnWeb.Services.PasswordResetService().Request(email, user?.Id ?? 0, user?.HoTen, Request.UserHostAddress);
                TempData["OtpMessage"] = "Nếu email hợp lệ và chưa vượt giới hạn gửi, bạn sẽ nhận được mã OTP. Vui lòng kiểm tra cả thư mục Spam.";
                return RedirectToAction("ResetPassword", new { email });
            }
            catch (Exception ex)
            {
                DoAnWeb.Infrastructure.RedisConnection.LogUnavailable(ex);
                ModelState.AddModelError("", "Chưa gửi được mã OTP. Vui lòng thử lại sau.");
                return View(model);
            }
        }

        [HttpGet]
        public ActionResult ResetPassword(string email)
        {
            return View(new ResetPasswordViewModel { Email = email });
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult ResetPassword(ResetPasswordViewModel model)
        {
            if (!ModelState.IsValid) return View(model);
            try
            {
                var email = DoAnWeb.Services.PasswordResetService.Normalize(model.Email);
                var customerId = new DoAnWeb.Services.PasswordResetService().Consume(email, model.Otp);
                if (customerId <= 0)
                {
                    ModelState.AddModelError("Otp", "Mã OTP không hợp lệ, đã hết hạn hoặc đã được sử dụng.");
                    return View(model);
                }
                var user = db.tb_TaiKhoan.FirstOrDefault(u => u.Id == customerId && u.Email == email && u.HoatDong == true);
                if (user == null)
                {
                    ModelState.AddModelError("", "Không thể đặt lại mật khẩu cho tài khoản này.");
                    return View(model);
                }
                // Keep compatibility with the current SQL-backed login/password format.
                user.MatKhau = model.NewPassword;
                db.SaveChanges();
                TempData["SuccessMessage"] = "Đặt lại mật khẩu thành công. Vui lòng đăng nhập bằng mật khẩu mới.";
                return RedirectToAction("Login");
            }
            catch (Exception ex)
            {
                DoAnWeb.Infrastructure.RedisConnection.LogUnavailable(ex);
                ModelState.AddModelError("", "Chưa đặt lại được mật khẩu. Vui lòng yêu cầu mã OTP mới và thử lại.");
                return View(model);
            }
        }

        #endregion

        #region Đăng xuất

        /// <summary>
        /// Đăng xuất - Clear session
        /// </summary>
        public ActionResult Logout()
        {
            // Xóa tất cả session
            Session.Clear();
            Session.Abandon();

            // Redirect về trang chủ
            return RedirectToAction("Index", "Home");
        }

        #endregion

        #region Access Denied

        /// <summary>
        /// GET: Hiển thị trang từ chối truy cập (403)
        /// </summary>
        [HttpGet]
        public ActionResult AccessDenied()
        {
            return View();
        }

        #endregion

        #region Helpers

        /// <summary>
        /// Kiểm tra user đã đăng nhập chưa (dùng cho các action cần authentication)
        /// </summary>
        protected bool IsAuthenticated()
        {
            return Session["User"] != null;
        }

        /// <summary>
        /// Lấy thông tin user hiện tại từ session
        /// </summary>
        protected UserSessionViewModel GetCurrentUser()
        {
            return Session["User"] as UserSessionViewModel;
        }

        #endregion

        /// <summary>
        /// Dispose DbContext
        /// </summary>
        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                db.Dispose();
            }
            base.Dispose(disposing);
        }
    }
}