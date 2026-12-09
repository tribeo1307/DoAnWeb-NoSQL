using System.Threading.Tasks;
using DoAnWeb.Models.NoSql;

namespace DoAnWeb.Repositories
{
    public interface IHistoryRepository
    {
        Task WriteAsync(HistoryEvent entry);
        Task<HistoryPartitionPage> ReadMonthAsync(HistoryQuery query, int month, int pageSize, byte[] pagingState);
    }
}
