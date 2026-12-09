using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using DoAnWeb.Infrastructure;
using DoAnWeb.Models.NoSql;
using Neo4j.Driver;

namespace DoAnWeb.Repositories
{
    public sealed class Neo4jProductGraphRepository : IProductGraphRepository
    {
        private readonly Neo4jConnection connection;
        public Neo4jProductGraphRepository(Neo4jConnection connection) { this.connection = connection; }
        private static object Rows<T>(IEnumerable<T> rows) => rows.Select(row => row.GetType().GetProperties().ToDictionary(property => property.Name, property => property.GetValue(row))).ToArray();
        private static async Task Run(IAsyncQueryRunner runner, string query, object parameters)
        { var cursor = await runner.RunAsync(query, parameters).ConfigureAwait(false); await cursor.ConsumeAsync().ConfigureAwait(false); }
        public Task SynchronizeAsync(GraphSnapshot snapshot)
        {
            if (snapshot == null || snapshot.Products.Any(p => p.Id <= 0 || p.CategoryId <= 0) || snapshot.Customers.Any(c => c.Id <= 0) || snapshot.Categories.Any(c => c.Id <= 0)) throw new ArgumentException("Invalid graph snapshot.");
            var token = Guid.NewGuid().ToString("N");
            var dataset = connection.Dataset;
            return connection.WriteAsync(async tx =>
            {
                await Run(tx, "UNWIND $rows AS row MERGE (c:Category {dataset:$dataset, sqlId:row.Id}) SET c.name=row.Name, c.syncToken=$token", new { dataset, token, rows = Rows(snapshot.Categories) });
                await Run(tx, "UNWIND $rows AS row MERGE (c:Customer {dataset:$dataset, sqlId:row.Id}) SET c.active=row.Active, c.syncToken=$token", new { dataset, token, rows = Rows(snapshot.Customers) });
                await Run(tx, "UNWIND $rows AS row MERGE (p:Product {dataset:$dataset, sqlId:row.Id}) SET p.name=row.Name, p.available=row.Available, p.syncToken=$token WITH p,row MATCH (c:Category {dataset:$dataset,sqlId:row.CategoryId}) MERGE (p)-[r:BELONGS_TO]->(c) SET r.syncToken=$token", new { dataset, token, rows = Rows(snapshot.Products) });
                await Run(tx, "MATCH (n {dataset:$dataset}) WHERE (n:Product OR n:Customer OR n:Category) AND (n.syncToken IS NULL OR n.syncToken<>$token) DETACH DELETE n", new { dataset, token });
                await Run(tx, "MATCH (:Product {dataset:$dataset})-[r:BELONGS_TO]->() WHERE r.syncToken IS NULL OR r.syncToken<>$token DELETE r", new { dataset, token });
                await Run(tx, "UNWIND $rows AS row MATCH (c:Customer {dataset:$dataset,sqlId:row.CustomerId}), (p:Product {dataset:$dataset,sqlId:row.ProductId}) MERGE (c)-[r:PURCHASED]->(p) SET r.quantity=row.Quantity, r.orderCount=row.OrderCount, r.syncToken=$token", new { dataset, token, rows = Rows(snapshot.Purchases) });
                await Run(tx, "MATCH (:Customer {dataset:$dataset})-[r:PURCHASED]->() WHERE r.syncToken IS NULL OR r.syncToken<>$token DELETE r", new { dataset, token });
                if (snapshot.Reviews != null)
                {
                    await Run(tx, "UNWIND $rows AS row MATCH (c:Customer {dataset:$dataset,sqlId:row.CustomerId}), (p:Product {dataset:$dataset,sqlId:row.ProductId}) MERGE (c)-[r:REVIEWED {reviewId:row.Id}]->(p) SET r.rating=row.Rating, r.syncToken=$token", new { dataset, token, rows = Rows(snapshot.Reviews) });
                    await Run(tx, "MATCH (:Customer {dataset:$dataset})-[r:REVIEWED]->() WHERE r.syncToken IS NULL OR r.syncToken<>$token DELETE r", new { dataset, token });
                }
                await Run(tx, "MATCH (:Customer {dataset:$dataset})-[r:VIEWED]->() WHERE r.lastViewedAt < $cutoff DELETE r", new { dataset, cutoff = DateTimeOffset.UtcNow.AddDays(-90).ToUnixTimeMilliseconds() });
            });
        }
        public Task RecordViewAsync(GraphViewEvent entry)
        {
            if (entry == null || entry.CustomerId <= 0 || entry.ProductId <= 0 || entry.Id == Guid.Empty || entry.ViewedAt > DateTimeOffset.UtcNow.AddMinutes(5) || entry.ViewedAt.Year < 2000) throw new ArgumentException("Invalid graph view.");
            return connection.WriteAsync(tx => Run(tx,
                "MATCH (c:Customer {dataset:$dataset,sqlId:$customerId}), (p:Product {dataset:$dataset,sqlId:$productId}) WHERE c.active=true MERGE (c)-[r:VIEWED]->(p) SET r.lastViewedAt=CASE WHEN r.lastViewedAt IS NULL OR r.lastViewedAt < $at THEN $at ELSE r.lastViewedAt END",
                new { dataset = connection.Dataset, customerId = entry.CustomerId, productId = entry.ProductId, at = entry.ViewedAt.ToUnixTimeMilliseconds() }));
        }
        public Task<List<GraphCandidate>> RecommendAsync(int productId, int? customerId, int limit)
        {
            if (productId <= 0 || customerId <= 0 || limit < 1 || limit > 100) throw new ArgumentException("Invalid graph recommendation request.");
            // Each branch follows explicit graph relationships. Positive reviews are >= 4 stars.
            const string query = @"
CALL {
 MATCH (:Product {dataset:$dataset,sqlId:$productId})-[:BELONGS_TO]->(:Category)<-[:BELONGS_TO]-(p:Product)
 RETURN p, 5.0 AS weight
 UNION ALL
 MATCH (me:Customer {dataset:$dataset,sqlId:$customerId})-[interest:VIEWED|PURCHASED|REVIEWED]->(seed:Product)
 WHERE me.active=true AND (type(interest)<>'REVIEWED' OR interest.rating>=4) AND (type(interest)<>'VIEWED' OR interest.lastViewedAt >= $cutoff)
 WITH DISTINCT seed LIMIT 30
 MATCH (seed)-[:BELONGS_TO]->(:Category)<-[:BELONGS_TO]-(p:Product)
 RETURN p, 3.0 AS weight
 UNION ALL
 MATCH (:Product {dataset:$dataset,sqlId:$productId})<-[a:VIEWED|PURCHASED|REVIEWED]-(peer:Customer)-[b:VIEWED|PURCHASED|REVIEWED]->(p:Product)
 WHERE peer.active=true AND (type(a)<>'REVIEWED' OR a.rating>=4) AND (type(b)<>'REVIEWED' OR b.rating>=4)
 AND (type(a)<>'VIEWED' OR a.lastViewedAt >= $cutoff) AND (type(b)<>'VIEWED' OR b.lastViewedAt >= $cutoff)
 RETURN p, CASE type(b) WHEN 'PURCHASED' THEN 6.0 WHEN 'REVIEWED' THEN 4.0 ELSE 2.0 END AS weight
}
WITH p, sum(weight) AS score
WHERE p.dataset=$dataset AND p.sqlId<>$productId AND p.available=true
AND NOT EXISTS { MATCH (:Customer {dataset:$dataset,sqlId:$customerId})-[:PURCHASED]->(p) }
RETURN p.sqlId AS productId, score ORDER BY score DESC, productId ASC LIMIT $limit";
            return connection.ReadAsync(async tx =>
            {
                var cursor = await tx.RunAsync(query, new { dataset = connection.Dataset, productId, customerId = customerId ?? 0, cutoff = DateTimeOffset.UtcNow.AddDays(-90).ToUnixTimeMilliseconds(), limit });
                return await cursor.ToListAsync(record => new GraphCandidate { ProductId = record["productId"].As<int>(), Score = record["score"].As<double>() }).ConfigureAwait(false);
            });
        }
    }
}
