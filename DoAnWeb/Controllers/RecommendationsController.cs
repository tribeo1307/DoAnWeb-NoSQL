using System;
using System.Threading.Tasks;
using System.Web;
using System.Web.Mvc;
using DoAnWeb.Infrastructure;
using DoAnWeb.Services;

namespace DoAnWeb.Controllers
{
    public sealed class RecommendationsController : BaseController
    {
        [HttpGet]
        public async Task<ActionResult> ForProduct(int productId, int count = 4)
        {
            Response.Cache.SetCacheability(HttpCacheability.NoCache); Response.Cache.SetNoStore();
            try
            {
                DoAnWeb.Repositories.IProductGraphRepository graph = null;
                try { graph = Neo4jGraphRuntime.GetRepository(); }
                catch (Exception ex) { System.Diagnostics.Trace.TraceWarning("Graph configuration unavailable: {0}", ex.GetType().FullName); }
                var panel = await new ProductRecommendationService(db, graph).ForProductAsync(productId, CurrentUser?.Id, count);
                return PartialView("_Recommendations", panel);
            }
            catch (ArgumentException) { return new HttpStatusCodeResult(400); }
            catch (System.Collections.Generic.KeyNotFoundException) { return HttpNotFound(); }
        }
    }
}
