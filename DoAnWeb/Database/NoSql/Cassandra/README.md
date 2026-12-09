# Cassandra — lịch sử DoAnWeb

SQL Server giữ sản phẩm, tài khoản và đơn hàng; MongoDB giữ đánh giá/bình luận; Redis giữ giỏ hàng/cache/OTP. Cassandra bổ sung lịch sử xem sản phẩm, tìm kiếm và thao tác. Source vẫn là ASP.NET MVC 5 / .NET Framework 4.7.2.

## Runtime trên máy hiện tại

Cassandra 5.0.9 chính thức chạy bằng OpenJDK 17 trong distro WSL riêng **DoAnWebCassandra**. Windows truy cập CQL tại `127.0.0.1:9042`, datacenter `datacenter1`. Distro được import từ Ubuntu Base chính thức, đặt filesystem tại `.task-artifacts/cassandra/wsl` trong workspace. Cassandra binary và dữ liệu nằm tại `/opt/doanweb-cassandra` bên trong distro. Windows Java và các database hiện có được giữ nguyên.

Khởi động lại sau khi tắt máy (chạy từ workspace):

```powershell
& './DoAnWeb/DoAnWeb/Database/NoSql/Cassandra/Start-LocalCassandra.ps1'
```

Script giữ một tiến trình WSL ẩn trong lúc Cassandra chạy, dùng tài khoản Linux riêng `cassandra`, heap tối đa 768 MB, hai CPU và địa chỉ loopback. Log khởi động: `.task-artifacts/cassandra/wsl-output.log`, `wsl-errors.log`; log server: `/opt/doanweb-cassandra/logs/system.log`. Chờ thông báo CQL bắt đầu lắng nghe trước khi demo. Muốn dừng riêng runtime này, chạy `wsl --terminate DoAnWebCassandra`.

Mở CQL shell:

```powershell
wsl --distribution DoAnWebCassandra --exec /opt/doanweb-cassandra/bin/cqlsh 127.0.0.1 9042
```

Bản demo chỉ mở trên localhost, dùng `AllowAllAuthenticator`. Với máy khác đã có Docker, có thể dùng `docker-compose.yml` thay WSL; chỉ chạy một server dùng cổng 9042. Để tự chuẩn bị môi trường Linux khác, tải bản tar từ [Apache Cassandra](https://cassandra.apache.org/_/download.html), kiểm tra checksum công bố, cài Java 17 và Python, rồi chạy `init.cql` hoặc bật tự tạo schema trong cấu hình. Hướng cài đặt chính thức: [Installing Cassandra](https://cassandra.apache.org/doc/latest/cassandra/installing/installing.html).

## Keyspace và mô hình truy vấn

Keyspace mặc định: `doanweb_history`, replication `NetworkTopologyStrategy`, `datacenter1: 1` cho một node demo.

| Bảng | Partition key | Clustering key | Truy vấn |
| --- | --- | --- | --- |
| `product_views_by_user_month` | `(actor_id, month_bucket)` | `occurred_at DESC, event_id DESC` | Lịch sử xem của một người dùng theo tháng/khoảng ngày |
| `search_history_by_user_month` | `(actor_id, month_bucket)` | như trên | Lịch sử tìm kiếm theo người dùng/thời gian |
| `user_actions_by_user_month` | `(actor_id, month_bucket)` | như trên | Toàn bộ thao tác theo người dùng/thời gian |
| `user_actions_by_type_month` | `(actor_id, action_type, month_bucket)` | như trên | Người dùng + loại thao tác + thời gian |

`actor_id` là `customer:<SQL account ID>` hoặc `guest:<GUID>`. Khách có cookie HttpOnly được bảo vệ bằng MachineKey; cookie không thể tự chọn một customer ID. `customer_id` và `product_id` tham chiếu ID SQL. Mỗi sự kiện có GUID riêng nên các sự kiện cùng một mili giây vẫn tồn tại riêng biệt.

Thời điểm và `month_bucket` lưu theo UTC (`yyyyMM`). Giao diện chuyển ngày Việt Nam sang UTC và truy vấn đủ các partition liên quan, kể cả đầu tháng nằm ở tháng UTC trước. Bảng theo loại thao tác là dữ liệu lặp phục vụ truy vấn, cùng event ID và thời điểm; logged batch ghi các projection cùng nhau. Gửi lại cùng sự kiện không tạo bản ghi trùng.

TTL mặc định 180 ngày, tính từ thời điểm phát sinh. Gửi lại log cũ không kéo dài thời gian giữ dữ liệu. Dùng TimeWindowCompactionStrategy. Truy vấn luôn chọn partition cụ thể, không dùng `ALLOW FILTERING`, không quét bảng để lọc loại thao tác. Phân trang dùng paging state của driver với token HMAC gắn với người dùng/bộ lọc, có hạn 20 phút. Mỗi lần lọc tối đa 93 ngày và 100 dòng/trang.

## Điểm tích hợp

- `HistoryLoggingFilter` đăng ký toàn cục, bỏ qua child action và chỉ ghi kết quả thành công.
- Tự ghi khi xem chi tiết sản phẩm, kể cả cache hit Redis; tìm kiếm ở `Search/Index`, `Search/QuickSearch` và `SanPham/Index?search=...`.
- Ghi các route AJAX thêm/sửa/xóa giỏ, mã giảm giá, đặt hàng thành công, đăng nhập/đăng xuất và CRUD đánh giá/bình luận thành công. Autocomplete và request bị từ chối không tạo lịch sử tìm kiếm/thao tác thành công.
- Chỉ lấy các trường được cho phép: actor/SQL IDs, thời gian, loại thao tác, sản phẩm, từ khóa, số kết quả/số lượng, route không có query và mã tham chiếu. Không ghi request body, mật khẩu, OTP, email hay cookie.
- File queue nằm dưới `App_Data/CassandraOutbox`, không được IIS phục vụ công khai. Ghi file nguyên tử trước khi đẩy Cassandra; worker chạy nền và gửi lại khi kết nối trở lại. Cassandra lỗi không chặn SQL/MongoDB/Redis. Queue giới hạn mặc định 10.000 file; đầy/đĩa lỗi ghi Trace, request nghiệp vụ vẫn tiếp tục. File hỏng được chuyển vào thư mục `invalid` để không chặn các bản ghi khác.

## Giao diện và phân quyền

Đăng nhập rồi mở **Lịch sử hoạt động** trong menu tài khoản, hoặc truy cập `/History`. Có ba nhóm lịch sử, chọn ngày/khoảng ngày/chọn nhanh theo tháng và lọc loại thao tác. Người dùng thường chỉ đọc lịch sử của chính mình. Admin có thể chọn `customer:<ID>` hay `guest:<GUID>` để tra cứu; quyền admin lấy lại từ tài khoản SQL đang hoạt động, không dựa vào ID/quyền gửi từ trình duyệt.

API `/History/Events` dùng cùng phân quyền và bộ lọc `Kind`, `ActorId`, `From`, `To`, `ActionType`, `PageSize`, `Cursor`. Các loại `Kind`: `actions`, `views`, `searches`. `Cursor` là token do server trả về, không truyền paging state thô. Việc đọc lịch sử không tự sinh thêm log. Log mới được gửi nền nên có thể cần tải lại sau vài giây, nhất là lần đầu tạo schema.

## Cấu hình và package

- Connection string `Cassandra`: `Contact Points=127.0.0.1;Port=9042`. Có thể thêm `Username`, `Password`, `SSL=true` khi server được cấu hình tương ứng. Không có connection string trong controller.
- `Cassandra.Keyspace`, `LocalDatacenter`, `RetentionDays`, `ReplicationFactor`, `TimeoutMilliseconds`, `AutoCreateSchema`, `Enabled`: quản lý môi trường/schema. Đổi retention trên cấu hình chỉ ảnh hưởng TTL của các lần ghi tiếp theo; thay default TTL bảng đang có bằng CQL nếu cần.
- `Cassandra.TimeZone`: `SE Asia Standard Time`; `CursorSecret`: khóa ngẫu nhiên Base64 tối thiểu 32 byte; các instance phải dùng cùng khóa để tiếp tục phân trang.
- `Cassandra.OutboxDirectory`: đường dẫn con của ứng dụng; `OutboxMaxFiles`: giới hạn queue.
- Driver trực tiếp: [CassandraCSharpDriver 3.23.0](https://www.nuget.org/packages/CassandraCSharpDriver/3.23.0), dùng DLL `net452` trên .NET Framework 4.7.2.
- Phụ thuộc: `K4os.Compression.LZ4 1.3.8`, `System.Threading.Tasks.Dataflow 4.11.1`, `System.Management 4.7.0` (assembly có sẵn trong Framework), `Microsoft.Extensions.Logging 6.0.0`, `Microsoft.Extensions.DependencyInjection 6.0.0`, `Microsoft.Extensions.DependencyInjection.Abstractions 6.0.0`, `Microsoft.Extensions.Options 6.0.0`, `Microsoft.Extensions.Primitives 6.0.0`. Dùng lại Newtonsoft.Json, Logging.Abstractions, Memory, AsyncInterfaces và Unsafe hiện có. Đã bổ sung binding redirects tương ứng.

`init.cql` tạo keyspace/bảng; `queries.cql` có các truy vấn mẫu. Thay ID/ngày tháng mẫu bằng dữ liệu của tài khoản vừa thao tác trên website. Khi sửa Razor, giữ UTF-8 BOM; layout admin cũ được giữ nguyên mã hóa và menu mới dùng HTML entities.

## Kết quả kiểm thử

Đã build solution và biên dịch Razor thành công bằng Visual Studio 2022 / .NET Framework 4.7.2. Đã chạy **304 kiểm tra**, đều đạt:

| Phần | Số kiểm tra | Phạm vi |
| --- | ---: | --- |
| Cassandra service | 33 | Server Cassandra 5.0.9 thật, schema/khóa, TTL, múi giờ qua tháng UTC, phân trang, bộ lọc, chữ tiếng Việt, outbox |
| Cassandra HTTP | 46 | Ghi log tự động, SQL IDs, cache hit, giỏ hàng, phân quyền tài khoản/admin, token phân trang, giao diện và escape HTML |
| Cassandra mất kết nối | 11 | SQL/Redis tiếp tục hoạt động, lịch sử trả lỗi tạm thời, file queue tồn tại qua app restart, tự gửi lại không trùng |
| MongoDB hồi quy | 102 | 67 service + 35 HTTP: CRUD đánh giá/bình luận, quyền sở hữu, thống kê và giao diện tiếng Việt |
| Redis hồi quy | 112 | 60 service + 48 HTTP + 4 mất kết nối: giỏ hàng, checkout SQL, cache và OTP |

Kiểm tra HTTP dùng website IIS riêng, keyspace/database/prefix riêng và SMTP pickup trên đĩa. Tài khoản/sản phẩm/đơn hàng thử được dọn sau khi chạy. Cấu hình kết nối SQL, MongoDB, Redis và SMTP chính được đối chiếu với bản trước tích hợp Cassandra và giữ nguyên.

Mã kiểm thử ở `DoAnWeb/Cassandra.Tests`; log và bản sao trước chỉnh sửa ở `.task-artifacts/cassandra`. Chạy lại 33 kiểm tra service từ workspace khi Cassandra đang chạy:

```powershell
& 'C:/Program Files/Microsoft Visual Studio/2022/Community/MSBuild/Current/Bin/MSBuild.exe' './DoAnWeb/Cassandra.Tests/Cassandra.Tests.csproj' /t:Build /p:Configuration=Debug /verbosity:minimal
& './DoAnWeb/Cassandra.Tests/bin/Debug/Cassandra.Tests.exe'
```

Test chỉ chấp nhận keyspace có tiền tố riêng `dw_hist_test_` và tự dọn keyspace đó. Bộ HTTP cần chuẩn bị lại website cô lập; không chạy chế độ mất kết nối trên cấu hình website chính.
