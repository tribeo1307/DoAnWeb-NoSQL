using System.Web;
using System.Web.Mvc;

namespace DoAnWeb
{
    public class FilterConfig
    {
        public static void RegisterGlobalFilters(GlobalFilterCollection filters)
        {
            filters.Add(new HandleErrorAttribute());
            filters.Add(new DoAnWeb.Filters.HistoryLoggingFilter());
            filters.Add(new DoAnWeb.Filters.Neo4jActivityFilter());
        }
    }
}
