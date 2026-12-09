using System.Collections.Generic;
using System.Threading.Tasks;
using DoAnWeb.Models.NoSql;

namespace DoAnWeb.Repositories
{
    public interface IProductGraphRepository
    {
        Task SynchronizeAsync(GraphSnapshot snapshot);
        Task RecordViewAsync(GraphViewEvent entry);
        Task<List<GraphCandidate>> RecommendAsync(int productId, int? customerId, int limit);
    }
}
