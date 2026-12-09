-- 04_advanced_queries.cql - Truy vấn nâng cao Cassandra 5.0: TTL / WRITETIME, lightweight transaction (IF ...),
-- GROUP BY, hàm tổng hợp, bảng counter, Storage-Attached Index (SAI), mức nhất quán, tracing.
-- Chạy sau 02_seed_data.cql (cùng cách chạy với 03_basic_queries.cql).
USE doanweb_history;

-- C-A01 GROUP BY trên partition key: số hoạt động của khách 4 theo từng tháng
SELECT actor_id, month_bucket, count(*) AS so_hoat_dong, min(occurred_at) AS dau_tien, max(occurred_at) AS gan_nhat
FROM user_actions_by_user_month
WHERE actor_id = 'customer:4' AND month_bucket IN (202609, 202610, 202611)
GROUP BY actor_id, month_bucket;

-- C-A02 Thống kê theo loại hành động của khách 4 trong tháng 9 (partition key gồm action_type)
SELECT action_type, count(*) AS so_lan
FROM user_actions_by_type_month
WHERE actor_id = 'customer:4'
  AND action_type IN ('view_product', 'search', 'cart_add', 'checkout_completed', 'review_create', 'comment_create', 'login')
  AND month_bucket = 202609
GROUP BY actor_id, action_type, month_bucket;

-- C-A03 TTL và WRITETIME: mỗi dòng tự hết hạn sau 180 ngày (default_time_to_live). Xem còn bao nhiêu giây.
SELECT occurred_at, action_type, TTL(route) AS con_lai_giay, WRITETIME(route) AS ghi_luc_micro
FROM user_actions_by_user_month
WHERE actor_id = 'customer:4' AND month_bucket = 202611 LIMIT 3;

-- C-A04 Ghi với TTL riêng: sự kiện của khách vãng lai chỉ giữ 120 giây (chạy lại SELECT sau 2 phút sẽ không còn)
INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, action_type, search_term, result_count, route)
VALUES ('guest:0000000000000000000000000000d001', 202611, '2026-11-10 09:00:00+0000', 22222222-2222-4222-8222-222222222222,
        'search', 'tai nghe chống ồn', 4, '/Search/Index')
USING TTL 120;
SELECT action_type, search_term, TTL(search_term) AS con_lai_giay
FROM user_actions_by_user_month
WHERE actor_id = 'guest:0000000000000000000000000000d001' AND month_bucket = 202611;

-- C-A05 Lightweight transaction (Paxos): chống ghi trùng sự kiện khi client gửi lại (retry).
-- Lần 1: [applied] = True. Lần 2 cùng khóa: [applied] = False và trả về dòng đang có.
INSERT INTO user_actions_by_type_month (actor_id, action_type, month_bucket, occurred_at, event_id, customer_id, resource_id, route)
VALUES ('customer:5', 'checkout_completed', 202611, '2026-11-10 10:00:00+0000', 33333333-3333-4333-8333-333333333333, 5, '9001', '/ThanhToan/Index')
IF NOT EXISTS;
INSERT INTO user_actions_by_type_month (actor_id, action_type, month_bucket, occurred_at, event_id, customer_id, resource_id, route)
VALUES ('customer:5', 'checkout_completed', 202611, '2026-11-10 10:00:00+0000', 33333333-3333-4333-8333-333333333333, 5, '9001', '/ThanhToan/Index')
IF NOT EXISTS;

-- C-A06 Cập nhật có điều kiện (compare-and-set): chỉ đổi khi giá trị hiện tại đúng như mong đợi
UPDATE user_actions_by_type_month SET resource_id = '9002'
WHERE actor_id = 'customer:5' AND action_type = 'checkout_completed' AND month_bucket = 202611
  AND occurred_at = '2026-11-10 10:00:00+0000' AND event_id = 33333333-3333-4333-8333-333333333333
IF resource_id = '9001';
-- Dọn dòng thử nghiệm (xóa có điều kiện IF EXISTS)
DELETE FROM user_actions_by_type_month
WHERE actor_id = 'customer:5' AND action_type = 'checkout_completed' AND month_bucket = 202611
  AND occurred_at = '2026-11-10 10:00:00+0000' AND event_id = 33333333-3333-4333-8333-333333333333
IF EXISTS;

-- C-A07 Bảng COUNTER: đếm lượt hành động theo ngày (bảng phụ cho dashboard, tách khỏi bảng log)
CREATE TABLE IF NOT EXISTS daily_action_counts (
    day int, action_type text, total counter,
    PRIMARY KEY ((day), action_type)
);
UPDATE daily_action_counts SET total = total + 1 WHERE day = 20261110 AND action_type = 'view_product';
UPDATE daily_action_counts SET total = total + 1 WHERE day = 20261110 AND action_type = 'view_product';
UPDATE daily_action_counts SET total = total + 1 WHERE day = 20261110 AND action_type = 'search';
UPDATE daily_action_counts SET total = total + 3 WHERE day = 20261110 AND action_type = 'cart_add';
SELECT action_type, total FROM daily_action_counts WHERE day = 20261110;

-- C-A08 Storage-Attached Index (SAI, mới trong Cassandra 5.0): tìm những ai đã xem sản phẩm 66
-- mà không cần biết partition key và không dùng ALLOW FILTERING. (Dùng cho thống kê, không dùng cho trang web chính.)
CREATE INDEX IF NOT EXISTS product_views_product_sai ON product_views_by_user_month (product_id) USING 'sai';
-- Lưu ý: index SAI cần vài giây để xây xong. Lần chạy đầu nếu 2 câu dưới báo INDEX_NOT_AVAILABLE, đợi khoảng 10 giây rồi chạy lại 2 câu này.
SELECT actor_id, occurred_at, product_name
FROM product_views_by_user_month
WHERE product_id = 66;
-- Kết hợp SAI với partition key: khách 4 xem sản phẩm 66 những lần nào trong tháng 10
SELECT occurred_at, product_name FROM product_views_by_user_month
WHERE actor_id = 'customer:4' AND month_bucket = 202610 AND product_id = 66;

-- C-A09 Truy vấn xuyên 2 tháng (giờ Việt Nam): toàn bộ tháng 10/2026 giờ VN = [30/09 17:00Z, 31/10 17:00Z)
-- nên phải đọc 2 partition 202609 và 202610 rồi gộp (ứng dụng làm việc này trong HistoryQueryService)
SELECT month_bucket, occurred_at, action_type FROM user_actions_by_user_month
WHERE actor_id = 'customer:4' AND month_bucket IN (202609, 202610)
  AND occurred_at >= '2026-09-30 17:00:00+0000' AND occurred_at < '2026-10-31 17:00:00+0000';

-- C-A10 Mức nhất quán (tunable consistency). Cụm demo có 1 node, RF = 1 nên ONE / QUORUM / ALL đều thành công;
-- với RF = 3: ghi QUORUM + đọc QUORUM (2 + 2 > 3) cho nhất quán mạnh.
CONSISTENCY ONE;
SELECT count(*) FROM user_actions_by_user_month WHERE actor_id = 'customer:7' AND month_bucket = 202610;
CONSISTENCY QUORUM;
SELECT count(*) FROM user_actions_by_user_month WHERE actor_id = 'customer:7' AND month_bucket = 202610;
CONSISTENCY ONE;

-- C-A11 TRACING: xem Cassandra đọc bao nhiêu SSTable, mất bao lâu cho 1 truy vấn theo partition
TRACING ON;
SELECT occurred_at, action_type FROM user_actions_by_user_month
WHERE actor_id = 'customer:8' AND month_bucket = 202610 LIMIT 5;
TRACING OFF;

-- C-A12 Thông tin replication và compaction (TimeWindowCompactionStrategy cho dữ liệu chuỗi thời gian)
SELECT keyspace_name, replication FROM system_schema.keyspaces WHERE keyspace_name = 'doanweb_history';
SELECT table_name, default_time_to_live, compaction FROM system_schema.tables WHERE keyspace_name = 'doanweb_history';

-- Muốn gỡ phần thêm cho demo:
-- DROP INDEX IF EXISTS product_views_product_sai;
-- DROP TABLE IF EXISTS daily_action_counts;
