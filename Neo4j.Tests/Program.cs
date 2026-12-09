using System;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;
using DoAnWeb.Infrastructure;
using DoAnWeb.Models.NoSql;
using DoAnWeb.Repositories;
using DoAnWeb.Services;
using Neo4j.Driver;

internal static class Program
{
    private static int checks;
    internal static void Check(bool value, string label) { if (!value) throw new Exception("FAIL: " + label); checks++; Console.WriteLine("PASS: " + label); }
    internal static Neo4jOptions Options()
    {
        var options = Neo4jOptions.FromConfiguration();
        if (!Regex.IsMatch(options.Dataset ?? "", "^dw_graph_test_[a-f0-9]{32}$")) throw new Exception("Only an isolated graph test dataset is allowed.");
        options.TimeoutMilliseconds = 10000; return options;
    }
    internal static Task<long> Count(Neo4jConnection connection, string pattern, string condition = "true") => connection.ReadAsync(async tx =>
    {
        var cursor = await tx.RunAsync("MATCH " + pattern + " WHERE " + condition + " RETURN count(*) AS count", new { dataset = connection.Dataset });
        return (await cursor.SingleAsync())["count"].As<long>();
    });
    internal static Task Cleanup(Neo4jConnection connection)
    {
        if (!Regex.IsMatch(connection.Dataset, "^dw_graph_test_[a-f0-9]{32}$")) throw new Exception("Unsafe cleanup dataset.");
        return connection.WriteAsync(async tx => { var cursor = await tx.RunAsync("MATCH (n {dataset:$dataset}) DETACH DELETE n", new { dataset = connection.Dataset }); await cursor.ConsumeAsync(); });
    }
    private static int Main(string[] args)
    {
        try
        {
            if (args.Length == 2 && args[0] == "--http") HttpTests.Run(args[1]);
            else if (args.Length == 3 && args[0] == "--offline") HttpTests.RunOffline(args[1], args[2]);
            else if (args.Length == 1 && args[0] == "--cleanup") { using (var c = new Neo4jConnection(Options())) Cleanup(c).GetAwaiter().GetResult(); return 0; }
            else Run().GetAwaiter().GetResult();
            Console.WriteLine("SUCCESS: " + checks + " Neo4j assertions."); return 0;
        }
        catch (Exception ex) { Console.Error.WriteLine(ex); return 1; }
    }
    private sealed class UnavailableRepository : IProductGraphRepository
    {
        public IProductGraphRepository Inner; public bool Offline;
        public Task SynchronizeAsync(GraphSnapshot value) => Inner.SynchronizeAsync(value);
        public Task<List<GraphCandidate>> RecommendAsync(int product, int? customer, int limit) => Inner.RecommendAsync(product, customer, limit);
        public Task RecordViewAsync(GraphViewEvent entry) { if (Offline) throw new IOException("Test outage"); return Inner.RecordViewAsync(entry); }
    }
    private static async Task Run()
    {
        var options = Options();
        var queuePath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "graph_outbox_test_" + Guid.NewGuid().ToString("N"));
        using (var connection = new Neo4jConnection(options))
        {
            try
            {
                var version = await connection.ReadAsync(async tx => { var result = await tx.RunAsync("CALL dbms.components() YIELD versions RETURN versions[0] AS version"); return (await result.SingleAsync())["version"].As<string>(); });
                Check(version.StartsWith("5.26."), "netstandard2.0 driver connects to actual Neo4j 5.26 from net472");
                var repository = new Neo4jProductGraphRepository(connection);
                var snapshot = new GraphSnapshot
                {
                    Categories = new List<GraphCategory> { new GraphCategory { Id = 10, Name = "Điện trở" }, new GraphCategory { Id = 20, Name = "Tụ điện" }, new GraphCategory { Id = 30, Name = "Unrelated" } },
                    Customers = new List<GraphCustomer> { new GraphCustomer { Id = 1, Active = true }, new GraphCustomer { Id = 2, Active = true }, new GraphCustomer { Id = 3, Active = false } },
                    Products = Enumerable.Range(101, 6).Select(id => new GraphProduct { Id = id, CategoryId = id <= 102 || id == 106 ? 10 : id <= 104 ? 20 : 30, Name = id == 101 ? "Điện trở ' MATCH (n) DETACH DELETE n" : "Product " + id, Available = id != 106 }).ToList(),
                    Purchases = new List<GraphPurchase> { new GraphPurchase { CustomerId = 2, ProductId = 103, Quantity = 2, OrderCount = 1 }, new GraphPurchase { CustomerId = 1, ProductId = 104, Quantity = 1, OrderCount = 1 } },
                    Reviews = new List<GraphReview> { new GraphReview { Id = "review-positive", CustomerId = 2, ProductId = 101, Rating = 5 }, new GraphReview { Id = "review-negative", CustomerId = 2, ProductId = 105, Rating = 1 } }
                };
                await repository.SynchronizeAsync(snapshot);
                Check(await Count(connection, "(n {dataset:$dataset})") == 12, "three required node labels contain SQL keys");
                Check(await Count(connection, "(:Product {dataset:$dataset})-[:BELONGS_TO]->(:Category)") == 6, "all products belong to categories");
                await repository.SynchronizeAsync(snapshot);
                Check(await Count(connection, "(n {dataset:$dataset})") == 12 && await Count(connection, "(:Customer {dataset:$dataset})-[:PURCHASED]->()") == 2, "repeated snapshot does not duplicate nodes or purchase quantities");
                var view = new GraphViewEvent { CustomerId = 2, ProductId = 101 };
                await repository.RecordViewAsync(view); await repository.RecordViewAsync(view);
                Check(await Count(connection, "(:Customer {dataset:$dataset,sqlId:2})-[:VIEWED]->(:Product {sqlId:101})") == 1, "stable view replay is idempotent");
                var older = new GraphViewEvent { CustomerId = 2, ProductId = 101, ViewedAt = view.ViewedAt.AddDays(-1) }; await repository.RecordViewAsync(older);
                var stored = await connection.ReadAsync(async tx => { var cursor = await tx.RunAsync("MATCH (:Customer {dataset:$dataset,sqlId:2})-[r:VIEWED]->(:Product {sqlId:101}) RETURN r.lastViewedAt AS at", new { dataset = options.Dataset }); return (await cursor.SingleAsync())["at"].As<long>(); });
                Check(stored == view.ViewedAt.ToUnixTimeMilliseconds(), "late delivery cannot overwrite a newer view timestamp");
                await repository.RecordViewAsync(new GraphViewEvent { CustomerId = 1, ProductId = 103 });
                await repository.RecordViewAsync(new GraphViewEvent { CustomerId = 3, ProductId = 101 });
                Check(await Count(connection, "(:Customer {dataset:$dataset,sqlId:3})-[:VIEWED]->()") == 0, "inactive SQL customers do not gain graph view relationships");
                var guest = await repository.RecommendAsync(101, null, 20);
                var personal = await repository.RecommendAsync(101, 1, 20);
                Check(guest.Any(p => p.ProductId == 102), "category relationship supplies related products");
                Check(guest.First().ProductId == 103, "co-view and purchase relationships rank a cross-category product");
                Check(personal.Single(p => p.ProductId == 103).Score > guest.Single(p => p.ProductId == 103).Score, "customer interests change graph ranking");
                Check(personal.All(p => p.ProductId != 104), "already purchased products excluded for this customer");
                Check(guest.All(p => p.ProductId != 101 && p.ProductId != 106 && p.ProductId != 105), "current, unavailable and negatively reviewed unrelated products excluded");
                Check((await repository.RecommendAsync(101, null, 1)).Count == 1, "graph result count is bounded");
                var invalidRejected = false; try { await repository.RecommendAsync(101, null, 101); } catch (ArgumentException) { invalidRejected = true; }
                Check(invalidRejected, "unbounded graph request rejected locally");
                snapshot.Products.Single(p => p.Id == 102).CategoryId = 20;
                await repository.SynchronizeAsync(snapshot);
                Check(await Count(connection, "(:Product {dataset:$dataset,sqlId:102})-[:BELONGS_TO]->(:Category {sqlId:10})") == 0, "category changes remove stale membership");
                Check(await Count(connection, "(:Product {dataset:$dataset,sqlId:102})-[:BELONGS_TO]->(:Category {sqlId:20})") == 1, "category changes create current membership");
                snapshot.Purchases.Clear(); snapshot.Reviews = null; await repository.SynchronizeAsync(snapshot);
                Check(await Count(connection, "(:Customer {dataset:$dataset})-[:PURCHASED]->()") == 0, "cancelled/removed SQL purchases disappear after synchronization");
                Check(await Count(connection, "(:Customer {dataset:$dataset})-[:REVIEWED]->()") == 2, "Mongo outage preserves last successful review projection");
                snapshot.Reviews = new List<GraphReview>(); await repository.SynchronizeAsync(snapshot);
                Check(await Count(connection, "(:Customer {dataset:$dataset})-[:REVIEWED]->()") == 0, "hidden/deleted Mongo reviews are removed from graph");
                snapshot.Products.RemoveAll(p => p.Id == 105); await repository.SynchronizeAsync(snapshot);
                Check(await Count(connection, "(:Product {dataset:$dataset,sqlId:105})") == 0, "SQL product deletion removes stale node");
                var failing = new UnavailableRepository { Inner = repository, Offline = true };
                var queue = new GraphViewOutbox(queuePath, failing);
                var queued = new GraphViewEvent { CustomerId = 1, ProductId = 102 }; queue.Record(queued); queue.Record(queued);
                Check(Directory.GetFiles(queuePath, "*.json").Length == 1, "durable queue deduplicates event IDs");
                try { await queue.DrainAsync(CancellationToken.None); } catch (IOException) { }
                Check(Directory.GetFiles(queuePath, "*.json").Length == 1, "failed graph write preserves the queue file");
                failing.Offline = false; await new GraphViewOutbox(queuePath, failing).DrainAsync(CancellationToken.None);
                Check(Directory.GetFiles(queuePath, "*.json").Length == 0 && await Count(connection, "(:Customer {dataset:$dataset,sqlId:1})-[:VIEWED]->(:Product {sqlId:102})") == 1, "queue survives object restart and replays to actual Neo4j");
                File.WriteAllText(Path.Combine(queuePath, "broken.json"), "{bad"); await queue.DrainAsync(CancellationToken.None);
                Check(Directory.GetFiles(Path.Combine(queuePath, "invalid")).Length == 1, "corrupt graph queue record quarantined");
                queue.Record(new GraphViewEvent { CustomerId = 2, ProductId = 104, ViewedAt = DateTimeOffset.UtcNow.AddDays(-91) }); await queue.DrainAsync(CancellationToken.None);
                Check(await Count(connection, "(:Customer {dataset:$dataset,sqlId:2})-[:VIEWED]->(:Product {sqlId:104})") == 0, "expired view is not resurrected by queue replay");
                var foreignDataset = "dw_graph_other_" + Guid.NewGuid().ToString("N");
                await connection.WriteAsync(async tx => { var cursor = await tx.RunAsync("CREATE (:Product {dataset:$other,sqlId:101,name:'Other dataset'})", new { other = foreignDataset }); await cursor.ConsumeAsync(); });
                await Cleanup(connection);
                var untouched = await connection.ReadAsync(async tx => { var cursor = await tx.RunAsync("MATCH (p:Product {dataset:$other}) RETURN count(p) AS n", new { other = foreignDataset }); return (await cursor.SingleAsync())["n"].As<long>(); });
                Check(untouched == 1, "dataset cleanup cannot remove another application's nodes");
                await connection.WriteAsync(async tx => { var cursor = await tx.RunAsync("MATCH (p:Product {dataset:$other}) DETACH DELETE p", new { other = foreignDataset }); await cursor.ConsumeAsync(); });
            }
            finally
            {
                await Cleanup(connection);
                if (Directory.Exists(queuePath))
                {
                    var absolute = Path.GetFullPath(queuePath);
                    if (!absolute.StartsWith(Path.GetFullPath(AppDomain.CurrentDomain.BaseDirectory), StringComparison.OrdinalIgnoreCase) || (new DirectoryInfo(absolute).Attributes & FileAttributes.ReparsePoint) != 0) throw new Exception("Unsafe test queue path.");
                    Directory.Delete(absolute, true);
                }
            }
        }
    }
}
