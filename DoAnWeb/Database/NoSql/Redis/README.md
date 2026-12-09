# Redis trong DoAnWeb (ASP.NET MVC 5 / .NET Framework 4.7.2)

SQL Server tiếp tục quản lý sản phẩm, tồn kho, tài khoản và đơn hàng. MongoDB tiếp tục quản lý đánh giá/bình luận. Redis quản lý ba nhóm dữ liệu sau:

| Nhóm key | Dữ liệu | TTL mặc định |
| --- | --- | --- |
| `DoAnWeb:cart:customer:<SQL customer ID>` | JSON giỏ hàng, giữ nguyên sản phẩm, màu, số lượng và giá | 7 ngày, gia hạn khi đọc/ghi |
| `DoAnWeb:cart:session:<SHA256 session ID>` | Giỏ của khách từ route thêm giỏ cũ | 7 ngày |
| `DoAnWeb:product:<generation>:<SQL product ID>` | Snapshot sản phẩm, danh mục, thương hiệu, thông số, ảnh và sản phẩm cùng danh mục | 300 giây |
| `DoAnWeb:otp:reset:<SHA256 email>` | Hash chứa chữ ký HMAC của OTP, SQL customer ID, số lần nhập sai | 300 giây |

Key `products:generation` dùng để vô hiệu hóa cache sau khi cập nhật sản phẩm, ảnh, thông số, danh mục hoặc thương hiệu qua EF `SaveChanges`. Các cache thuộc generation cũ tự hết hạn; không cần quét/xóa toàn Redis. Checkout đổi tồn kho bằng SQL trực tiếp nên cũng đổi generation sau khi transaction hoàn tất. Lượt xem được tăng nguyên tử trong SQL trên cả cache hit và miss, đồng thời kiểm tra sản phẩm còn hiển thị. Thêm giỏ và kiểm tra tồn kho khi checkout vẫn truy vấn SQL trực tiếp. Cache có thể cũ tối đa TTL nếu có thay đổi ngoài website.

## Khởi động Redis

Máy demo Windows hiện dùng bản portable cộng đồng [redis-windows 8.10.2](https://github.com/redis-windows/redis-windows/releases/tag/8.10.2), giải nén trong `.task-artifacts/redis/runtime` ở workspace. Script tải bản MSYS2 từ release và kiểm tra SHA-256 công bố; chỉ mở cổng trên `127.0.0.1`, không cài Windows service, bật AOF `everysec` và `noeviction`. Đây là bản phục vụ phát triển/demo; hướng triển khai Redis chính thức có trong [tài liệu Redis](https://redis.io/docs/latest/operate/oss_and_stack/install/archive/install-redis/install-redis-on-windows/).

Từ thư mục workspace, chạy PowerShell:

```powershell
& './DoAnWeb/DoAnWeb/Database/NoSql/Redis/Start-LocalRedis.ps1'
$cli = Get-ChildItem './.task-artifacts/redis/runtime' -Filter redis-cli.exe -Recurse | Select-Object -First 1 -ExpandProperty FullName
& $cli -h 127.0.0.1 -p 6379
```

Hoặc, trên máy đã cài Docker, chạy `docker compose up -d` tại thư mục chứa `docker-compose.yml`. Hai cách này cùng dùng cổng 6379, chỉ chạy một server. Với môi trường khác, thay connection string `Redis` trong `Web.config`.

## Cấu hình và package

- Connection string: `connectionStrings/Redis`. Không có connection string trong controller.
- `Redis.KeyPrefix`: namespace ứng dụng, mặc định `DoAnWeb:`. Dùng prefix riêng khi kiểm thử.
- `Redis.CartTtlDays`: 7; `Redis.ProductCacheTtlSeconds`: 300; `Redis.OtpTtlSeconds`: 300.
- `Redis.OtpSecret`: khóa ngẫu nhiên tối thiểu 32 byte, Base64. Đã tạo riêng trong cấu hình. Giữ kín; khi chạy nhiều instance phải dùng cùng khóa. Đổi khóa sẽ vô hiệu hóa OTP đang tồn tại.
- Email OTP dùng cấu hình SMTP hiện có trong `system.net/mailSettings/smtp`. Không trả OTP trong HTML/JSON/log.
- Package trực tiếp: [StackExchange.Redis 2.8.31](https://www.nuget.org/packages/StackExchange.Redis/2.8.31), dùng DLL `net472`.
- Phụ thuộc thêm: `Pipelines.Sockets.Unofficial 2.2.8`, `System.IO.Pipelines 5.0.1`, `System.Threading.Channels 5.0.0`, `System.IO.Compression 4.3.0`.
- Nâng `Microsoft.Extensions.Logging.Abstractions` từ 2.0.0 lên 6.0.0, dùng DLL `net461`, đồng thời cập nhật binding redirect. Các phụ thuộc Memory/Buffers/AsyncInterfaces dùng lại phiên bản đã cài cho MongoDB.

## Giỏ hàng và chuyển dữ liệu Session cũ

`GioHangController`, `SanPhamController` và `ThanhToanController` dùng chung `RedisCartService`/`RedisCartRepository`, bao gồm route AJAX, route form cũ, header count, áp mã giảm giá và checkout. Giỏ không còn được ghi trở lại `Session["Cart"]`.

Giỏ Session cũ được hợp nhất sang Redis khi đọc lần đầu. Redis xác nhận transaction trước khi xóa Session cũ; marker migration ngăn cộng hai lần khi request thử lại. Giỏ khách được chuyển sang giỏ tài khoản sau đăng nhập. Khóa chủ sở hữu lấy từ Session đăng nhập phía server, không nhận customer ID từ trình duyệt. Transaction kiểm tra giá trị cũ để tránh ghi đè thay đổi từ cửa sổ khác; khi xung đột, người dùng được yêu cầu tải lại.

Session vẫn phục vụ đăng nhập và mã giảm giá như trước. Cache sản phẩm có thể truy vấn SQL khi Redis lỗi. Giỏ và OTP báo lỗi có thể thử lại khi Redis không sẵn sàng, không tạo giỏ trống thay thế dữ liệu cũ. AOF giúp khôi phục giỏ sau khi Redis khởi động lại; `noeviction` tránh tự loại bỏ giỏ vì thiếu RAM. Giỏ hết TTL được xem là hết hạn.

Sau khi SQL ghi đơn thành công, service chỉ trừ các số lượng vừa đặt khỏi giỏ Redis hiện tại. Sản phẩm/số lượng thêm ở phiên khác được giữ lại. Marker theo SQL order ID giúp việc dọn giỏ có thể thử lại mà không trừ hai lần.

## OTP quên mật khẩu

1. Nhập email tại `/Account/ForgotPassword` để yêu cầu OTP 6 chữ số.
2. OTP được tạo bằng CSPRNG, chỉ chữ ký HMAC được lưu vào Redis, có TTL. Mật khẩu trong SQL chưa thay đổi.
3. Nhập email, OTP và mật khẩu mới tại `/Account/ResetPassword`. Có anti-forgery token ở cả hai POST.
4. Mỗi OTP chỉ được dùng một lần, tối đa 5 lần nhập sai. Yêu cầu gửi lại cách nhau ít nhất 60 giây, tối đa 5 lần/email/giờ và 20 lần/IP/giờ.
5. Chỉ sau khi OTP hợp lệ mới cập nhật tài khoản đang hoạt động trong SQL. Giữ định dạng mật khẩu tương thích luồng đăng nhập hiện tại. Nếu lưu SQL thất bại sau khi tiêu thụ OTP, cần yêu cầu OTP mới.
6. Nếu SMTP lỗi, OTP vừa tạo được hủy và mật khẩu cũ vẫn giữ nguyên. Email không tồn tại/giới hạn gửi có cùng thông báo chung.

Xem `commands.txt` để kiểm tra ba nhóm key và TTL bằng `redis-cli`. Khi chỉnh Razor, giữ UTF-8 BOM để tránh lỗi tiếng Việt của cấu hình file encoding hiện tại.

## Kết quả kiểm thử

- Build solution và biên dịch Razor: thành công trên .NET Framework 4.7.2.
- `Redis.Tests`: 60 kiểm tra service với Redis thật, 48 kiểm tra HTTP và 4 kiểm tra HTTP khi Redis mất kết nối.
- Đã đặt đơn COD bằng tài khoản/SKU thử: kiểm tra đơn và tổng tiền trong SQL, trừ đúng tồn kho, dọn giỏ Redis và tải trang thành công. Tài khoản, SKU, đơn, chi tiết đơn và mã giảm giá thử đã được xóa; kiểm tra SQL không còn bản ghi thử.
- Đã kiểm tra OTP sai, hết hạn, dùng lại, giới hạn lần thử, giới hạn gửi và lỗi SMTP. Luồng HTTP xác nhận mật khẩu SQL chỉ đổi sau khi OTP đúng, đăng nhập được bằng mật khẩu mới.
- Email trong kiểm thử được ghi vào `SpecifiedPickupDirectory`, không gửi bên ngoài. SMTP thực của ứng dụng được giữ nguyên; cần thử bằng email của bạn khi demo gửi thư thực tế.
- Kiểm tra hồi quy MongoDB: 67 kiểm tra service và 35 kiểm tra HTTP đều đạt, bao gồm chữ tiếng Việt trên Razor.
- Dữ liệu Redis/MongoDB kiểm thử dùng namespace/database riêng; đã dọn sau khi chạy. Redis phục vụ website vẫn chạy ở `127.0.0.1:6379`.

Mã kiểm thử nằm tại `DoAnWeb/Redis.Tests` (tính từ workspace). Build `Redis.Tests.csproj` bằng MSBuild của Visual Studio rồi chạy `bin/Debug/Redis.Tests.exe` để kiểm thử service. `App.config` của test phải dùng connection SQL đúng và prefix riêng bắt đầu bằng `DoAnWeb:redis_tests:`; chương trình chỉ dọn các key của prefix đó. Kiểm thử HTTP cần preview dùng cùng prefix và SMTP pickup, chạy `Redis.Tests.exe --http http://localhost:52739 <thư-mục-email-pickup>`. Các script chuẩn bị/dọn preview và log của lần chạy này nằm tại `.task-artifacts/redis`.
