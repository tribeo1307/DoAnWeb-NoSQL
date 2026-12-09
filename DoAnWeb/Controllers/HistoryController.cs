using System;
using System.Data.Entity;
using System.Linq;
using System.Threading.Tasks;
using System.Web.Mvc;
using DoAnWeb.Infrastructure;
using DoAnWeb.Models.NoSql;
using DoAnWeb.Services;

namespace DoAnWeb.Controllers
{
    [RequireLogin]
    public sealed class HistoryController : BaseController
    {
        private HistoryQuery Resolve(HistoryRequest request, out bool isAdmin, out HistoryQueryService service)
        {
            var id = CurrentUser?.Id;
            var account = db.tb_TaiKhoan.AsNoTracking().FirstOrDefault(u => u.Id == id && u.HoatDong == true);
            if (account == null) throw new UnauthorizedAccessException();
            isAdmin = account.LaQuanTri == true && (account.QuyenId ?? 1) == 1;
            var ownActor = "customer:" + account.Id;
            var actor = string.IsNullOrEmpty(request.ActorId) ? ownActor : request.ActorId;
            if (!isAdmin && actor != ownActor) throw new UnauthorizedAccessException();
            service = CassandraHistoryRuntime.QueryService();
            return service.Normalize(request, actor);
        }

        [HttpGet]
        public async Task<ActionResult> Index(HistoryRequest request)
        {
            var model = new HistoryViewModel { Request = request ?? new HistoryRequest(), TimeZone = TimeZoneInfo.Local };
            try
            {
                bool isAdmin; HistoryQueryService service;
                var query = Resolve(model.Request, out isAdmin, out service);
                model.IsAdmin = isAdmin; model.TimeZone = service.TimeZone;
                model.Page = await service.QueryAsync(query);
            }
            catch (UnauthorizedAccessException) { return new HttpStatusCodeResult(403); }
            catch (ArgumentException ex) { Response.StatusCode = 400; model.ErrorMessage = ex.Message; }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceWarning("History query unavailable: {0}", ex.GetType().FullName);
                Response.StatusCode = 503; model.ErrorMessage = "Tạm thời chưa tải được lịch sử. Vui lòng thử lại sau.";
            }
            Response.TrySkipIisCustomErrors = true;
            return View(model);
        }

        [HttpGet]
        public async Task<ActionResult> Events(HistoryRequest request)
        {
            try
            {
                bool isAdmin; HistoryQueryService service;
                var query = Resolve(request ?? new HistoryRequest(), out isAdmin, out service);
                var result = await service.QueryAsync(query);
                return Json(new
                {
                    success = true,
                    items = result.Items.Select(item => new { eventId = item.EventId, actorId = item.ActorId, customerId = item.CustomerId,
                        occurredAt = item.OccurredAt.ToUniversalTime().ToString("o"), actionType = item.ActionType, productId = item.ProductId,
                        productName = item.ProductName, searchTerm = item.SearchTerm, resultCount = item.ResultCount, quantity = item.Quantity,
                        resourceId = item.ResourceId, route = item.Route }),
                    nextCursor = result.NextCursor
                }, JsonRequestBehavior.AllowGet);
            }
            catch (Exception ex)
            {
                var validation = ex is ArgumentException;
                Response.StatusCode = ex is UnauthorizedAccessException ? 403 : validation ? 400 : 503;
                Response.TrySkipIisCustomErrors = true;
                return Json(new { success = false, message = validation ? ex.Message : "Tạm thời không truy cập được lịch sử yêu cầu." }, JsonRequestBehavior.AllowGet);
            }
        }
    }
}
