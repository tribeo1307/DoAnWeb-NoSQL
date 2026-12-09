using System;
using System.Collections.Generic;
using System.Configuration;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;
using Cassandra;
using DoAnWeb.Infrastructure;
using DoAnWeb.Models.NoSql;
using DoAnWeb.Repositories;
using DoAnWeb.Services;

internal static class Program
{
    private static int checks;
    internal static void Check(bool value, string label)
    {
        if (!value) throw new Exception("FAIL: " + label);
        checks++; Console.WriteLine("PASS: " + label);
    }
    internal static void Reject(Action action, string label)
    {
        bool rejected = false; try { action(); } catch (ArgumentException) { rejected = true; }
        Check(rejected, label);
    }
    internal static CassandraOptions Options()
    {
        var options = CassandraOptions.FromConfiguration();
        if (!Regex.IsMatch(options.Keyspace ?? "", "^dw_hist_test_[a-f0-9]{32}$")) throw new Exception("Tests require an isolated Cassandra keyspace.");
        options.TimeoutMilliseconds = 10000;
        return options;
    }
    private static int Main(string[] args)
    {
        try
        {
            if (args.Length == 2 && args[0] == "--http") HttpTests.Run(args[1]);
            else if (args.Length == 3 && args[0] == "--offline") HttpTests.RunOffline(args[1], args[2]);
            else if (args.Length == 1 && args[0] == "--cleanup")
            {
                using (var connection = new CassandraConnection(Options())) connection.GetSession().Execute("DROP KEYSPACE " + connection.Keyspace);
                Console.WriteLine("Removed isolated Cassandra test keyspace."); return 0;
            }
            else Run().GetAwaiter().GetResult();
            Console.WriteLine("SUCCESS: " + checks + " Cassandra assertions."); return 0;
        }
        catch (Exception ex) { Console.Error.WriteLine(ex); return 1; }
    }
    internal static HistoryQueryService Service(IHistoryRepository repository)
    {
        return new HistoryQueryService(repository, new HistoryCursorCodec(ConfigurationManager.AppSettings["Cassandra.CursorSecret"]), TimeZoneInfo.FindSystemTimeZoneById("SE Asia Standard Time"));
    }
    internal static async Task<List<HistoryEvent>> ReadAll(HistoryQueryService service, HistoryRequest request, string actor)
    {
        var query = service.Normalize(request, actor);
        var result = new List<HistoryEvent>();
        for (var i = 0; i < 100; i++)
        {
            var page = await service.QueryAsync(query);
            result.AddRange(page.Items);
            if (page.NextCursor == null) return result;
            query.Cursor = page.NextCursor;
        }
        throw new Exception("History paging did not terminate.");
    }
    private static HistoryEvent Event(string action, DateTimeOffset at, int customer = 901)
    {
        return new HistoryEvent
        {
            EventId = Guid.NewGuid(), ActorId = "customer:" + customer, CustomerId = customer, ActionType = action,
            OccurredAt = at, ProductId = action == "view_product" || action == "cart_add" ? (int?)31 : null,
            ProductName = action == "view_product" ? "Điện trở tiếng Việt" : null,
            SearchTerm = action == "search" ? "Điện trở ' OR 1=1;" : null,
            ResultCount = action == "search" ? (int?)3 : null, Quantity = action == "cart_add" ? (int?)2 : null, Route = "/test/" + action
        };
    }
    private static async Task Run()
    {
        var options = Options();
        var temporaryRoot = Path.GetFullPath(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "outbox_test_" + Guid.NewGuid().ToString("N")));
        using (var connection = new CassandraConnection(options))
        {
            var session = connection.GetSession();
            try
            {
                Check(session.Execute("SELECT release_version FROM system.local").First().GetValue<string>("release_version").StartsWith("5."), "net452 driver connects to real Cassandra 5 from Windows");
                var tables = session.Execute(new SimpleStatement("SELECT table_name FROM system_schema.tables WHERE keyspace_name = ?", options.Keyspace)).Select(row => row.GetValue<string>("table_name")).ToList();
                Check(tables.Count == 4 && tables.Contains("product_views_by_user_month") && tables.Contains("search_history_by_user_month"), "keyspace contains required histories and action projection");
                var columns = session.Execute(new SimpleStatement("SELECT column_name, kind, clustering_order FROM system_schema.columns WHERE keyspace_name = ? AND table_name = ?", options.Keyspace, "product_views_by_user_month")).ToList();
                Check(columns.Where(row => row.GetValue<string>("kind") == "partition_key").Select(row => row.GetValue<string>("column_name")).OrderBy(s => s).SequenceEqual(new[] { "actor_id", "month_bucket" }), "partition key bounds history by user and month");
                Check(columns.Where(row => row.GetValue<string>("kind") == "clustering").All(row => row.GetValue<string>("clustering_order") == "desc"), "clustering sorts timestamps and unique event IDs descending");
                var repository = new CassandraHistoryRepository(connection);
                var service = Service(repository);
                var today = TimeZoneInfo.ConvertTime(DateTimeOffset.UtcNow, service.TimeZone).Date;
                var previousMonth = new DateTime(today.Year, today.Month, 1).AddMonths(-1);
                var night = new DateTimeOffset(previousMonth.AddMinutes(30), TimeSpan.FromHours(7));
                var morning = new DateTimeOffset(previousMonth.AddHours(8), TimeSpan.FromHours(7));
                var events = new[] { Event("view_product", night), Event("view_product", morning), Event("view_product", morning), Event("search", morning.AddMinutes(1)), Event("cart_add", morning.AddMinutes(2)), Event("login", morning.AddMinutes(3)) };
                foreach (var entry in events) await repository.WriteAsync(entry);
                await repository.WriteAsync(events[0]);
                await repository.WriteAsync(Event("view_product", morning, 902));
                var date = previousMonth.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
                var all = await ReadAll(service, new HistoryRequest { From = date, To = date, PageSize = 2 }, "customer:901");
                Check(all.Count == 6 && all.Select(e => e.EventId).Distinct().Count() == 6, "replaying an event is idempotent across action projections");
                Check(all.Zip(all.Skip(1), (a, b) => a.OccurredAt >= b.OccurredAt).All(value => value), "native paging remains descending across UTC month buckets");
                Check(all.All(e => e.CustomerId == 901), "history reads isolate SQL customer IDs");
                var views = await ReadAll(service, new HistoryRequest { Kind = "views", From = date, To = date, PageSize = 1 }, "customer:901");
                Check(views.Count == 3 && views.All(e => e.ProductId == 31), "view history links SQL product ID and preserves simultaneous events");
                Check(views.Any(e => e.MonthBucket == night.UtcDateTime.Year * 100 + night.UtcDateTime.Month) && views.Any(e => e.MonthBucket == morning.UtcDateTime.Year * 100 + morning.UtcDateTime.Month), "Vietnamese day query crosses UTC month boundary correctly");
                Check(views.All(e => e.ProductName == "Điện trở tiếng Việt"), "Cassandra preserves Vietnamese text");
                var searches = await ReadAll(service, new HistoryRequest { Kind = "searches", From = date, To = date }, "customer:901");
                Check(searches.Count == 1 && searches[0].SearchTerm == "Điện trở ' OR 1=1;" && searches[0].ResultCount == 3, "prepared search-history insert treats CQL-like text as data");
                var actions = await ReadAll(service, new HistoryRequest { From = date, To = date, ActionType = "cart_add" }, "customer:901");
                Check(actions.Count == 1 && actions[0].Quantity == 2, "type projection queries action without ALLOW FILTERING");
                Check((await ReadAll(service, new HistoryRequest { From = date, To = date }, "customer:902")).Count == 1, "another user's data does not enter first user's pages");
                Check((await ReadAll(service, new HistoryRequest { From = previousMonth.AddMonths(1).ToString("yyyy-MM-dd"), To = previousMonth.AddMonths(1).ToString("yyyy-MM-dd") }, "customer:901")).Count == 0, "date range excludes other dates");
                var query = service.Normalize(new HistoryRequest { From = date, To = date, PageSize = 1 }, "customer:901");
                var firstPage = await service.QueryAsync(query);
                Check(firstPage.NextCursor != null && firstPage.Items.Count == 1, "manual Cassandra paging exposes a protected continuation token");
                query.Cursor = firstPage.NextCursor.Substring(0, firstPage.NextCursor.Length - 5) + "aaaaa";
                Reject(() => service.QueryAsync(query).GetAwaiter().GetResult(), "tampered paging state is rejected");
                query.Cursor = firstPage.NextCursor; query.ActorId = "customer:902";
                Reject(() => service.QueryAsync(query).GetAwaiter().GetResult(), "paging token cannot be reused for another user");
                query.ActorId = "customer:901"; query.Kind = "views";
                Reject(() => service.QueryAsync(query).GetAwaiter().GetResult(), "paging token cannot change history kind");
                Reject(() => service.Normalize(new HistoryRequest { From = "bad", To = date }, "customer:901"), "invalid date rejected");
                Reject(() => service.Normalize(new HistoryRequest { From = date, To = previousMonth.AddDays(-1).ToString("yyyy-MM-dd") }, "customer:901"), "inverted dates rejected");
                Reject(() => service.Normalize(new HistoryRequest { From = date, To = previousMonth.AddDays(93).ToString("yyyy-MM-dd") }, "customer:901"), "unbounded history scan rejected");
                Reject(() => service.Normalize(new HistoryRequest { PageSize = 1000 }, "customer:901"), "page size bounded");
                Reject(() => service.Normalize(new HistoryRequest(), "customer:901 OR 1=1"), "malformed actor rejected");
                Reject(() => service.Normalize(new HistoryRequest { Kind = "searches", ActionType = "login" }, "customer:901"), "incompatible history/action filters rejected");
                var clock = DateTimeOffset.UtcNow;
                var codec = new HistoryCursorCodec(ConfigurationManager.AppSettings["Cassandra.CursorSecret"], () => clock);
                var token = codec.Encode(new HistoryCursor { Fingerprint = "query", MonthIndex = 0 }); clock = clock.AddMinutes(21);
                Reject(() => codec.Decode(token, "query", 1), "expired cursor rejected without changing system clock");
                var bad = Event("view_product", morning); bad.CustomerId = 902;
                Reject(() => repository.WriteAsync(bad).GetAwaiter().GetResult(), "actor/customer mismatch rejected before Cassandra write");
                bad = Event("view_product", morning); bad.ProductId = null;
                Reject(() => repository.WriteAsync(bad).GetAwaiter().GetResult(), "view requires SQL product ID");
                var expired = Event("login", DateTimeOffset.UtcNow.AddDays(-181)); await repository.WriteAsync(expired);
                Check(session.Execute(new SimpleStatement("SELECT TTL(action_type) AS ttl FROM " + options.Keyspace + ".user_actions_by_user_month WHERE actor_id=? AND month_bucket=? LIMIT 1", events[0].ActorId, events[0].MonthBucket)).First().GetValue<int>("ttl") > 0, "history rows have retention TTL");
                var outbox = new HistoryOutbox(temporaryRoot, repository, 2);
                var queued = Event("login", DateTimeOffset.UtcNow);
                Check(outbox.Record(queued) && outbox.Record(queued) && outbox.PendingCount == 1, "disk outbox deduplicates stable event ID");
                Check(outbox.Record(Event("logout", DateTimeOffset.UtcNow)) && !outbox.Record(Event("login", DateTimeOffset.UtcNow)), "bounded outbox retains existing records when full");
                var unavailable = new CassandraOptions { Keyspace = options.Keyspace, ConnectionString = "Contact Points=127.0.0.1;Port=39042", TimeoutMilliseconds = 200, AutoCreateSchema = false };
                using (var offline = new CassandraConnection(unavailable))
                {
                    await new HistoryOutbox(temporaryRoot, new CassandraHistoryRepository(offline)).DrainAsync(CancellationToken.None);
                    Check(outbox.PendingCount == 2, "Cassandra outage leaves durable records for retry");
                }
                await new HistoryOutbox(temporaryRoot, repository).DrainAsync(CancellationToken.None);
                Check(outbox.PendingCount == 0, "new worker recovers buffered events after connection is restored");
                File.WriteAllText(Path.Combine(temporaryRoot, "invalid.json"), "{broken");
                await outbox.DrainAsync(CancellationToken.None);
                Check(outbox.PendingCount == 0 && File.Exists(Path.Combine(temporaryRoot, "invalid", "invalid.json")), "malformed disk record is quarantined without blocking valid history");
            }
            finally
            {
                session.Execute("DROP KEYSPACE " + options.Keyspace);
                if (Directory.Exists(temporaryRoot))
                {
                    var baseDirectory = Path.GetFullPath(AppDomain.CurrentDomain.BaseDirectory);
                    if (!temporaryRoot.StartsWith(baseDirectory + "outbox_test_", StringComparison.OrdinalIgnoreCase)) throw new Exception("Unsafe cleanup directory.");
                    if (new DirectoryInfo(temporaryRoot).GetFileSystemInfos("*", SearchOption.AllDirectories).Any(file => (file.Attributes & FileAttributes.ReparsePoint) != 0)) throw new Exception("Outbox cleanup contains a reparse point.");
                    Directory.Delete(temporaryRoot, true);
                }
            }
        }
    }
}
