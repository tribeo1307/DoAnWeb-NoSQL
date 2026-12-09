# Script CSDL NoSQL – thứ tự chạy và danh mục truy vấn

Thư mục này chứa script cho 4 hệ NoSQL của đồ án. Các file cũ (`init.js`, `queries.js`, `commands.txt`, `init.cql`, `queries.cql`, `queries.cypher`, README từng hệ) **được giữ nguyên**. Các file mới đánh số `01_`–`05_` bổ sung phần còn thiếu theo template báo cáo (mục 5.2–5.6):

| Mục template | Nội dung | MongoDB | Redis | Cassandra | Neo4j |
|---|---|---|---|---|---|
| 5.2 Tạo database | collection + `$jsonSchema` + index / keyspace + bảng / constraint + index | `01_create_schema.js` | (key tạo khi ghi, TTL trong `02`) | `init.cql` (có sẵn) | `01_constraints.cypher` |
| 5.3 Insert dữ liệu | dữ liệu mẫu khớp ID thật trong database của nhóm | `02_seed_data.js` | `02_seed_and_basic.redis` | `02_seed_data.cql` | `02_seed_data.cypher` |
| 5.4 Truy vấn cơ bản | thêm, sửa, xóa, lọc, sắp xếp, phân trang | `03_basic_queries.js` | `02_seed_and_basic.redis` | `03_basic_queries.cql` | `03_basic_queries.cypher` |
| 5.5 Truy vấn nâng cao | aggregation, Lua, LWT, đồ thị nhiều bước… | `04_advanced_queries.js` | `03_advanced.redis` | `04_advanced_queries.cql` | `04_advanced_queries.cypher` |
| 5.6 Backup / restore | xóa dữ liệu → khôi phục → đếm lại | `05_backup_restore.ps1` | `04_backup_restore.ps1` | `05_backup_restore.sh` | `05_backup_restore.ps1` |

Tổng cộng **47 truy vấn cơ bản và 46 truy vấn nâng cao** (yêu cầu gợi ý: ≥10 + ≥10 cho toàn đồ án). Mỗi truy vấn có mã riêng (`M-`, `R-`, `C-`, `N-` + `B`/`A` + số) để dẫn chiếu trong báo cáo Chương 5.

## Dữ liệu demo không làm hỏng dữ liệu thật

| CSDL | Cách tách dữ liệu demo | Xóa dữ liệu demo |
|---|---|---|
| MongoDB | thêm vào đúng 2 collection của web, gắn `seedTag: 'demo-v1'` → **hiện luôn trên trang sản phẩm** | `db.product_reviews.deleteMany({seedTag:'demo-v1'})` (tương tự `product_comments`) |
| Redis | tiền tố `DoAnWeb:demo:` (web dùng `DoAnWeb:cart:`, `DoAnWeb:product:`, `DoAnWeb:otp:`) | `redis-cli --scan --pattern "DoAnWeb:demo:*"` rồi `DEL` |
| Cassandra | ghi vào đúng 4 bảng lịch sử cho `customer:4…13` → **hiện trên trang /History** khi đăng nhập các tài khoản đó | `DELETE … WHERE actor_id='customer:N' AND month_bucket IN (202609,202610,202611)` |
| Neo4j | dataset riêng `demo` (web dùng `doanweb`; worker đồng bộ của web sẽ xóa mọi thứ lạ trong `doanweb`) | `MATCH (n {dataset:'demo'}) DETACH DELETE n` |

> **ID đã khớp với database của nhóm** (kiểm tra ngày 09/12/2026): sản phẩm Id 20–65 theo thứ tự trong `InsertValue.sql` (Id 20 = iPhone 17, Id 21 = iPhone 17 Pro), Id 66 = Sạc dự phòng Anker 20K, Id 67 = Tai nghe Sony WH-1000XM6; khách hàng Id 4–13 (Id 4 = Nguyễn Văn An, tài khoản `an.nguyen`; Id 11 Bùi Thị Kiều bị khóa). Các sản phẩm Bphone, Honor 1, Yphone T không dùng trong dữ liệu mẫu.
> Nếu sau này xóa/nạp lại database, chạy lại `SELECT Id, TenSanPham FROM tb_SanPham ORDER BY Id;` để kiểm tra trước khi nạp dữ liệu mẫu.

## Cách chạy (Windows)

**MongoDB** (cần `mongosh`; backup cần thêm MongoDB Database Tools):
```powershell
cd DoAnWeb\Database\NoSql\MongoDB
mongosh "mongodb://127.0.0.1:27017/DoAnWebFeedback" 01_create_schema.js
mongosh "mongodb://127.0.0.1:27017/DoAnWebFeedback" 02_seed_data.js
mongosh "mongodb://127.0.0.1:27017/DoAnWebFeedback" 03_basic_queries.js
mongosh "mongodb://127.0.0.1:27017/DoAnWebFeedback" 04_advanced_queries.js
powershell -ExecutionPolicy Bypass -File .\05_backup_restore.ps1
```
Để chụp ảnh: mở MongoDB Compass → tab **mongosh** ở dưới → dán từng khối truy vấn; hoặc dán `filter`/`pipeline` vào tab Documents / Aggregations.

**Redis** – PowerShell không hỗ trợ `<`, nên chạy qua `cmd` (giữ đúng tiếng Việt):
```powershell
cd DoAnWeb\Database\NoSql\Redis
cmd /c "redis-cli < 02_seed_and_basic.redis"
cmd /c "redis-cli < 03_advanced.redis"
powershell -ExecutionPolicy Bypass -File .\04_backup_restore.ps1 -Mode Demo
```
(`redis-cli.exe` nằm trong `.task-artifacts\redis\runtime\...` nếu chưa có trong PATH.) Mỗi nhóm lệnh có dòng `ECHO` làm tiêu đề nên kết quả đọc được ngay. Với R-A10 (Pub/Sub), mở thêm một cửa sổ `redis-cli` chạy `SUBSCRIBE DoAnWeb:demo:order-status` trước. RedisInsight: dán lệnh vào tab **Workbench**.

**Cassandra** (chạy trong distro WSL `DoAnWebCassandra`; ổ `C:` là `/mnt/c`):
```powershell
$d = '/mnt/c/Users/admin/Downloads/DoAnWeb/DoAnWeb/DoAnWeb/Database/NoSql/Cassandra'
wsl -d DoAnWebCassandra --exec /opt/doanweb-cassandra/bin/cqlsh 127.0.0.1 9042 -f "$d/02_seed_data.cql"
wsl -d DoAnWebCassandra --exec /opt/doanweb-cassandra/bin/cqlsh 127.0.0.1 9042 -f "$d/03_basic_queries.cql"
wsl -d DoAnWebCassandra --exec /opt/doanweb-cassandra/bin/cqlsh 127.0.0.1 9042 -f "$d/04_advanced_queries.cql"
wsl -d DoAnWebCassandra --user root --exec sh "$d/05_backup_restore.sh" demo
```
Chụp ảnh: chạy `cqlsh` tương tác rồi dán từng câu, hoặc dùng DBeaver / DataStax Studio.

**Neo4j** – mở http://localhost:7474, đăng nhập `neo4j` (mật khẩu trong connection string `Neo4j` của `Web.config`), bật *Settings → Enable multi statement query editor*, rồi dán lần lượt `01_`, `02_`, sau đó chạy **từng câu** trong `03_` và `04_` để xem dạng đồ thị/bảng. Backup:
```powershell
powershell -ExecutionPolicy Bypass -File .\05_backup_restore.ps1 -Mode Demo -Password <mật khẩu>
```
(Neo4j Community phải dừng khi dump/load; script tự dừng và khởi động lại bằng `Start-LocalNeo4j.ps1`.)

## Danh mục truy vấn

### MongoDB (`03_basic_queries.js`, `04_advanced_queries.js`)
| Mã | Nội dung |
|---|---|
| M-B01 | insertOne – khách gửi đánh giá mới |
| M-B02 | findOne theo `_id` |
| M-B03 | updateOne `$set` – sửa nội dung, số sao |
| M-B04 | Xóa mềm (`isDeleted = true`) như website |
| M-B05 | deleteMany – xóa cứng document thử |
| M-B06 | Lọc đánh giá 5 sao, sắp xếp mới nhất |
| M-B07 | Lọc theo khoảng số sao + khoảng ngày |
| M-B08 | Tìm theo từ khóa (regex, không phân biệt hoa thường) |
| M-B09 | Phân trang skip/limit |
| M-B10 | countDocuments theo trạng thái |
| M-B11 | updateMany – ẩn / hiện hàng loạt |
| M-B12 | Đánh giá của 1 khách (index `reviews_customer`) |
| M-A01 | `$group` – top sản phẩm theo điểm trung bình |
| M-A02 | Phân bố số sao toàn shop |
| M-A03 | `$facet` – tổng quan + phân bố + mới nhất trong 1 truy vấn |
| M-A04 | `$bucket` – thống kê theo tháng |
| M-A05 | `$lookup` (pipeline) + `$unwind` – nối đánh giá thấp với bình luận |
| M-A06 | `$unionWith` + `$group` – khách tương tác nhiều nhất |
| M-A07 | `$text` search + `textScore` |
| M-A08 | `findOneAndUpdate` với `$push` + `$inc` (cập nhật nguyên tử, mảng lồng nhau) |
| M-A09 | `explain()` – IXSCAN với index `reviews_product_date` |
| M-A10 | `explain()` khi ép `$natural` – COLLSCAN để so sánh |

### Redis (`02_seed_and_basic.redis`, `03_advanced.redis`)
| Mã | Nội dung |
|---|---|
| R-B01 | Cache sản phẩm: `SET … EX 300`, `GET`, `TTL` |
| R-B02 | Cache miss: `GET`, `EXISTS` |
| R-B03 | Giỏ hàng (Hash) `HSET`, `EXPIRE 7 ngày`, `HGETALL` |
| R-B04 | Sửa giỏ: `HINCRBY`, `HDEL`, `HLEN` |
| R-B05 | OTP (Hash, TTL 300s) + cooldown `SET NX EX 60` |
| R-B06 | Bộ đếm lượt xem `INCR` + `EXPIRE` |
| R-B07 | Tìm kiếm gần đây (List) `LPUSH` + `LTRIM` |
| R-B08 | Sản phẩm đã xem (Set) `SADD`, `SINTER` |
| R-B09 | `EXPIRE` / `PERSIST` / `TYPE` |
| R-B10 | `SCAN MATCH` (không dùng `KEYS *`) |
| R-B11 | Vô hiệu cache: `DEL` |
| R-A01 | Leaderboard bán chạy (Sorted Set) `ZADD`, `ZINCRBY`, `ZREVRANGE` |
| R-A02 | `ZREVRANK`, `ZSCORE` |
| R-A03 | Lọc theo điểm `ZRANGE … BYSCORE` |
| R-A04 | Gộp tháng thành quý `ZUNIONSTORE` |
| R-A05 | Transaction `MULTI`/`EXEC` khi đặt hàng |
| R-A06 | Khóa lạc quan `WATCH` |
| R-A07 | Lua: trừ tồn kho nguyên tử, không cho âm |
| R-A08 | Lua: xác thực OTP giống website |
| R-A09 | Lua: rate limit 5 lần/giờ |
| R-A10 | Pub/Sub thông báo trạng thái đơn hàng |
| R-A11 | `MEMORY USAGE`, `OBJECT ENCODING` |
| R-A12 | Cấu hình AOF/RDB, `maxmemory-policy` |

### Cassandra (`03_basic_queries.cql`, `04_advanced_queries.cql`)
| Mã | Nội dung |
|---|---|
| C-B01 | Đọc 1 partition (khách + tháng) |
| C-B02 | Lọc khoảng thời gian trên clustering key |
| C-B03 | Truy vấn theo loại hành động |
| C-B04 | Đảo chiều sắp xếp `ORDER BY … ASC` |
| C-B05 | `LIMIT` – trang 1 |
| C-B06 | Phân trang keyset (giống cursor của web) |
| C-B07 | INSERT 3 bảng trong `BATCH` |
| C-B08 | UPDATE theo đủ primary key |
| C-B09 | DELETE 1 dòng ở 3 bảng |
| C-B10 | `count(*)` trong partition |
| C-B11 | `IN` trên cột cuối của partition key |
| C-B12 | `DESCRIBE TABLE` |
| C-A01 | `GROUP BY` partition + `min`/`max` |
| C-A02 | Thống kê theo `action_type` |
| C-A03 | `TTL()`, `WRITETIME()` |
| C-A04 | `USING TTL 120` cho khách vãng lai |
| C-A05 | Lightweight transaction `IF NOT EXISTS` |
| C-A06 | Compare-and-set `IF cột = …`, `DELETE … IF EXISTS` |
| C-A07 | Bảng `counter` |
| C-A08 | Storage-Attached Index (SAI) truy vấn không cần partition key |
| C-A09 | Truy vấn xuyên 2 partition tháng theo giờ Việt Nam |
| C-A10 | Mức nhất quán `ONE` / `QUORUM` |
| C-A11 | `TRACING ON` |
| C-A12 | Replication + compaction trong `system_schema` |

### Neo4j (`03_basic_queries.cypher`, `04_advanced_queries.cypher`)
| Mã | Nội dung |
|---|---|
| N-B01 | Xem đồ thị khách – sản phẩm – danh mục |
| N-B02 | Lọc theo danh mục, sắp xếp giá |
| N-B03 | Lọc khoảng giá + `SKIP`/`LIMIT` |
| N-B04 | Tìm theo tên `CONTAINS` (text index) |
| N-B05 | Tạo node + quan hệ bằng `MERGE` |
| N-B06 | Tạo quan hệ VIEWED, PURCHASED |
| N-B07 | `SET` sửa thuộc tính node và quan hệ |
| N-B08 | `DELETE` quan hệ |
| N-B09 | `DETACH DELETE` node |
| N-B10 | Đếm sản phẩm theo danh mục |
| N-B11 | Lịch sử tương tác của 1 khách |
| N-B12 | Khách bị khóa – `OPTIONAL MATCH` |
| N-A01 | “Người mua X cũng mua” (2 bước) |
| N-A02 | Gợi ý cá nhân hóa – cùng công thức với website |
| N-A03 | Khách tương tự (Jaccard) |
| N-A04 | `shortestPath` giữa 2 khách |
| N-A05 | Đường đi độ dài thay đổi `*1..4` |
| N-A06 | Thống kê danh mục – `CALL {}` + `COUNT {}` |
| N-A07 | Thương hiệu yêu thích (qua node Brand) |
| N-A08 | Degree centrality |
| N-A09 | Xem nhiều nhưng chưa ai mua – `EXISTS {}` |
| N-A10 | Cặp sản phẩm hay được xem cùng nhau |
| N-A11 | Đánh giá thấp → gợi ý sản phẩm thay thế |
| N-A12 | `PROFILE` – dùng index của constraint |

## Đã kiểm tra
- Redis: chạy thật cả `02_` và `03_` trên Redis 7.0, không lỗi; quy trình backup → xóa → restore → khởi động lại đã thử thành công (15/15 key được khôi phục).
- Neo4j: cả 4 file qua trình kiểm tra cú pháp chính thức của Neo4j (`@neo4j-cypher/language-support`), không lỗi.
- MongoDB: 4 file qua kiểm tra cú pháp JavaScript; seed + truy vấn cơ bản + aggregation chạy đúng trên bộ mô phỏng truy vấn MongoDB (trừ `$text`, `explain`, `collMod` cần server thật).
- Cassandra: chưa chạy được trên server thật (môi trường kiểm tra không có Cassandra); đã rà thủ công theo cú pháp CQL của Cassandra 5.0.
- Các file `.ps1` chưa chạy thử trên Windows. Nếu gặp lỗi, gửi lại nội dung lỗi để sửa.
