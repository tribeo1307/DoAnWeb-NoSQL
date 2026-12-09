using System;
using System.Collections.Generic;
using System.Globalization;
using System.Web.Mvc;
using DoAnWeb.Infrastructure;
using DoAnWeb.Models;
using DoAnWeb.Models.NoSql;

namespace DoAnWeb.Filters
{
    public sealed class HistoryLoggingFilter : ActionFilterAttribute
    {
        private const string CaptureKey = "DoAnWeb.Cassandra.HistoryCapture";
        private sealed class Capture
        {
            public string Controller, Action, Term, ResourceId;
            public int? ProductId, Quantity;
            public HistoryActor Before;
        }
        public override void OnActionExecuting(ActionExecutingContext context)
        {
            if (context.IsChildAction || !CassandraOptions.Enabled) return;
            var controller = context.ActionDescriptor.ControllerDescriptor.ControllerName;
            if (controller != "SanPham" && controller != "Search" && controller != "GioHang" && controller != "ThanhToan" && controller != "Account" && controller != "ProductFeedback") return;
            try
            {
                // Capture only this allowlist. Never capture the request body, URL query, email, password, OTP or cookies.
                var args = context.ActionParameters;
                context.HttpContext.Items[CaptureKey] = new Capture
                {
                    Controller = controller, Action = context.ActionDescriptor.ActionName,
                    Term = HistoryValidation.Limit(Convert.ToString(Argument(args, "q") ?? Argument(args, "search")), 200),
                    ProductId = Number(Argument(args, "productId") ?? Argument(args, "sanPhamId")),
                    Quantity = Number(Argument(args, "quantity") ?? Argument(args, "soLuong")),
                    ResourceId = HistoryValidation.Limit(Convert.ToString(Argument(args, "id")), 100),
                    Before = HistoryActorCookie.Current(context.HttpContext)
                };
            }
            catch (Exception ex) { Log(ex); }
        }
        public override void OnResultExecuted(ResultExecutedContext context)
        {
            if (context.IsChildAction || context.Exception != null || context.HttpContext.Response.StatusCode >= 400) return;
            var capture = context.HttpContext.Items[CaptureKey] as Capture;
            if (capture == null) return;
            context.HttpContext.Items.Remove(CaptureKey);
            try
            {
                var customer = context.HttpContext.Session?["User"] as UserSessionViewModel;
                var actor = capture.Controller == "Account" && capture.Action == "Logout" ? capture.Before :
                    customer != null ? new HistoryActor { Id = "customer:" + customer.Id, CustomerId = customer.Id } : capture.Before;
                var entry = new HistoryEvent
                {
                    EventId = Guid.NewGuid(), ActorId = actor.Id, CustomerId = actor.CustomerId, OccurredAt = DateTimeOffset.UtcNow,
                    ProductId = capture.ProductId, Quantity = capture.Quantity, Route = "/" + capture.Controller + "/" + capture.Action
                };
                var view = context.Result as ViewResult;
                var detail = view?.Model as ProductDetailViewModel;
                if (capture.Controller == "SanPham" && capture.Action == "ChiTietSP" && detail?.SanPham != null)
                {
                    entry.ActionType = "view_product"; entry.ProductId = detail.SanPham.Id;
                    entry.ProductName = HistoryValidation.Limit(detail.SanPham.TenSanPham, 500);
                }
                else if (view != null && !string.IsNullOrWhiteSpace(capture.Term) &&
                    ((capture.Controller == "Search" && capture.Action == "Index") || (capture.Controller == "SanPham" && capture.Action == "Index")))
                {
                    entry.ActionType = "search"; entry.SearchTerm = capture.Term;
                    entry.ResultCount = Number(context.Controller.ViewData["TotalResults"]);
                }
                else if (capture.Controller == "Account" && capture.Action == "Login" && context.HttpContext.Request.HttpMethod == "POST" && context.Result is RedirectToRouteResult && actor.CustomerId.HasValue)
                    entry.ActionType = "login";
                else if (capture.Controller == "Account" && capture.Action == "Logout" && capture.Before.CustomerId.HasValue && context.Result is RedirectToRouteResult)
                    entry.ActionType = "logout";
                else if (capture.Controller == "ThanhToan" && capture.Action == "Index" && context.HttpContext.Request.HttpMethod == "POST" &&
                    string.Equals(Convert.ToString((context.Result as RedirectToRouteResult)?.RouteValues["action"]), "Success", StringComparison.OrdinalIgnoreCase))
                {
                    entry.ActionType = "checkout_completed";
                    entry.ResourceId = Convert.ToString(context.Controller.TempData.Peek("OrderId"), CultureInfo.InvariantCulture);
                }
                else
                {
                    var json = context.Result as JsonResult;
                    if (!Equals(Property(json?.Data, "success"), true)) return;
                    if (capture.Controller == "Search" && capture.Action == "QuickSearch" && !string.IsNullOrWhiteSpace(capture.Term))
                    { entry.ActionType = "search"; entry.SearchTerm = capture.Term; entry.ResultCount = Number(Property(json.Data, "count")); }
                    else entry.ActionType = ActionType(capture.Controller, capture.Action);
                }
                if (entry.ActionType == null) return;
                // Document IDs are optional metadata; discard any unknown format instead of storing arbitrary form text.
                if (entry.ResourceId == null && System.Text.RegularExpressions.Regex.IsMatch(capture.ResourceId ?? "", "^[a-fA-F0-9]{24}$")) entry.ResourceId = capture.ResourceId;
                CassandraHistoryRuntime.Record(entry);
            }
            catch (Exception ex) { Log(ex); }
        }
        private static string ActionType(string controller, string action)
        {
            if (controller == "GioHang" || controller == "ThanhToan")
            {
                switch (action)
                {
                    case "AddToCart": return "cart_add"; case "UpdateQuantity": return "cart_update";
                    case "Remove": return "cart_remove"; case "ClearCart": return "cart_clear";
                    case "ApplyDiscount": return "discount_apply"; case "RemoveDiscount": return "discount_remove";
                }
            }
            if (controller == "SanPham" && action == "ThemDanhGia") return "review_create";
            if (controller == "ProductFeedback")
            {
                switch (action)
                {
                    case "CreateReview": return "review_create"; case "UpdateReview": return "review_update"; case "DeleteReview": return "review_delete";
                    case "CreateComment": return "comment_create"; case "UpdateComment": return "comment_update"; case "DeleteComment": return "comment_delete";
                }
            }
            return null;
        }
        private static object Argument(IDictionary<string, object> args, string name)
        {
            object value;
            if (args.TryGetValue(name, out value)) return value;
            foreach (var model in args.Values) { value = Property(model, name); if (value != null) return value; }
            return null;
        }
        private static object Property(object model, string name) => model?.GetType().GetProperty(name, System.Reflection.BindingFlags.Instance | System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.IgnoreCase)?.GetValue(model);
        private static int? Number(object value)
        {
            int number; return value != null && int.TryParse(Convert.ToString(value, CultureInfo.InvariantCulture), out number) ? (int?)number : null;
        }
        private static void Log(Exception ex) => System.Diagnostics.Trace.TraceWarning("History capture skipped: {0}", ex.GetType().FullName);
    }
}
