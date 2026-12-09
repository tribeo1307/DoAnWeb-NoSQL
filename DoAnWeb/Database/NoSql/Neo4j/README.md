# Neo4j — gợi ý sản phẩm

SQL Server tiếp tục giữ tài khoản, sản phẩm, danh mục và đơn hàng. MongoDB giữ nội dung đánh giá/bình luận; Redis giữ giỏ hàng/cache/OTP; Cassandra giữ lịch sử. Neo4j lưu bản chiếu quan hệ để xếp hạng sản phẩm gợi ý.

## Mô hình

- Node `Customer`, `Product`, `Category` dùng `sqlId` từ SQL và `dataset=doanweb`. Unique constraint trên cặp `(dataset,sqlId)` cho từng label.
- `Product -[:BELONGS_TO]-> Category`: danh mục SQL hiện tại.
- `Customer -[:VIEWED]-> Product`: lần xem mới nhất của tài khoản đăng nhập; giữ tối đa 90 ngày. Gửi lại sự kiện cũ không làm lùi thời gian, không tăng số lượt giả.
- `Customer -[:PURCHASED]-> Product`: tổng số lượng/số đơn xác nhận từ SQL, trạng thái 2 đến 5. Đơn hủy (-1), yêu cầu trả (6), đã trả (7) không tạo quan hệ mua.
- `Customer -[:REVIEWED {reviewId,rating}]-> Product`: đánh giá MongoDB đang hiển thị, chưa xóa và có customer ID SQL; giữ mã đánh giá/số sao. Nội dung, email, mật khẩu và OTP không được chép vào graph. Đánh giá 4–5 sao dùng làm tín hiệu tích cực.

Worker nền đồng bộ SQL/MongoDB sau khi ứng dụng khởi động, mặc định mỗi 60 giây và trước mỗi lô lượt xem đang chờ. Các projection được thay trong một transaction; quan hệ bị xóa/ẩn, đơn bị hủy, danh mục thay đổi được cập nhật ở lần đồng bộ kế tiếp. Nếu MongoDB tạm ngắt, giữ bản chiếu REVIEWED cuối cùng và thử lại; các quan hệ SQL vẫn cập nhật.

Lượt xem được ghi nguyên tử vào `App_Data/Neo4jOutbox` rồi xử lý theo lô bằng timer 10 giây. Queue tồn tại qua app restart, tối đa 10.000 file; file hỏng đưa vào `invalid`. Nếu Neo4j ngắt, queue được giữ để gửi lại; request nghiệp vụ vẫn tiếp tục. Khách chưa đăng nhập nhận gợi ý theo sản phẩm đang xem và quan hệ của cộng đồng, không được gán thành một tài khoản Customer.

## Giao diện và thuật toán

Trang chi tiết có thêm **Sản phẩm gợi ý cho bạn**, giữ mục sản phẩm liên quan hiện có. Nội dung tải qua `/Recommendations/ForProduct?productId=31&count=4`, tối đa 8 sản phẩm. Tài khoản lấy từ Session; endpoint không nhận customer ID để đổi người dùng. Response `no-store` để không dùng chung kết quả cá nhân.

Cypher kết hợp sản phẩm cùng danh mục (5 điểm), danh mục từng quan tâm của tài khoản (3 điểm) và sản phẩm những người cùng xem/mua/đánh giá tích cực đã quan tâm (VIEWED 2, REVIEWED 4, PURCHASED 6 điểm). Loại sản phẩm hiện tại, sản phẩm đã mua và node không khả dụng; sắp theo tổng điểm rồi SQL ID. Lượt xem quá 90 ngày và đánh giá dưới 4 sao không tăng điểm.

Neo4j chỉ trả SQL product IDs. Service đọc lại SQL để lấy tên/giá/tồn kho/hiển thị và loại sản phẩm đã mua theo đơn hiện tại. Khi graph chưa sẵn sàng hoặc thiếu kết quả, bổ sung từ SQL, ưu tiên cùng danh mục rồi lượt xem. Neo4j lỗi không chặn tải trang sản phẩm, giỏ hàng hay thanh toán.

## Runtime và cấu hình

Máy hiện tại dùng **Neo4j Community 5.26.32**, Java 17 sẵn có, runtime trong `.task-artifacts/neo4j/runtime/neo4j-community-5.26.32`. Bản ZIP chính thức được kiểm tra SHA-256. Server chỉ lắng nghe loopback, Bolt `127.0.0.1:7687`, Browser `http://localhost:7474`. Tài khoản local `neo4j`; mật khẩu ngẫu nhiên nằm trong connection string `Neo4j` ở `Web.config`, không đặt trong controller.

Khởi động sau khi tắt máy, từ workspace:

```powershell
& './DoAnWeb/DoAnWeb/Database/NoSql/Neo4j/Start-LocalNeo4j.ps1'
```

Script chạy cửa sổ ẩn; xem `.task-artifacts/neo4j/server-output.log`, `server-errors.log` và thư mục `logs` trong runtime. Không di chuyển/xóa `data` nếu cần giữ quan hệ đã ghi. Có thể cài server riêng từ [Neo4j Deployment Center](https://neo4j.com/deployment-center/) và trỏ cấu hình vào server đó.

- Connection string `Neo4j`: `Uri=bolt://127.0.0.1:7687;Username=neo4j;Password=...;Database=neo4j`.
- `Neo4j.Enabled`, `Dataset`, `TimeoutMilliseconds`, `SyncIntervalSeconds`, `OutboxDirectory`: bật/tắt, phạm vi dữ liệu, timeout, chu kỳ đồng bộ và queue.
- Package [Neo4j.Driver 5.28.4](https://www.nuget.org/packages/Neo4j.Driver/5.28.4), assembly `netstandard2.0`, tương thích .NET Framework 4.7.2. Nâng `System.IO.Pipelines` từ 5.0.1 lên 8.0.0 (`net462`), cập nhật binding redirect; dùng lại `Microsoft.Bcl.AsyncInterfaces 8.0.0` đã có.
- `RuntimeInformation` dùng assembly có sẵn trong .NET Framework 4.7.2. Đã bỏ reference package trỏ tới file không tồn tại và redirect cũ buộc nạp version 4.0.2.0; kiểm tra cả driver Neo4j và các driver hiện có sau thay đổi này.

Mở `queries.cypher` để xem graph, thay product/customer IDs bằng dữ liệu đang dùng. Giao diện Razor mới dùng UTF-8 BOM để giữ đúng tiếng Việt.

## Kiểm thử và demo

Solution và Razor đã build thành công. **350 kiểm tra đều đạt**, dùng các server thật trên máy:

| Nhóm | Số kiểm tra |
| --- | ---: |
| Neo4j service/schema/thuật toán/queue | 26 |
| Neo4j HTTP, SQL orders, Mongo review/moderation, giao diện | 23 |
| Neo4j mất kết nối và phục hồi | 8 |
| MongoDB hồi quy service + HTTP | 67 + 35 |
| Redis hồi quy service + HTTP + mất kết nối | 60 + 48 + 4 |
| Cassandra hồi quy service + HTTP | 33 + 46 |

Kiểm thử dùng `dataset=dw_graph_test_<GUID>` riêng, MongoDB database/Redis prefix/Cassandra keyspace riêng và SMTP pickup tại máy. Tài khoản, danh mục, sản phẩm, đơn hàng thử được dọn; cấu hình SQL/MongoDB/Redis/Cassandra/SMTP chính giữ nguyên. Không xóa database Neo4j; cleanup chỉ xóa node trong dataset thử được kiểm tra trước. Log ở `.task-artifacts/neo4j`; mã kiểm thử ở `DoAnWeb/Neo4j.Tests`.

Demo: mở website, đăng nhập rồi xem vài sản phẩm hoặc gửi đánh giá. Tải lại trang chi tiết để xem **Sản phẩm gợi ý cho bạn**. Lượt xem đẩy nền theo lô 10 giây; thay đổi đơn hàng/đánh giá đồng bộ trong khoảng 60 giây khi các server hoạt động. Giá/tồn kho/hiển thị được đọc lại SQL ngay mỗi lần tải gợi ý. Trong Neo4j Browser chạy các truy vấn mẫu để xem quan hệ với ID SQL của tài khoản/sản phẩm đó.

Chạy lại kiểm tra service từ workspace, sau khi Neo4j khởi động:

```powershell
& 'C:/Program Files/Microsoft Visual Studio/2022/Community/MSBuild/Current/Bin/MSBuild.exe' './DoAnWeb/Neo4j.Tests/Neo4j.Tests.csproj' /t:Build /p:Configuration=Debug /verbosity:minimal
& './DoAnWeb/Neo4j.Tests/bin/Debug/Neo4j.Tests.exe'
```

Test chỉ nhận dataset có tiền tố riêng `dw_graph_test_` và tự dọn dataset đó. Bộ HTTP/mất kết nối cần website cô lập; không đổi connection string website chính để thử ngắt kết nối.
