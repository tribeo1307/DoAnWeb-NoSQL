-- 03_basic_queries.cql - Truy vấn cơ bản Cassandra: đọc theo partition key, lọc theo clustering key,
-- sắp xếp, phân trang, thêm / sửa / xóa. Không dùng ALLOW FILTERING (mọi truy vấn đều chỉ rõ partition).
-- Chạy sau 02_seed_data.cql:
--   wsl --distribution DoAnWebCassandra --exec /opt/doanweb-cassandra/bin/cqlsh 127.0.0.1 9042 -f <đường dẫn /mnt/c/... tới file này>
-- Hoặc dán từng câu vào cqlsh / DataStax Studio / DBeaver để chụp ảnh minh chứng.
USE doanweb_history;

-- C-B01 Lịch sử xem sản phẩm của khách 4 trong tháng 9/2026 (1 partition, mới nhất trước)
SELECT occurred_at, product_id, product_name
FROM product_views_by_user_month
WHERE actor_id = 'customer:4' AND month_bucket = 202609;

-- C-B02 Lọc theo khoảng thời gian trên clustering key: khách 4 làm gì trong ngày 14/09/2026 (giờ UTC)
SELECT occurred_at, action_type, product_id, product_name
FROM user_actions_by_user_month
WHERE actor_id = 'customer:4' AND month_bucket = 202609
  AND occurred_at >= '2026-09-14 00:00:00+0000' AND occurred_at < '2026-09-15 00:00:00+0000';

-- C-B03 Truy vấn theo loại hành động: các lần khách 4 đặt hàng thành công trong tháng 9 (bảng partition theo action_type)
SELECT occurred_at, resource_id AS order_id, route
FROM user_actions_by_type_month
WHERE actor_id = 'customer:4' AND action_type = 'checkout_completed' AND month_bucket = 202609;

-- C-B04 Lịch sử tìm kiếm của khách 4 tháng 10, sắp xếp CŨ -> MỚI (đảo chiều clustering order)
SELECT occurred_at, search_term, result_count
FROM search_history_by_user_month
WHERE actor_id = 'customer:4' AND month_bucket = 202610
ORDER BY occurred_at ASC, event_id ASC;

-- C-B05 Lấy 5 hoạt động mới nhất (trang 1)
SELECT occurred_at, event_id, action_type, product_name
FROM user_actions_by_user_month
WHERE actor_id = 'customer:4' AND month_bucket = 202609
LIMIT 5;

-- C-B06 Phân trang kiểu keyset (giống cursor của trang /History): trang 2 = các dòng cũ hơn mốc cuối của trang 1.
-- Thay mốc thời gian bằng occurred_at của dòng cuối cùng ở C-B05.
SELECT occurred_at, event_id, action_type, product_name
FROM user_actions_by_user_month
WHERE actor_id = 'customer:4' AND month_bucket = 202609
  AND occurred_at < '2026-09-21 13:16:38+0000'
LIMIT 5;

-- C-B07 Thêm 1 sự kiện mới (Create). Ứng dụng ghi cùng lúc vào 2-3 bảng bằng LOGGED BATCH.
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route)
  VALUES ('customer:4', 202611, '2026-11-10 08:00:00+0000', 11111111-1111-4111-8111-111111111111, 4, 'view_product', 22, 'iPhone 17 Pro Max', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route)
  VALUES ('customer:4', 202611, '2026-11-10 08:00:00+0000', 11111111-1111-4111-8111-111111111111, 4, 'view_product', 22, 'iPhone 17 Pro Max', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route)
  VALUES ('customer:4', 202611, '2026-11-10 08:00:00+0000', 11111111-1111-4111-8111-111111111111, 4, 'view_product', 22, 'iPhone 17 Pro Max', '/SanPham/ChiTietSP');
APPLY BATCH;
SELECT occurred_at, product_id, product_name FROM product_views_by_user_month
WHERE actor_id = 'customer:4' AND month_bucket = 202611;

-- C-B08 Sửa (Update) theo đầy đủ primary key: đổi tên sản phẩm hiển thị
UPDATE product_views_by_user_month SET product_name = 'iPhone 17 Pro Max 256GB'
WHERE actor_id = 'customer:4' AND month_bucket = 202611
  AND occurred_at = '2026-11-10 08:00:00+0000' AND event_id = 11111111-1111-4111-8111-111111111111;
SELECT product_id, product_name FROM product_views_by_user_month
WHERE actor_id = 'customer:4' AND month_bucket = 202611 AND occurred_at = '2026-11-10 08:00:00+0000';

-- C-B09 Xóa (Delete) đúng 1 dòng ở cả 3 bảng
BEGIN BATCH
  DELETE FROM user_actions_by_user_month WHERE actor_id = 'customer:4' AND month_bucket = 202611
    AND occurred_at = '2026-11-10 08:00:00+0000' AND event_id = 11111111-1111-4111-8111-111111111111;
  DELETE FROM user_actions_by_type_month WHERE actor_id = 'customer:4' AND action_type = 'view_product' AND month_bucket = 202611
    AND occurred_at = '2026-11-10 08:00:00+0000' AND event_id = 11111111-1111-4111-8111-111111111111;
  DELETE FROM product_views_by_user_month WHERE actor_id = 'customer:4' AND month_bucket = 202611
    AND occurred_at = '2026-11-10 08:00:00+0000' AND event_id = 11111111-1111-4111-8111-111111111111;
APPLY BATCH;

-- C-B10 Đếm số hoạt động của khách 4 trong tháng 9 (count trong 1 partition)
SELECT count(*) AS so_hoat_dong FROM user_actions_by_user_month
WHERE actor_id = 'customer:4' AND month_bucket = 202609;

-- C-B11 Xem 3 tháng cùng lúc bằng IN trên cột cuối của partition key
SELECT month_bucket, occurred_at, action_type, product_name
FROM user_actions_by_user_month
WHERE actor_id = 'customer:5' AND month_bucket IN (202609, 202610, 202611)
LIMIT 15;

-- C-B12 Cấu trúc bảng: partition key, clustering key, TTL mặc định, compaction
DESCRIBE TABLE user_actions_by_type_month;
