using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Web.Mvc;
using DoAnWeb.Infrastructure;
using DoAnWeb.Models.NoSql;
using DoAnWeb.Services;

namespace DoAnWeb.Controllers
{
    public class ProductFeedbackController : BaseController
    {
        private FeedbackActor Actor(ProductFeedbackService service)
        {
            return service.GetActor(CurrentUser?.Id, FeedbackOwnerCookie.GetHash(HttpContext));
        }
        private JsonResult Execute(Func<ProductFeedbackService, FeedbackActor, object> action, bool allowGet = false)
        {
            try
            {
                if (!ModelState.IsValid) throw new ArgumentException("Dữ liệu gửi lên không hợp lệ.");
                var service = MongoFeedbackFactory.Create(db);
                var actor = Actor(service);
                return Json(action(service, actor), allowGet ? JsonRequestBehavior.AllowGet : JsonRequestBehavior.DenyGet);
            }
            catch (Exception ex)
            {
                string message;
                if (ex is UnauthorizedAccessException) { Response.StatusCode = 403; message = ex.Message; }
                else if (ex is KeyNotFoundException) { Response.StatusCode = 404; message = ex.Message; }
                else if (ex is ArgumentException) { Response.StatusCode = 400; message = ex.Message; }
                else
                {
                    Response.StatusCode = 503; message = "Tạm thời không truy cập được phản hồi sản phẩm. Vui lòng thử lại sau.";
                    Trace.TraceError("MongoDB feedback: {0}", ex.GetType().FullName);
                }
                Response.TrySkipIisCustomErrors = true;
                return Json(new { success = false, message }, allowGet ? JsonRequestBehavior.AllowGet : JsonRequestBehavior.DenyGet);
            }
        }

        [HttpGet]
        public JsonResult Reviews(FeedbackQuery query)
        {
            return Execute((service, actor) => new { success = true, page = service.Reviews(query, actor), statistics = service.Statistics(query.ProductId, actor) }, true);
        }
        [HttpGet]
        public JsonResult Comments(FeedbackQuery query)
        {
            return Execute((service, actor) => new { success = true, page = service.Comments(query, actor), statistics = service.Statistics(query.ProductId, actor) }, true);
        }
        [HttpGet]
        public JsonResult Statistics(int? productId)
        {
            return Execute((service, actor) => new { success = true, statistics = service.Statistics(productId, actor) }, true);
        }
        [HttpPost, ValidateAntiForgeryToken]
        public JsonResult CreateReview(int productId, int rating, string content, string authorName, string email)
        {
            return Execute((service, actor) => new { success = true, item = service.CreateReview(productId, rating, content, authorName, email, actor) });
        }
        [HttpPost, ValidateAntiForgeryToken]
        public JsonResult CreateComment(int productId, string content, string authorName, string email)
        {
            return Execute((service, actor) => new { success = true, item = service.CreateComment(productId, content, authorName, email, actor) });
        }
        [HttpPost, ValidateAntiForgeryToken]
        public JsonResult UpdateReview(string id, string content, int rating, bool? isVisible)
        {
            return Execute((service, actor) => new { success = true, item = service.UpdateReview(id, content, rating, isVisible, actor) });
        }
        [HttpPost, ValidateAntiForgeryToken]
        public JsonResult UpdateComment(string id, string content, bool? isVisible)
        {
            return Execute((service, actor) => new { success = true, item = service.UpdateComment(id, content, isVisible, actor) });
        }
        [HttpPost, ValidateAntiForgeryToken]
        public JsonResult DeleteReview(string id)
        {
            return Execute((service, actor) => { service.DeleteReview(id, actor); return new { success = true }; });
        }
        [HttpPost, ValidateAntiForgeryToken]
        public JsonResult DeleteComment(string id)
        {
            return Execute((service, actor) => { service.DeleteComment(id, actor); return new { success = true }; });
        }
        [HttpPost, ValidateAntiForgeryToken]
        public JsonResult ImportLegacyReviews()
        {
            return Execute((service, actor) => new { success = true, imported = service.ImportAllLegacy(actor) });
        }
        [HttpGet, RequireAdmin]
        public ActionResult Manage()
        {
            // Re-check the SQL account; a stale session must not grant moderation access.
            try
            {
                var service = MongoFeedbackFactory.Create(db);
                var actor = Actor(service);
                if (!actor.IsAdmin) return new HttpStatusCodeResult(403);
                return View(new ProductFeedbackPanelViewModel
                {
                    ManageAll = true,
                    Reviews = service.Reviews(new FeedbackQuery { IncludeHidden = true }, actor),
                    Comments = service.Comments(new FeedbackQuery { IncludeHidden = true }, actor),
                    Statistics = service.Statistics(null, actor)
                });
            }
            catch (UnauthorizedAccessException) { return new HttpStatusCodeResult(403); }
            catch (Exception ex)
            {
                Trace.TraceError("Feedback management unavailable: {0}", ex.GetType().FullName);
                return View(new ProductFeedbackPanelViewModel { ManageAll = true, ErrorMessage = "Tạm thời chưa truy cập được phản hồi. Vui lòng thử lại sau." });
            }
        }
    }
}
