# Tích hợp MongoDB cho đánh giá và bình luận

Phần này chỉ triển khai MongoDB. SQL Server tiếp tục quản lý sản phẩm, tài khoản, đơn hàng và các nghiệp vụ hiện có. Giỏ hàng vẫn dùng Session; Redis, Cassandra và Neo4j chưa được triển khai.

## Cấu hình

Trong `Web.config` của project website:

```xml
<appSettings>
  <add key="MongoDB.DatabaseName" value="DoAnWebFeedback" />
</appSettings>
<connectionStrings>
  <add name="MongoDB" connectionString="mongodb://127.0.0.1:27017" />
</connectionStrings>
```

Hai mục trên được bổ sung vào các section đã có, không tạo section trùng. Khi dùng MongoDB có xác thực, thay URI bằng kết nối môi trường tương ứng qua cấu hình triển khai; không đưa tài khoản/mật khẩu vào controller. Kết nối SQL hiện có được giữ nguyên.

Client MongoDB được tái sử dụng trong ứng dụng, không kết nối mạng tại `Application_Start`. Timeout chọn server là 3 giây. Khi MongoDB không truy cập được, trang sản phẩm vẫn có thể hiển thị thông tin SQL và báo phần phản hồi chưa tải được; thao tác ghi không báo thành công giả và không chuyển sang ghi SQL.

## Dữ liệu

Hai collection nghiệp vụ:

- `product_reviews`: `_id` (ObjectId), `productId` (int SQL), `customerId` (int SQL hoặc null), `authorName`, `email`, `content`, `rating` (1–5; dữ liệu cũ có thể null), `createdAt`, `updatedAt`, `isVisible`, `isDeleted`, `legacySqlReviewId` (nếu chuyển từ SQL).
- `product_comments`: các trường chung tương tự, không có `rating` và `legacySqlReviewId`.

Collection kỹ thuật `feedback_migrations` đánh dấu hoàn tất chuyển đánh giá theo sản phẩm. Các collection và index được tạo khi sử dụng lần đầu. `init.js` cung cấp các lệnh tương đương để kiểm tra/demo.

Thời gian lưu dưới dạng BSON Date UTC, hiển thị theo giờ Việt Nam. Các ID SQL được service kiểm tra trước thao tác. Khách đăng nhập lấy ID, họ tên, email và quyền từ tài khoản SQL đang hoạt động. ID khách hàng hoặc quyền quản trị không được nhận từ form.

Khách vãng lai tiếp tục gửi đánh giá/bình luận được. Cookie HttpOnly `DoAnWeb.FeedbackOwner` chứa mã ngẫu nhiên; MongoDB chỉ lưu SHA-256 của mã đó để kiểm tra quyền sửa/xóa trên cùng trình duyệt. Mất cookie sẽ mất quyền tự sửa phản hồi khách vãng lai; quản trị viên vẫn có thể xử lý. Không nhận quyền sở hữu thông qua email. Email và mã sở hữu không có trong JSON trả về công khai.

Xóa được thực hiện bằng `isDeleted=true`; dữ liệu bị xóa không xuất hiện trong truy vấn hoặc thống kê. Giữ bản ghi đánh dấu xóa giúp quá trình nhập dữ liệu SQL lặp lại không làm phục hồi phản hồi đã xóa.

## Chuyển đánh giá SQL hiện có

Khi lần đầu đọc đánh giá của một sản phẩm, hệ thống:

1. Đọc các dòng `tb_DanhGia` của sản phẩm từ SQL, bao gồm dòng đang ẩn.
2. Upsert vào MongoDB theo `legacySqlReviewId` với `$setOnInsert` và unique partial index.
3. Đối chiếu số dòng đã chuyển trước khi ghi dấu hoàn tất.

Không xóa hoặc cập nhật `tb_DanhGia`. Không tự gán tài khoản SQL theo email của đánh giá cũ. Lần đọc sau sử dụng dấu hoàn tất, không đọc lại nội dung đánh giá SQL. Nếu chuyển bị gián đoạn, lần sau có thể thực hiện tiếp mà không tạo bản sao trùng.

Quản trị viên cấp 1 có thể vào `/ProductFeedback/Manage`, chọn **Chuyển đánh giá cũ từ SQL** để nhập toàn bộ. Chạy lại không ghi đè nội dung đã sửa trong MongoDB và không phục hồi dữ liệu đã xóa. Sau chuyển đổi, MongoDB là nơi ghi đánh giá mới; không triển khai ghi song song vào SQL.

## Giao diện và API

Trang chi tiết giữ form đánh giá hiện có, bổ sung tìm kiếm, lọc số sao, sắp xếp, phân trang, sửa/xóa phản hồi thuộc quyền sở hữu và mục bình luận. Quản trị viên dùng `/ProductFeedback/Manage` để tìm theo mã sản phẩm, xem phản hồi ẩn, sửa, ẩn/hiện hoặc xóa.

Các route cũ được giữ:

- POST `/SanPham/ThemDanhGia`: giữ tham số cũ; đánh giá được lưu vào MongoDB. `review.id` là chuỗi ObjectId.
- GET `/SanPham/LayDanhGia`: giữ dữ liệu phản hồi cũ, bổ sung tham số `sao`, `search`, `sort`.

Các route mới:

| Method | Route | Nội dung |
| --- | --- | --- |
| GET | `/ProductFeedback/Reviews` | Danh sách đánh giá và thống kê |
| GET | `/ProductFeedback/Comments` | Danh sách bình luận và thống kê |
| GET | `/ProductFeedback/Statistics` | Thống kê theo `productId`; thống kê toàn bộ chỉ dành cho quản trị viên |
| POST | `/ProductFeedback/CreateReview` | `productId`, `rating`, `content`, `authorName`, `email` |
| POST | `/ProductFeedback/CreateComment` | `productId`, `content`, `authorName`, `email` |
| POST | `/ProductFeedback/UpdateReview` | `id`, `content`, `rating`, `isVisible` (chỉ quản trị có quyền đổi trạng thái) |
| POST | `/ProductFeedback/UpdateComment` | `id`, `content`, `isVisible` |
| POST | `/ProductFeedback/DeleteReview` | `id` |
| POST | `/ProductFeedback/DeleteComment` | `id` |
| POST | `/ProductFeedback/ImportLegacyReviews` | Chỉ quản trị cấp 1 |

Tất cả POST yêu cầu anti-forgery token của MVC cùng cookie tương ứng. Truy vấn có `ProductId`, `Search` (tối đa 200 ký tự), `Rating`, `Sort`, `Page`, `PageSize` (1–50). `Sort` của đánh giá gồm `newest`, `oldest`, `rating_asc`, `rating_desc`; bình luận dùng thời gian. Không truyền sản phẩm chỉ được phép đối với quản trị. `IncludeHidden` không có tác dụng với khách hàng thường. Thống kê phản ánh các phản hồi đang hiển thị của sản phẩm, không bị thay đổi bởi bộ lọc tìm kiếm của danh sách.

## Package

Package trực tiếp: `MongoDB.Driver 3.12.0` (asset `net472`) và `MongoDB.Bson 3.12.0`. Không dùng Entity Framework Core. `SharpCompress` sử dụng asset .NET Standard 2.0; các thư viện khác dùng asset phù hợp .NET Framework 4.7.2. Phiên bản đầy đủ được cố định trong `packages.config`.

Các dependency mới đi kèm:

```text
DnsClient 1.6.1
Microsoft.Bcl.AsyncInterfaces 8.0.0
Microsoft.Extensions.Logging.Abstractions 2.0.0
Microsoft.Win32.Registry 5.0.0
SharpCompress 0.48.1
Snappier 1.3.1
System.Buffers 4.6.1
System.Diagnostics.DiagnosticSource 6.0.1
System.IO 4.3.0
System.Memory 4.6.3
System.Net.Http 4.3.4
System.Numerics.Vectors 4.6.1
System.Runtime 4.3.0
System.Runtime.CompilerServices.Unsafe 6.1.2
System.Runtime.InteropServices.RuntimeInformation 4.3.0
System.Security.AccessControl 5.0.0
System.Security.Cryptography.Algorithms 4.3.0
System.Security.Cryptography.Encoding 4.3.0
System.Security.Cryptography.Primitives 4.3.0
System.Security.Cryptography.X509Certificates 4.3.0
System.Security.Principal.Windows 5.0.0
System.Text.Encoding.CodePages 8.0.0
System.Threading.Tasks.Extensions 4.5.4
ZstdSharp.Port 0.7.3
```

Không thay reference các facade framework cũ bằng DLL thấp hơn của package. Binding redirect cho các assembly mới được thêm vào `Web.config`. Đăng ký ASP.NET build provider `.edmx` cũ được bỏ tại phạm vi ứng dụng vì EDMX đã được EF6/MSBuild nhúng vào assembly; điều này cho phép kiểm tra Razor trên máy không có EF designer cũ.

## Kiểm thử

Từ thư mục solution, build riêng `MongoDb.Tests/MongoDb.Tests.csproj` bằng MSBuild của Visual Studio, sau đó chạy `MongoDb.Tests/bin/Debug/MongoDb.Tests.exe`. Có thể truyền URI MongoDB làm đối số đầu tiên. Bộ kiểm thử tạo database `doanweb_feedback_test_<guid>` riêng, thực hiện thao tác thật rồi xóa chính database đó; không ghi vào database website.

SQL lookup trong bộ kiểm thử được thay bằng dữ liệu cô lập để kiểm tra khóa tham chiếu, quyền và chuyển đổi mà không tác động dữ liệu SQL thật. Điều này không thay thế kiểm thử trình duyệt với SQL Server đang chạy. Kiểm tra SQL hiện tại ở chế độ chỉ đọc bằng:

```powershell
.\MongoDb.Tests\bin\Debug\MongoDb.Tests.exe --probe-sql .\DoAnWeb\Web.config
```

Kịch bản chạy website: mở sản phẩm đã có đánh giá SQL → đối chiếu MongoDB → tạo/sửa/xóa đánh giá và bình luận bằng tài khoản hoặc trình duyệt khách → kiểm tra tài khoản/trình duyệt khác bị từ chối → lọc, sắp xếp, phân trang → kiểm tra số sao và trung bình → nhập lại dữ liệu → thử dừng MongoDB để kiểm tra lỗi hiển thị. Giỏ hàng, mã giảm giá và thanh toán cần được kiểm tra hồi quy khi SQL Server khả dụng.

`MongoDb.Tests/HttpSmokeTests.ps1` kiểm tra các route HTTP, dùng hai cookie jar để kiểm tra quyền sở hữu, kiểm tra CSRF và các trang bán hàng. Chỉ chạy script trên một bản sao website được IIS Express phục vụ tại localhost, có cấu hình database tên `doanweb_feedback_http_test_<32 ký tự hex>` riêng. Truyền `BaseUrl` và `PreviewConfigPath` tương ứng; script kiểm tra tên database trước khi ghi dữ liệu thử. Các lần mở chi tiết sản phẩm vẫn tăng lượt xem SQL theo hành vi hiện có. Không thực hiện đặt hàng hoặc gửi email trong bài kiểm thử này.

Kết quả triển khai: build solution và kiểm tra biên dịch Razor thành công; 67 kiểm tra service/repository trên MongoDB thật và 30 kiểm tra HTTP trên website sử dụng SQL thật đã đạt. Chưa thực hiện thao tác trực quan bằng trình duyệt hoặc đặt hàng có đăng nhập.
