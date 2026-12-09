using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Cassandra;
using DoAnWeb.Infrastructure;
using DoAnWeb.Models.NoSql;

namespace DoAnWeb.Repositories
{
    public sealed class CassandraHistoryRepository : IHistoryRepository
    {
        private readonly Func<ISession> session;
        private readonly string keyspace;
        private readonly int retentionDays;
        private readonly ConcurrentDictionary<string, PreparedStatement> prepared = new ConcurrentDictionary<string, PreparedStatement>();
        private const string Columns = "actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, search_term, result_count, quantity, resource_id, route";
        public CassandraHistoryRepository(CassandraConnection connection) : this(connection.GetSession, connection.Keyspace, connection.RetentionDays) { }
        public CassandraHistoryRepository(Func<ISession> session, string keyspace, int retentionDays)
        { CassandraSchema.ValidateKeyspace(keyspace); this.session = session; this.keyspace = keyspace; this.retentionDays = retentionDays; }
        private PreparedStatement Prepare(string cql) => prepared.GetOrAdd(cql, statement => session().Prepare(statement));

        public async Task WriteAsync(HistoryEvent entry)
        {
            HistoryValidation.ValidateEvent(entry);
            var ttl = (int)Math.Ceiling((entry.OccurredAt.AddDays(retentionDays) - DateTimeOffset.UtcNow).TotalSeconds);
            if (ttl <= 0) return;
            var tables = new List<string> { "user_actions_by_user_month", "user_actions_by_type_month" };
            if (entry.ActionType == "view_product") tables.Add("product_views_by_user_month");
            if (entry.ActionType == "search") tables.Add("search_history_by_user_month");
            var batch = new BatchStatement();
            batch.SetBatchType(BatchType.Logged); batch.SetIdempotence(true);
            foreach (var table in tables)
            {
                var statement = Prepare("INSERT INTO " + keyspace + "." + table + " (" + Columns + ") VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) USING TTL ?");
                batch.Add(statement.Bind(entry.ActorId, entry.MonthBucket, entry.OccurredAt, entry.EventId, entry.CustomerId, entry.ActionType, entry.ProductId,
                    entry.ProductName, entry.SearchTerm, entry.ResultCount, entry.Quantity, entry.ResourceId, entry.Route, ttl));
            }
            await session().ExecuteAsync(batch).ConfigureAwait(false);
        }

        public async Task<HistoryPartitionPage> ReadMonthAsync(HistoryQuery query, int month, int pageSize, byte[] pagingState)
        {
            var table = query.Kind == "views" ? "product_views_by_user_month" : query.Kind == "searches" ? "search_history_by_user_month" :
                string.IsNullOrEmpty(query.ActionType) ? "user_actions_by_user_month" : "user_actions_by_type_month";
            var byType = table == "user_actions_by_type_month";
            var cql = "SELECT " + Columns + " FROM " + keyspace + "." + table + " WHERE actor_id = ? AND month_bucket = ?" +
                (byType ? " AND action_type = ?" : "") + " AND occurred_at >= ? AND occurred_at < ?";
            var parameters = new List<object> { query.ActorId, month };
            if (byType) parameters.Add(query.ActionType);
            parameters.Add(query.FromUtc); parameters.Add(query.ToUtcExclusive);
            var statement = Prepare(cql).Bind(parameters.ToArray());
            statement.SetAutoPage(false); statement.SetPageSize(pageSize); statement.SetPagingState(pagingState); statement.SetIdempotence(true);
            var rows = await session().ExecuteAsync(statement).ConfigureAwait(false);
            return new HistoryPartitionPage
            {
                Items = rows.Select(row => new HistoryEvent
                {
                    ActorId = row.GetValue<string>("actor_id"), CustomerId = (int?)row["customer_id"], EventId = row.GetValue<Guid>("event_id"),
                    OccurredAt = row.GetValue<DateTimeOffset>("occurred_at"), ActionType = row.GetValue<string>("action_type"), ProductId = (int?)row["product_id"],
                    ProductName = row.GetValue<string>("product_name"), SearchTerm = row.GetValue<string>("search_term"), ResultCount = (int?)row["result_count"],
                    Quantity = (int?)row["quantity"], ResourceId = row.GetValue<string>("resource_id"), Route = row.GetValue<string>("route")
                }).ToList(),
                PagingState = rows.PagingState
            };
        }
    }
}
