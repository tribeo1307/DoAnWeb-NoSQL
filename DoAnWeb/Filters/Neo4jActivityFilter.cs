using System.Web.Mvc;
using DoAnWeb.Infrastructure;
using DoAnWeb.Models;

namespace DoAnWeb.Filters
{
    public sealed class Neo4jActivityFilter : ActionFilterAttribute
    {
        public override void OnResultExecuted(ResultExecutedContext context)
        {
            if (context.IsChildAction || context.Exception != null || context.HttpContext.Response.StatusCode >= 400 || context.HttpContext.Request.HttpMethod != "GET") return;
            var detail = (context.Result as ViewResult)?.Model as ProductDetailViewModel;
            var customer = context.HttpContext.Session?["User"] as UserSessionViewModel;
            if (detail?.SanPham != null && customer != null) Neo4jGraphRuntime.RecordView(customer.Id, detail.SanPham.Id);
        }
    }
}
