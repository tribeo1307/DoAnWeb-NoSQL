-- 02_seed_data.cql - Dữ liệu lịch sử mẫu (tháng 09-11/2026) cho keyspace doanweb_history.
-- Chạy: cqlsh 127.0.0.1 9042 -f 02_seed_data.cql   (chạy sau init.cql)
-- Giống ứng dụng: mỗi sự kiện ghi vào 2-3 bảng trong cùng một LOGGED BATCH; event_id cố định nên chạy lại không bị trùng.
-- TTL lấy mặc định của bảng (default_time_to_live = 180 ngày). Cột không có giá trị được bỏ qua (không ghi null) để tránh tombstone.
USE doanweb_history;

BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202609, '2026-09-06 02:54:57+0000', 4a082b56-ef67-5180-8205-4742836c92c5, 10, 'view_product', 40, 'Dell Alienware 16', '40', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202609, '2026-09-06 02:54:57+0000', 4a082b56-ef67-5180-8205-4742836c92c5, 10, 'view_product', 40, 'Dell Alienware 16', '40', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202609, '2026-09-06 02:54:57+0000', 4a082b56-ef67-5180-8205-4742836c92c5, 10, 'view_product', 40, 'Dell Alienware 16', '40', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:10', 202609, '2026-09-06 02:59:57+0000', f01e55bb-f827-512e-a4ba-a828cf871d34, 10, 'comment_create', 40, 'Dell Alienware 16', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:10', 202609, '2026-09-06 02:59:57+0000', f01e55bb-f827-512e-a4ba-a828cf871d34, 10, 'comment_create', 40, 'Dell Alienware 16', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202609, '2026-09-07 12:33:55+0000', 55b5388b-36f7-571f-b983-269079451b6d, 10, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202609, '2026-09-07 12:33:55+0000', 55b5388b-36f7-571f-b983-269079451b6d, 10, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202609, '2026-09-07 12:33:55+0000', 55b5388b-36f7-571f-b983-269079451b6d, 10, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:10', 202609, '2026-09-07 12:59:55+0000', 7d07133c-a5a3-5e03-9b77-a60096a3ee64, 10, 'cart_add', 67, 'Tai nghe Sony WH-1000XM6', 1, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:10', 202609, '2026-09-07 12:59:55+0000', 7d07133c-a5a3-5e03-9b77-a60096a3ee64, 10, 'cart_add', 67, 'Tai nghe Sony WH-1000XM6', 1, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:10', 202609, '2026-09-08 02:46:56+0000', 4fc5e27a-9ed3-5b21-bb7f-d1dae7371cd8, 10, 'search', 'laptop sinh viên', 2, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:10', 202609, '2026-09-08 02:46:56+0000', 4fc5e27a-9ed3-5b21-bb7f-d1dae7371cd8, 10, 'search', 'laptop sinh viên', 2, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:10', 202609, '2026-09-08 02:46:56+0000', 4fc5e27a-9ed3-5b21-bb7f-d1dae7371cd8, 10, 'search', 'laptop sinh viên', 2, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202609, '2026-09-08 17:34:07+0000', ada9e6f1-465b-5064-91ff-8d9609d3ce0c, 10, 'view_product', 39, 'Asus ZenBook Duo', '39', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202609, '2026-09-08 17:34:07+0000', ada9e6f1-465b-5064-91ff-8d9609d3ce0c, 10, 'view_product', 39, 'Asus ZenBook Duo', '39', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202609, '2026-09-08 17:34:07+0000', ada9e6f1-465b-5064-91ff-8d9609d3ce0c, 10, 'view_product', 39, 'Asus ZenBook Duo', '39', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:10', 202609, '2026-09-08 17:39:07+0000', e55d3eaf-c99c-5ecd-92c4-5d805db3ae47, 10, 'comment_create', 39, 'Asus ZenBook Duo', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:10', 202609, '2026-09-08 17:39:07+0000', e55d3eaf-c99c-5ecd-92c4-5d805db3ae47, 10, 'comment_create', 39, 'Asus ZenBook Duo', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:10', 202609, '2026-09-08 18:01:07+0000', 77c18643-d847-590a-806c-50951c3fc879, 10, 'cart_add', 39, 'Asus ZenBook Duo', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:10', 202609, '2026-09-08 18:01:07+0000', 77c18643-d847-590a-806c-50951c3fc879, 10, 'cart_add', 39, 'Asus ZenBook Duo', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:10', 202609, '2026-09-09 04:33:55+0000', 7790c402-2340-5d89-b1ac-06b6689630d2, 10, 'checkout_completed', '1017', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:10', 202609, '2026-09-09 04:33:55+0000', 7790c402-2340-5d89-b1ac-06b6689630d2, 10, 'checkout_completed', '1017', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202609, '2026-09-10 06:34:17+0000', f25a0624-024b-5a69-a3b7-752d2201f796, 10, 'view_product', 49, 'MacBook Air M2 2022', '49', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202609, '2026-09-10 06:34:17+0000', f25a0624-024b-5a69-a3b7-752d2201f796, 10, 'view_product', 49, 'MacBook Air M2 2022', '49', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202609, '2026-09-10 06:34:17+0000', f25a0624-024b-5a69-a3b7-752d2201f796, 10, 'view_product', 49, 'MacBook Air M2 2022', '49', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202609, '2026-09-10 06:52:17+0000', 77ec42cd-ba99-57cb-881d-f32bb429f289, 10, 'view_product', 43, 'Dell XPS 13', '43', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202609, '2026-09-10 06:52:17+0000', 77ec42cd-ba99-57cb-881d-f32bb429f289, 10, 'view_product', 43, 'Dell XPS 13', '43', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202609, '2026-09-10 06:52:17+0000', 77ec42cd-ba99-57cb-881d-f32bb429f289, 10, 'view_product', 43, 'Dell XPS 13', '43', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:10', 202609, '2026-09-10 06:57:17+0000', 87c25738-665a-5700-8300-4f56e16d1c95, 10, 'comment_create', 43, 'Dell XPS 13', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:10', 202609, '2026-09-10 06:57:17+0000', 87c25738-665a-5700-8300-4f56e16d1c95, 10, 'comment_create', 43, 'Dell XPS 13', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:10', 202609, '2026-09-10 07:33:21+0000', 8f8d5189-4c84-544a-a5a0-a35e14f14997, 10, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:10', 202609, '2026-09-10 07:33:21+0000', 8f8d5189-4c84-544a-a5a0-a35e14f14997, 10, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:10', 202609, '2026-09-11 04:33:55+0000', d01a5681-72a8-58f4-b279-8170bf01e9b1, 10, 'review_create', 67, 'Tai nghe Sony WH-1000XM6', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:10', 202609, '2026-09-11 04:33:55+0000', d01a5681-72a8-58f4-b279-8170bf01e9b1, 10, 'review_create', 67, 'Tai nghe Sony WH-1000XM6', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:10', 202609, '2026-09-20 21:25:33+0000', 85971bd8-21bb-56f1-b747-65313cf340b2, 10, 'search', 'macbook', 6, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:10', 202609, '2026-09-20 21:25:33+0000', 85971bd8-21bb-56f1-b747-65313cf340b2, 10, 'search', 'macbook', 6, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:10', 202609, '2026-09-20 21:25:33+0000', 85971bd8-21bb-56f1-b747-65313cf340b2, 10, 'search', 'macbook', 6, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202610, '2026-10-01 00:32:16+0000', 031cab45-046b-5a70-b56f-3ad4e69fc90b, 10, 'view_product', 56, 'Samsung Galaxy Tab A9+', '56', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202610, '2026-10-01 00:32:16+0000', 031cab45-046b-5a70-b56f-3ad4e69fc90b, 10, 'view_product', 56, 'Samsung Galaxy Tab A9+', '56', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202610, '2026-10-01 00:32:16+0000', 031cab45-046b-5a70-b56f-3ad4e69fc90b, 10, 'view_product', 56, 'Samsung Galaxy Tab A9+', '56', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:10', 202610, '2026-10-01 01:01:16+0000', 9ac54081-99e5-56f3-b88a-aa8f4df5dfab, 10, 'cart_add', 56, 'Samsung Galaxy Tab A9+', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:10', 202610, '2026-10-01 01:01:16+0000', 9ac54081-99e5-56f3-b88a-aa8f4df5dfab, 10, 'cart_add', 56, 'Samsung Galaxy Tab A9+', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:10', 202610, '2026-10-04 01:28:09+0000', d01c470f-4b20-5204-8e17-60f45bee6210, 10, 'search', 'dell xps', 8, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:10', 202610, '2026-10-04 01:28:09+0000', d01c470f-4b20-5204-8e17-60f45bee6210, 10, 'search', 'dell xps', 8, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:10', 202610, '2026-10-04 01:28:09+0000', d01c470f-4b20-5204-8e17-60f45bee6210, 10, 'search', 'dell xps', 8, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202610, '2026-10-07 03:43:09+0000', bdb9805f-3958-5a31-aac9-17cf19b09e8a, 10, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202610, '2026-10-07 03:43:09+0000', bdb9805f-3958-5a31-aac9-17cf19b09e8a, 10, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202610, '2026-10-07 03:43:09+0000', bdb9805f-3958-5a31-aac9-17cf19b09e8a, 10, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:10', 202610, '2026-10-10 03:14:53+0000', 951f68ce-2c9f-529f-a74e-fd98a281c907, 10, 'search', 'tai nghe', 6, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:10', 202610, '2026-10-10 03:14:53+0000', 951f68ce-2c9f-529f-a74e-fd98a281c907, 10, 'search', 'tai nghe', 6, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:10', 202610, '2026-10-10 03:14:53+0000', 951f68ce-2c9f-529f-a74e-fd98a281c907, 10, 'search', 'tai nghe', 6, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:10', 202610, '2026-10-23 20:28:39+0000', cc9d6c62-cc6c-5afb-829a-35d8639308a2, 10, 'search', 'laptop sinh viên', 12, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:10', 202610, '2026-10-23 20:28:39+0000', cc9d6c62-cc6c-5afb-829a-35d8639308a2, 10, 'search', 'laptop sinh viên', 12, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:10', 202610, '2026-10-23 20:28:39+0000', cc9d6c62-cc6c-5afb-829a-35d8639308a2, 10, 'search', 'laptop sinh viên', 12, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202611, '2026-11-03 11:40:11+0000', fd6254e5-6b7c-5a94-924e-ddfa734dfa79, 10, 'view_product', 43, 'Dell XPS 13', '43', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202611, '2026-11-03 11:40:11+0000', fd6254e5-6b7c-5a94-924e-ddfa734dfa79, 10, 'view_product', 43, 'Dell XPS 13', '43', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202611, '2026-11-03 11:40:11+0000', fd6254e5-6b7c-5a94-924e-ddfa734dfa79, 10, 'view_product', 43, 'Dell XPS 13', '43', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202611, '2026-11-05 14:43:21+0000', a49558fa-d37f-5453-88b0-3af8ef98d200, 10, 'view_product', 42, 'Dell Latitude 7350', '42', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202611, '2026-11-05 14:43:21+0000', a49558fa-d37f-5453-88b0-3af8ef98d200, 10, 'view_product', 42, 'Dell Latitude 7350', '42', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:10', 202611, '2026-11-05 14:43:21+0000', a49558fa-d37f-5453-88b0-3af8ef98d200, 10, 'view_product', 42, 'Dell Latitude 7350', '42', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:10', 202611, '2026-11-07 15:48:38+0000', 71f02b36-13ec-58af-8432-d4676ae06a50, 10, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:10', 202611, '2026-11-07 15:48:38+0000', 71f02b36-13ec-58af-8432-d4676ae06a50, 10, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-04 11:49:41+0000', 3037f0cb-8051-5f88-9a51-7c8892935850, 12, 'view_product', 22, 'iPhone 17 Pro Max', '22', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-04 11:49:41+0000', 3037f0cb-8051-5f88-9a51-7c8892935850, 12, 'view_product', 22, 'iPhone 17 Pro Max', '22', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-04 11:49:41+0000', 3037f0cb-8051-5f88-9a51-7c8892935850, 12, 'view_product', 22, 'iPhone 17 Pro Max', '22', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:12', 202609, '2026-09-04 12:03:41+0000', 6bc4b7fc-d051-5639-90d3-52b3d1b23b07, 12, 'cart_add', 22, 'iPhone 17 Pro Max', 1, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:12', 202609, '2026-09-04 12:03:41+0000', 6bc4b7fc-d051-5639-90d3-52b3d1b23b07, 12, 'cart_add', 22, 'iPhone 17 Pro Max', 1, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:12', 202609, '2026-09-04 13:23:00+0000', 34c65cba-42f4-554a-a8b7-0dc605320ed0, 12, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:12', 202609, '2026-09-04 13:23:00+0000', 34c65cba-42f4-554a-a8b7-0dc605320ed0, 12, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:12', 202609, '2026-09-05 05:49:41+0000', 6c9d0ffd-00da-56ef-957c-0d66c281b964, 12, 'checkout_completed', '1018', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:12', 202609, '2026-09-05 05:49:41+0000', 6c9d0ffd-00da-56ef-957c-0d66c281b964, 12, 'checkout_completed', '1018', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-05 23:50:46+0000', d6a84597-6a25-5fb4-925d-02744162fccd, 12, 'view_product', 28, 'Samsung Galaxy A56', '28', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-05 23:50:46+0000', d6a84597-6a25-5fb4-925d-02744162fccd, 12, 'view_product', 28, 'Samsung Galaxy A56', '28', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-05 23:50:46+0000', d6a84597-6a25-5fb4-925d-02744162fccd, 12, 'view_product', 28, 'Samsung Galaxy A56', '28', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:12', 202609, '2026-09-07 05:49:41+0000', bf61d719-8d58-5577-ba6e-e3da5098e9dd, 12, 'review_create', 22, 'iPhone 17 Pro Max', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:12', 202609, '2026-09-07 05:49:41+0000', bf61d719-8d58-5577-ba6e-e3da5098e9dd, 12, 'review_create', 22, 'iPhone 17 Pro Max', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:12', 202609, '2026-09-07 16:45:55+0000', 3d64dd06-f884-5a75-8e42-f78f50d3d0b3, 12, 'search', 'xiaomi 15', 10, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:12', 202609, '2026-09-07 16:45:55+0000', 3d64dd06-f884-5a75-8e42-f78f50d3d0b3, 12, 'search', 'xiaomi 15', 10, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:12', 202609, '2026-09-07 16:45:55+0000', 3d64dd06-f884-5a75-8e42-f78f50d3d0b3, 12, 'search', 'xiaomi 15', 10, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-10 21:01:37+0000', cbd856f1-7c44-5359-9577-5b3851b5dcbf, 12, 'view_product', 23, 'iPhone Air', '23', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-10 21:01:37+0000', cbd856f1-7c44-5359-9577-5b3851b5dcbf, 12, 'view_product', 23, 'iPhone Air', '23', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-10 21:01:37+0000', cbd856f1-7c44-5359-9577-5b3851b5dcbf, 12, 'view_product', 23, 'iPhone Air', '23', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-16 10:20:28+0000', eb11bb02-f599-5d85-9a22-62a3236c2b53, 12, 'view_product', 28, 'Samsung Galaxy A56', '28', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-16 10:20:28+0000', eb11bb02-f599-5d85-9a22-62a3236c2b53, 12, 'view_product', 28, 'Samsung Galaxy A56', '28', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-16 10:20:28+0000', eb11bb02-f599-5d85-9a22-62a3236c2b53, 12, 'view_product', 28, 'Samsung Galaxy A56', '28', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:12', 202609, '2026-09-16 14:11:42+0000', 84acb843-3819-5540-ae5b-9b3d92d612b9, 12, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:12', 202609, '2026-09-16 14:11:42+0000', 84acb843-3819-5540-ae5b-9b3d92d612b9, 12, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-18 02:56:56+0000', 947eed59-7fa2-59d8-b85d-c8725a76b89d, 12, 'view_product', 35, 'Xiaomi Redmi Note 14 Pro+', '35', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-18 02:56:56+0000', 947eed59-7fa2-59d8-b85d-c8725a76b89d, 12, 'view_product', 35, 'Xiaomi Redmi Note 14 Pro+', '35', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-18 02:56:56+0000', 947eed59-7fa2-59d8-b85d-c8725a76b89d, 12, 'view_product', 35, 'Xiaomi Redmi Note 14 Pro+', '35', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-25 14:46:58+0000', 7cc31802-6b7e-5356-907f-302e0a6c8b45, 12, 'view_product', 27, 'OPPO Reno12 Pro', '27', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-25 14:46:58+0000', 7cc31802-6b7e-5356-907f-302e0a6c8b45, 12, 'view_product', 27, 'OPPO Reno12 Pro', '27', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202609, '2026-09-25 14:46:58+0000', 7cc31802-6b7e-5356-907f-302e0a6c8b45, 12, 'view_product', 27, 'OPPO Reno12 Pro', '27', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:12', 202610, '2026-10-06 09:18:03+0000', bdbb5055-367b-51dd-8294-8255acc6bbf7, 12, 'search', 'oppo', 3, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:12', 202610, '2026-10-06 09:18:03+0000', bdbb5055-367b-51dd-8294-8255acc6bbf7, 12, 'search', 'oppo', 3, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:12', 202610, '2026-10-06 09:18:03+0000', bdbb5055-367b-51dd-8294-8255acc6bbf7, 12, 'search', 'oppo', 3, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-07 12:34:18+0000', dadc00cd-234d-5fa2-a472-1065d6495217, 12, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-07 12:34:18+0000', dadc00cd-234d-5fa2-a472-1065d6495217, 12, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-07 12:34:18+0000', dadc00cd-234d-5fa2-a472-1065d6495217, 12, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:12', 202610, '2026-10-07 12:36:18+0000', c946b769-f8f4-54e7-acda-cf2cb8e7642c, 12, 'cart_add', 66, 'Sạc dự phòng Anker 20K', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:12', 202610, '2026-10-07 12:36:18+0000', c946b769-f8f4-54e7-acda-cf2cb8e7642c, 12, 'cart_add', 66, 'Sạc dự phòng Anker 20K', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-08 03:18:36+0000', 20981b7d-4350-5bb7-b906-568298913d27, 12, 'view_product', 20, 'iPhone 17', '20', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-08 03:18:36+0000', 20981b7d-4350-5bb7-b906-568298913d27, 12, 'view_product', 20, 'iPhone 17', '20', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-08 03:18:36+0000', 20981b7d-4350-5bb7-b906-568298913d27, 12, 'view_product', 20, 'iPhone 17', '20', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:12', 202610, '2026-10-08 03:23:36+0000', 5d8d163d-435a-5add-b934-9e323f006f37, 12, 'comment_create', 20, 'iPhone 17', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:12', 202610, '2026-10-08 03:23:36+0000', 5d8d163d-435a-5add-b934-9e323f006f37, 12, 'comment_create', 20, 'iPhone 17', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:12', 202610, '2026-10-08 15:34:18+0000', 6b7b2c31-273c-5a25-8e0e-9e5008a89795, 12, 'checkout_completed', '1019', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:12', 202610, '2026-10-08 15:34:18+0000', 6b7b2c31-273c-5a25-8e0e-9e5008a89795, 12, 'checkout_completed', '1019', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:12', 202610, '2026-10-09 14:19:42+0000', 85a89cf3-2c81-5e6a-9373-b7a2abfe5b9c, 12, 'search', 'xiaomi 15', 10, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:12', 202610, '2026-10-09 14:19:42+0000', 85a89cf3-2c81-5e6a-9373-b7a2abfe5b9c, 12, 'search', 'xiaomi 15', 10, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:12', 202610, '2026-10-09 14:19:42+0000', 85a89cf3-2c81-5e6a-9373-b7a2abfe5b9c, 12, 'search', 'xiaomi 15', 10, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:12', 202610, '2026-10-11 15:34:18+0000', 0af7976f-200d-510c-9834-ab1fcf6621d7, 12, 'review_create', 66, 'Sạc dự phòng Anker 20K', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:12', 202610, '2026-10-11 15:34:18+0000', 0af7976f-200d-510c-9834-ab1fcf6621d7, 12, 'review_create', 66, 'Sạc dự phòng Anker 20K', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-14 00:48:27+0000', 7c3ab878-0aaa-5c5b-96c5-cacb781fe46f, 12, 'view_product', 29, 'Samsung Galaxy Z Flip7', '29', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-14 00:48:27+0000', 7c3ab878-0aaa-5c5b-96c5-cacb781fe46f, 12, 'view_product', 29, 'Samsung Galaxy Z Flip7', '29', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-14 00:48:27+0000', 7c3ab878-0aaa-5c5b-96c5-cacb781fe46f, 12, 'view_product', 29, 'Samsung Galaxy Z Flip7', '29', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-15 17:53:07+0000', 09c8476e-8579-5e92-9932-a82f9d94e38d, 12, 'view_product', 29, 'Samsung Galaxy Z Flip7', '29', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-15 17:53:07+0000', 09c8476e-8579-5e92-9932-a82f9d94e38d, 12, 'view_product', 29, 'Samsung Galaxy Z Flip7', '29', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-15 17:53:07+0000', 09c8476e-8579-5e92-9932-a82f9d94e38d, 12, 'view_product', 29, 'Samsung Galaxy Z Flip7', '29', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-17 07:52:40+0000', 35469ecc-737c-566c-a229-8b410bda42f7, 12, 'view_product', 28, 'Samsung Galaxy A56', '28', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-17 07:52:40+0000', 35469ecc-737c-566c-a229-8b410bda42f7, 12, 'view_product', 28, 'Samsung Galaxy A56', '28', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-17 07:52:40+0000', 35469ecc-737c-566c-a229-8b410bda42f7, 12, 'view_product', 28, 'Samsung Galaxy A56', '28', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:12', 202610, '2026-10-17 19:21:40+0000', 111850f4-cc50-5fb6-a8a8-85f4f19c4bdd, 12, 'search', 'samsung', 10, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:12', 202610, '2026-10-17 19:21:40+0000', 111850f4-cc50-5fb6-a8a8-85f4f19c4bdd, 12, 'search', 'samsung', 10, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:12', 202610, '2026-10-17 19:21:40+0000', 111850f4-cc50-5fb6-a8a8-85f4f19c4bdd, 12, 'search', 'samsung', 10, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:12', 202610, '2026-10-18 17:27:44+0000', 75f75c91-13bd-5741-a99a-c1b85d589f9e, 12, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:12', 202610, '2026-10-18 17:27:44+0000', 75f75c91-13bd-5741-a99a-c1b85d589f9e, 12, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-31 20:45:04+0000', 33bcbb4c-460c-5482-9a4d-89c540b49fc6, 12, 'view_product', 31, 'Samsung Galaxy S25 Ultra', '31', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-31 20:45:04+0000', 33bcbb4c-460c-5482-9a4d-89c540b49fc6, 12, 'view_product', 31, 'Samsung Galaxy S25 Ultra', '31', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202610, '2026-10-31 20:45:04+0000', 33bcbb4c-460c-5482-9a4d-89c540b49fc6, 12, 'view_product', 31, 'Samsung Galaxy S25 Ultra', '31', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202611, '2026-11-01 01:43:29+0000', 7ff85667-eb85-54eb-9f7b-2e006418b066, 12, 'view_product', 31, 'Samsung Galaxy S25 Ultra', '31', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202611, '2026-11-01 01:43:29+0000', 7ff85667-eb85-54eb-9f7b-2e006418b066, 12, 'view_product', 31, 'Samsung Galaxy S25 Ultra', '31', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202611, '2026-11-01 01:43:29+0000', 7ff85667-eb85-54eb-9f7b-2e006418b066, 12, 'view_product', 31, 'Samsung Galaxy S25 Ultra', '31', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:12', 202611, '2026-11-01 01:48:29+0000', f515b056-20da-55a0-800e-b0f01a239fa5, 12, 'comment_create', 31, 'Samsung Galaxy S25 Ultra', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:12', 202611, '2026-11-01 01:48:29+0000', f515b056-20da-55a0-800e-b0f01a239fa5, 12, 'comment_create', 31, 'Samsung Galaxy S25 Ultra', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:12', 202611, '2026-11-01 01:59:29+0000', 51bf3d09-5b63-5df9-b2d3-2d2a2bfac9f9, 12, 'cart_add', 31, 'Samsung Galaxy S25 Ultra', 1, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:12', 202611, '2026-11-01 01:59:29+0000', 51bf3d09-5b63-5df9-b2d3-2d2a2bfac9f9, 12, 'cart_add', 31, 'Samsung Galaxy S25 Ultra', 1, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:12', 202611, '2026-11-02 03:43:29+0000', c6389df0-9743-504c-82bf-b35706546999, 12, 'checkout_completed', '1020', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:12', 202611, '2026-11-02 03:43:29+0000', c6389df0-9743-504c-82bf-b35706546999, 12, 'checkout_completed', '1020', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:12', 202611, '2026-11-04 03:43:29+0000', d1c63e7f-6958-5e91-a4c2-cb45e3e3a48a, 12, 'review_create', 31, 'Samsung Galaxy S25 Ultra', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:12', 202611, '2026-11-04 03:43:29+0000', d1c63e7f-6958-5e91-a4c2-cb45e3e3a48a, 12, 'review_create', 31, 'Samsung Galaxy S25 Ultra', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202611, '2026-11-06 14:08:43+0000', dc02e393-62b6-54db-a20f-ba0c435e79ab, 12, 'view_product', 45, 'Lenovo Legion Pro 7', '45', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202611, '2026-11-06 14:08:43+0000', dc02e393-62b6-54db-a20f-ba0c435e79ab, 12, 'view_product', 45, 'Lenovo Legion Pro 7', '45', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:12', 202611, '2026-11-06 14:08:43+0000', dc02e393-62b6-54db-a20f-ba0c435e79ab, 12, 'view_product', 45, 'Lenovo Legion Pro 7', '45', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:12', 202611, '2026-11-07 12:20:32+0000', 538692fe-48eb-588a-91b7-95aa33593b28, 12, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:12', 202611, '2026-11-07 12:20:32+0000', 538692fe-48eb-588a-91b7-95aa33593b28, 12, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-01 04:03:32+0000', 9d23a468-f386-588d-9cf9-e74e6e9852c4, 13, 'view_product', 62, 'Xiaomi Pad 7 Pro', '62', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-01 04:03:32+0000', 9d23a468-f386-588d-9cf9-e74e6e9852c4, 13, 'view_product', 62, 'Xiaomi Pad 7 Pro', '62', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-01 04:03:32+0000', 9d23a468-f386-588d-9cf9-e74e6e9852c4, 13, 'view_product', 62, 'Xiaomi Pad 7 Pro', '62', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-03 02:11:25+0000', c1e0a4aa-a2d0-50bc-9289-19e08220bd49, 13, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-03 02:11:25+0000', c1e0a4aa-a2d0-50bc-9289-19e08220bd49, 13, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-03 02:11:25+0000', c1e0a4aa-a2d0-50bc-9289-19e08220bd49, 13, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-04 09:08:14+0000', 01d784ba-c835-5c23-998d-94d85aaa6376, 13, 'view_product', 61, 'Lenovo Tab Plus', '61', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-04 09:08:14+0000', 01d784ba-c835-5c23-998d-94d85aaa6376, 13, 'view_product', 61, 'Lenovo Tab Plus', '61', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-04 09:08:14+0000', 01d784ba-c835-5c23-998d-94d85aaa6376, 13, 'view_product', 61, 'Lenovo Tab Plus', '61', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:13', 202609, '2026-09-04 09:13:14+0000', 958d2f61-6525-5f25-b0d7-7346098fb439, 13, 'comment_create', 61, 'Lenovo Tab Plus', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:13', 202609, '2026-09-04 09:13:14+0000', 958d2f61-6525-5f25-b0d7-7346098fb439, 13, 'comment_create', 61, 'Lenovo Tab Plus', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:13', 202609, '2026-09-04 09:34:14+0000', 4f7f33a3-aed1-5a68-8c88-e0dfaed07075, 13, 'cart_add', 61, 'Lenovo Tab Plus', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:13', 202609, '2026-09-04 09:34:14+0000', 4f7f33a3-aed1-5a68-8c88-e0dfaed07075, 13, 'cart_add', 61, 'Lenovo Tab Plus', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:13', 202609, '2026-09-05 12:08:14+0000', 75bd8cd6-465a-5306-9f7a-1331087047a1, 13, 'checkout_completed', '1023', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:13', 202609, '2026-09-05 12:08:14+0000', 75bd8cd6-465a-5306-9f7a-1331087047a1, 13, 'checkout_completed', '1023', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:13', 202609, '2026-09-08 12:08:14+0000', 54030583-4031-5f90-b963-9451b4b8c2f0, 13, 'review_create', 61, 'Lenovo Tab Plus', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:13', 202609, '2026-09-08 12:08:14+0000', 54030583-4031-5f90-b963-9451b4b8c2f0, 13, 'review_create', 61, 'Lenovo Tab Plus', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:13', 202609, '2026-09-10 07:41:03+0000', 8a75fb66-e3d4-5ad3-949b-75548673696b, 13, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:13', 202609, '2026-09-10 07:41:03+0000', 8a75fb66-e3d4-5ad3-949b-75548673696b, 13, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202609, '2026-09-11 11:16:59+0000', f9146a97-f1cf-5269-babc-637ee5877681, 13, 'search', 'sony xm6', 7, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202609, '2026-09-11 11:16:59+0000', f9146a97-f1cf-5269-babc-637ee5877681, 13, 'search', 'sony xm6', 7, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202609, '2026-09-11 11:16:59+0000', f9146a97-f1cf-5269-babc-637ee5877681, 13, 'search', 'sony xm6', 7, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-13 19:53:47+0000', 659175c8-cc65-5ddb-a193-08b823230da9, 13, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-13 19:53:47+0000', 659175c8-cc65-5ddb-a193-08b823230da9, 13, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-13 19:53:47+0000', 659175c8-cc65-5ddb-a193-08b823230da9, 13, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-16 20:29:23+0000', d75a0a18-68f2-5ac1-98e7-e9c9c8cb044a, 13, 'view_product', 60, 'Lenovo Tab 4G', '60', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-16 20:29:23+0000', d75a0a18-68f2-5ac1-98e7-e9c9c8cb044a, 13, 'view_product', 60, 'Lenovo Tab 4G', '60', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-16 20:29:23+0000', d75a0a18-68f2-5ac1-98e7-e9c9c8cb044a, 13, 'view_product', 60, 'Lenovo Tab 4G', '60', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:13', 202609, '2026-09-16 20:57:23+0000', 38eba3a4-a4e7-520c-9393-cb5f1bd63bb1, 13, 'cart_add', 60, 'Lenovo Tab 4G', 1, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:13', 202609, '2026-09-16 20:57:23+0000', 38eba3a4-a4e7-520c-9393-cb5f1bd63bb1, 13, 'cart_add', 60, 'Lenovo Tab 4G', 1, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:13', 202609, '2026-09-16 22:29:23+0000', c5dad507-f65a-5c65-9279-25cd6f82d840, 13, 'checkout_completed', '1022', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:13', 202609, '2026-09-16 22:29:23+0000', c5dad507-f65a-5c65-9279-25cd6f82d840, 13, 'checkout_completed', '1022', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:13', 202609, '2026-09-21 22:29:23+0000', ef0d5978-b0fd-50a2-b0fe-c79a42352ddf, 13, 'review_create', 60, 'Lenovo Tab 4G', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:13', 202609, '2026-09-21 22:29:23+0000', ef0d5978-b0fd-50a2-b0fe-c79a42352ddf, 13, 'review_create', 60, 'Lenovo Tab 4G', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-23 03:40:31+0000', e3b5aaf5-df33-500a-b2db-ff5dc1bdd219, 13, 'view_product', 22, 'iPhone 17 Pro Max', '22', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-23 03:40:31+0000', e3b5aaf5-df33-500a-b2db-ff5dc1bdd219, 13, 'view_product', 22, 'iPhone 17 Pro Max', '22', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-23 03:40:31+0000', e3b5aaf5-df33-500a-b2db-ff5dc1bdd219, 13, 'view_product', 22, 'iPhone 17 Pro Max', '22', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-26 23:03:31+0000', d8514a45-a322-550d-9d54-1e8e0c68a072, 13, 'view_product', 41, 'Dell Inspiron 16', '41', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-26 23:03:31+0000', d8514a45-a322-550d-9d54-1e8e0c68a072, 13, 'view_product', 41, 'Dell Inspiron 16', '41', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-26 23:03:31+0000', d8514a45-a322-550d-9d54-1e8e0c68a072, 13, 'view_product', 41, 'Dell Inspiron 16', '41', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:13', 202609, '2026-09-26 23:08:31+0000', 40fbd02b-b8d6-51f4-b2d1-36b556344e7d, 13, 'comment_create', 41, 'Dell Inspiron 16', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:13', 202609, '2026-09-26 23:08:31+0000', 40fbd02b-b8d6-51f4-b2d1-36b556344e7d, 13, 'comment_create', 41, 'Dell Inspiron 16', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:13', 202609, '2026-09-26 23:09:31+0000', 5fc9eba9-3905-5e61-866e-51002e386cc3, 13, 'cart_add', 41, 'Dell Inspiron 16', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:13', 202609, '2026-09-26 23:09:31+0000', 5fc9eba9-3905-5e61-866e-51002e386cc3, 13, 'cart_add', 41, 'Dell Inspiron 16', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:13', 202609, '2026-09-27 17:03:31+0000', 47839fa2-2222-5289-9c57-c7d1fb12d31f, 13, 'checkout_completed', '1024', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:13', 202609, '2026-09-27 17:03:31+0000', 47839fa2-2222-5289-9c57-c7d1fb12d31f, 13, 'checkout_completed', '1024', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-30 01:43:12+0000', 0ee40b16-be27-5386-bc41-e5b86152b089, 13, 'view_product', 22, 'iPhone 17 Pro Max', '22', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-30 01:43:12+0000', 0ee40b16-be27-5386-bc41-e5b86152b089, 13, 'view_product', 22, 'iPhone 17 Pro Max', '22', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202609, '2026-09-30 01:43:12+0000', 0ee40b16-be27-5386-bc41-e5b86152b089, 13, 'view_product', 22, 'iPhone 17 Pro Max', '22', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:13', 202609, '2026-09-30 01:46:12+0000', 740f7c61-13c7-5570-943e-2e0b5ba2e505, 13, 'cart_add', 22, 'iPhone 17 Pro Max', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:13', 202609, '2026-09-30 01:46:12+0000', 740f7c61-13c7-5570-943e-2e0b5ba2e505, 13, 'cart_add', 22, 'iPhone 17 Pro Max', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:13', 202610, '2026-10-01 10:43:12+0000', 5831f074-d018-5155-913c-238f9947c73e, 13, 'checkout_completed', '1025', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:13', 202610, '2026-10-01 10:43:12+0000', 5831f074-d018-5155-913c-238f9947c73e, 13, 'checkout_completed', '1025', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202610, '2026-10-01 13:59:59+0000', 9f0204d7-5ece-5247-8cd5-560b796497fc, 13, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202610, '2026-10-01 13:59:59+0000', 9f0204d7-5ece-5247-8cd5-560b796497fc, 13, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202610, '2026-10-01 13:59:59+0000', 9f0204d7-5ece-5247-8cd5-560b796497fc, 13, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:13', 202610, '2026-10-01 14:04:59+0000', 10fe9cc3-1d3e-56d9-b367-f4038e6d239a, 13, 'comment_create', 67, 'Tai nghe Sony WH-1000XM6', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:13', 202610, '2026-10-01 14:04:59+0000', 10fe9cc3-1d3e-56d9-b367-f4038e6d239a, 13, 'comment_create', 67, 'Tai nghe Sony WH-1000XM6', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202610, '2026-10-03 16:01:33+0000', ee77de2b-f8b7-5d39-b01a-41deedc048e1, 13, 'search', 'ipad', 7, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202610, '2026-10-03 16:01:33+0000', ee77de2b-f8b7-5d39-b01a-41deedc048e1, 13, 'search', 'ipad', 7, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202610, '2026-10-03 16:01:33+0000', ee77de2b-f8b7-5d39-b01a-41deedc048e1, 13, 'search', 'ipad', 7, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:13', 202610, '2026-10-03 17:03:31+0000', b33036b1-f4e5-5e03-a2e2-bc0116e0c6bd, 13, 'review_create', 41, 'Dell Inspiron 16', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:13', 202610, '2026-10-03 17:03:31+0000', b33036b1-f4e5-5e03-a2e2-bc0116e0c6bd, 13, 'review_create', 41, 'Dell Inspiron 16', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:13', 202610, '2026-10-04 10:43:12+0000', c48642ba-ed24-5049-8052-120d94da96cd, 13, 'review_create', 22, 'iPhone 17 Pro Max', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:13', 202610, '2026-10-04 10:43:12+0000', c48642ba-ed24-5049-8052-120d94da96cd, 13, 'review_create', 22, 'iPhone 17 Pro Max', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202610, '2026-10-13 21:09:08+0000', 4b30484a-a6e5-578f-b652-d7f6a461760b, 13, 'view_product', 27, 'OPPO Reno12 Pro', '27', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202610, '2026-10-13 21:09:08+0000', 4b30484a-a6e5-578f-b652-d7f6a461760b, 13, 'view_product', 27, 'OPPO Reno12 Pro', '27', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202610, '2026-10-13 21:09:08+0000', 4b30484a-a6e5-578f-b652-d7f6a461760b, 13, 'view_product', 27, 'OPPO Reno12 Pro', '27', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:13', 202610, '2026-10-18 10:39:59+0000', f035693d-561e-5e01-bd05-936982b344da, 13, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:13', 202610, '2026-10-18 10:39:59+0000', f035693d-561e-5e01-bd05-936982b344da, 13, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202610, '2026-10-19 10:48:09+0000', 1dd6aa1d-aaa3-51fc-83ad-b68262512d07, 13, 'search', 'máy tính bảng', 12, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202610, '2026-10-19 10:48:09+0000', 1dd6aa1d-aaa3-51fc-83ad-b68262512d07, 13, 'search', 'máy tính bảng', 12, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202610, '2026-10-19 10:48:09+0000', 1dd6aa1d-aaa3-51fc-83ad-b68262512d07, 13, 'search', 'máy tính bảng', 12, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202610, '2026-10-19 12:21:03+0000', bd37bf0a-06d1-5086-b716-fa9588618353, 13, 'search', 'tab s11', 9, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202610, '2026-10-19 12:21:03+0000', bd37bf0a-06d1-5086-b716-fa9588618353, 13, 'search', 'tab s11', 9, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202610, '2026-10-19 12:21:03+0000', bd37bf0a-06d1-5086-b716-fa9588618353, 13, 'search', 'tab s11', 9, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202610, '2026-10-25 07:30:12+0000', a16e37f7-369a-54c0-8406-f0312794fe14, 13, 'view_product', 52, 'iPad Air 6', '52', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202610, '2026-10-25 07:30:12+0000', a16e37f7-369a-54c0-8406-f0312794fe14, 13, 'view_product', 52, 'iPad Air 6', '52', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:13', 202610, '2026-10-25 07:30:12+0000', a16e37f7-369a-54c0-8406-f0312794fe14, 13, 'view_product', 52, 'iPad Air 6', '52', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:13', 202610, '2026-10-25 07:59:12+0000', d5ee45f3-4131-506a-9598-acd27dd94036, 13, 'cart_add', 52, 'iPad Air 6', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:13', 202610, '2026-10-25 07:59:12+0000', d5ee45f3-4131-506a-9598-acd27dd94036, 13, 'cart_add', 52, 'iPad Air 6', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:13', 202610, '2026-10-26 10:30:12+0000', bfd80c8b-2fed-5818-a6e3-18f3c345cf25, 13, 'checkout_completed', '1021', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:13', 202610, '2026-10-26 10:30:12+0000', bfd80c8b-2fed-5818-a6e3-18f3c345cf25, 13, 'checkout_completed', '1021', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202610, '2026-10-27 20:09:09+0000', 8f4f5ae3-328b-5b05-8658-54adc9f9c702, 13, 'search', 'máy tính bảng', 2, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202610, '2026-10-27 20:09:09+0000', 8f4f5ae3-328b-5b05-8658-54adc9f9c702, 13, 'search', 'máy tính bảng', 2, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202610, '2026-10-27 20:09:09+0000', 8f4f5ae3-328b-5b05-8658-54adc9f9c702, 13, 'search', 'máy tính bảng', 2, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202610, '2026-10-29 01:46:38+0000', 2e341ebc-59fd-532d-8376-4c953cba1e01, 13, 'search', 'sony xm6', 6, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202610, '2026-10-29 01:46:38+0000', 2e341ebc-59fd-532d-8376-4c953cba1e01, 13, 'search', 'sony xm6', 6, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:13', 202610, '2026-10-29 01:46:38+0000', 2e341ebc-59fd-532d-8376-4c953cba1e01, 13, 'search', 'sony xm6', 6, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:13', 202610, '2026-10-29 10:30:12+0000', a5f3b03d-eaf7-5d48-a57a-627880f58889, 13, 'review_create', 52, 'iPad Air 6', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:13', 202610, '2026-10-29 10:30:12+0000', a5f3b03d-eaf7-5d48-a57a-627880f58889, 13, 'review_create', 52, 'iPad Air 6', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:4', 202609, '2026-09-04 06:50:11+0000', e2066356-75bc-5a5c-99c9-1d1954970ece, 4, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:4', 202609, '2026-09-04 06:50:11+0000', e2066356-75bc-5a5c-99c9-1d1954970ece, 4, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-05 02:04:06+0000', 1b3ed5e1-8a51-51f9-818f-22e3f41904db, 4, 'view_product', 27, 'OPPO Reno12 Pro', '27', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-05 02:04:06+0000', 1b3ed5e1-8a51-51f9-818f-22e3f41904db, 4, 'view_product', 27, 'OPPO Reno12 Pro', '27', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-05 02:04:06+0000', 1b3ed5e1-8a51-51f9-818f-22e3f41904db, 4, 'view_product', 27, 'OPPO Reno12 Pro', '27', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:4', 202609, '2026-09-05 02:30:06+0000', 7c1edb3d-2c16-53f0-876e-2c2aff364028, 4, 'cart_add', 27, 'OPPO Reno12 Pro', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:4', 202609, '2026-09-05 02:30:06+0000', 7c1edb3d-2c16-53f0-876e-2c2aff364028, 4, 'cart_add', 27, 'OPPO Reno12 Pro', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:4', 202609, '2026-09-05 18:04:06+0000', b6f45d28-01cc-5619-bb71-ec6a4054ac68, 4, 'checkout_completed', '1004', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:4', 202609, '2026-09-05 18:04:06+0000', b6f45d28-01cc-5619-bb71-ec6a4054ac68, 4, 'checkout_completed', '1004', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-09 22:54:28+0000', 64cc614a-00bf-5522-9945-83cb8fe11463, 4, 'view_product', 32, 'Xiaomi 15', '32', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-09 22:54:28+0000', 64cc614a-00bf-5522-9945-83cb8fe11463, 4, 'view_product', 32, 'Xiaomi 15', '32', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-09 22:54:28+0000', 64cc614a-00bf-5522-9945-83cb8fe11463, 4, 'view_product', 32, 'Xiaomi 15', '32', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:4', 202609, '2026-09-09 23:09:28+0000', fddadeb4-9ed0-54f4-b0b6-1132316455a1, 4, 'cart_add', 32, 'Xiaomi 15', 1, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:4', 202609, '2026-09-09 23:09:28+0000', fddadeb4-9ed0-54f4-b0b6-1132316455a1, 4, 'cart_add', 32, 'Xiaomi 15', 1, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:4', 202609, '2026-09-10 18:04:06+0000', 5abfc765-d22d-50fb-953b-2e59a3942450, 4, 'review_create', 27, 'OPPO Reno12 Pro', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:4', 202609, '2026-09-10 18:04:06+0000', 5abfc765-d22d-50fb-953b-2e59a3942450, 4, 'review_create', 27, 'OPPO Reno12 Pro', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:4', 202609, '2026-09-11 04:54:28+0000', 53d28457-6a87-5e3d-a5c7-a1fe5ba5fdd8, 4, 'checkout_completed', '1003', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:4', 202609, '2026-09-11 04:54:28+0000', 53d28457-6a87-5e3d-a5c7-a1fe5ba5fdd8, 4, 'checkout_completed', '1003', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:4', 202609, '2026-09-13 13:58:49+0000', a29ebc0c-d02f-50bf-9ce0-0379c43bb137, 4, 'search', 'sony xm6', 9, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:4', 202609, '2026-09-13 13:58:49+0000', a29ebc0c-d02f-50bf-9ce0-0379c43bb137, 4, 'search', 'sony xm6', 9, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:4', 202609, '2026-09-13 13:58:49+0000', a29ebc0c-d02f-50bf-9ce0-0379c43bb137, 4, 'search', 'sony xm6', 9, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-13 18:01:37+0000', 45ba9d52-0e14-5c04-af4a-3f0244308084, 4, 'view_product', 26, 'OPPO Find X8 Pro', '26', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-13 18:01:37+0000', 45ba9d52-0e14-5c04-af4a-3f0244308084, 4, 'view_product', 26, 'OPPO Find X8 Pro', '26', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-13 18:01:37+0000', 45ba9d52-0e14-5c04-af4a-3f0244308084, 4, 'view_product', 26, 'OPPO Find X8 Pro', '26', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-14 15:16:42+0000', 5ce7ac25-8b76-52af-98c4-de7ecdffa8c2, 4, 'view_product', 21, 'iPhone 17 Pro', '21', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-14 15:16:42+0000', 5ce7ac25-8b76-52af-98c4-de7ecdffa8c2, 4, 'view_product', 21, 'iPhone 17 Pro', '21', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-14 15:16:42+0000', 5ce7ac25-8b76-52af-98c4-de7ecdffa8c2, 4, 'view_product', 21, 'iPhone 17 Pro', '21', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:4', 202609, '2026-09-14 15:18:42+0000', 6a74c92e-05e2-5be7-a3c8-d4b842e85523, 4, 'cart_add', 21, 'iPhone 17 Pro', 1, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:4', 202609, '2026-09-14 15:18:42+0000', 6a74c92e-05e2-5be7-a3c8-d4b842e85523, 4, 'cart_add', 21, 'iPhone 17 Pro', 1, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:4', 202609, '2026-09-14 15:21:42+0000', 0aed18a7-d860-5ca0-a296-6558800840df, 4, 'comment_create', 21, 'iPhone 17 Pro', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:4', 202609, '2026-09-14 15:21:42+0000', 0aed18a7-d860-5ca0-a296-6558800840df, 4, 'comment_create', 21, 'iPhone 17 Pro', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:4', 202609, '2026-09-15 23:16:42+0000', a1dbd686-5e4d-58ab-b1c6-c50d3ca45639, 4, 'checkout_completed', '1005', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:4', 202609, '2026-09-15 23:16:42+0000', a1dbd686-5e4d-58ab-b1c6-c50d3ca45639, 4, 'checkout_completed', '1005', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:4', 202609, '2026-09-16 04:54:28+0000', 5cfd82d8-49f7-50b4-b0ad-3e9954e42da8, 4, 'review_create', 32, 'Xiaomi 15', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:4', 202609, '2026-09-16 04:54:28+0000', 5cfd82d8-49f7-50b4-b0ad-3e9954e42da8, 4, 'review_create', 32, 'Xiaomi 15', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:4', 202609, '2026-09-20 23:16:42+0000', ee479053-3496-5a73-b5b0-538031385fe8, 4, 'review_create', 21, 'iPhone 17 Pro', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:4', 202609, '2026-09-20 23:16:42+0000', ee479053-3496-5a73-b5b0-538031385fe8, 4, 'review_create', 21, 'iPhone 17 Pro', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:4', 202609, '2026-09-21 00:29:06+0000', f397e340-ed25-500a-8521-b88aae53c6da, 4, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:4', 202609, '2026-09-21 00:29:06+0000', f397e340-ed25-500a-8521-b88aae53c6da, 4, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-21 11:40:26+0000', 9608685f-5ec8-515f-97f8-7b834c30865b, 4, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-21 11:40:26+0000', 9608685f-5ec8-515f-97f8-7b834c30865b, 4, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-21 11:40:26+0000', 9608685f-5ec8-515f-97f8-7b834c30865b, 4, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-21 12:59:38+0000', 13e3968c-9699-5ac5-931a-4b3cd718c2ca, 4, 'view_product', 20, 'iPhone 17', '20', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-21 12:59:38+0000', 13e3968c-9699-5ac5-931a-4b3cd718c2ca, 4, 'view_product', 20, 'iPhone 17', '20', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-21 12:59:38+0000', 13e3968c-9699-5ac5-931a-4b3cd718c2ca, 4, 'view_product', 20, 'iPhone 17', '20', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:4', 202609, '2026-09-21 13:16:38+0000', b8f6c915-4edf-591c-8ddd-cb08873da5da, 4, 'cart_add', 20, 'iPhone 17', 1, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:4', 202609, '2026-09-21 13:16:38+0000', b8f6c915-4edf-591c-8ddd-cb08873da5da, 4, 'cart_add', 20, 'iPhone 17', 1, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:4', 202609, '2026-09-23 08:59:38+0000', a59e19a2-9e97-5c41-ba7a-f03a92a14e54, 4, 'checkout_completed', '1001', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:4', 202609, '2026-09-23 08:59:38+0000', a59e19a2-9e97-5c41-ba7a-f03a92a14e54, 4, 'checkout_completed', '1001', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-25 19:29:16+0000', da1c14a7-6623-548b-be41-34be05d2c43c, 4, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-25 19:29:16+0000', da1c14a7-6623-548b-be41-34be05d2c43c, 4, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202609, '2026-09-25 19:29:16+0000', da1c14a7-6623-548b-be41-34be05d2c43c, 4, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:4', 202609, '2026-09-27 08:59:38+0000', 88db0ba7-300c-50cf-8480-be5a259f8394, 4, 'review_create', 20, 'iPhone 17', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:4', 202609, '2026-09-27 08:59:38+0000', 88db0ba7-300c-50cf-8480-be5a259f8394, 4, 'review_create', 20, 'iPhone 17', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:4', 202609, '2026-09-30 05:43:31+0000', a28b272a-1063-5c7f-b44a-b13c5468b190, 4, 'search', 'điện thoại gập', 5, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:4', 202609, '2026-09-30 05:43:31+0000', a28b272a-1063-5c7f-b44a-b13c5468b190, 4, 'search', 'điện thoại gập', 5, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:4', 202609, '2026-09-30 05:43:31+0000', a28b272a-1063-5c7f-b44a-b13c5468b190, 4, 'search', 'điện thoại gập', 5, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202610, '2026-10-02 19:29:48+0000', ab19b94b-4bb9-5117-9683-2ba32780c089, 4, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202610, '2026-10-02 19:29:48+0000', ab19b94b-4bb9-5117-9683-2ba32780c089, 4, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202610, '2026-10-02 19:29:48+0000', ab19b94b-4bb9-5117-9683-2ba32780c089, 4, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:4', 202610, '2026-10-05 00:36:10+0000', c34792c1-2da4-5e4c-b4fa-18c40dcdd907, 4, 'search', 'samsung', 7, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:4', 202610, '2026-10-05 00:36:10+0000', c34792c1-2da4-5e4c-b4fa-18c40dcdd907, 4, 'search', 'samsung', 7, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:4', 202610, '2026-10-05 00:36:10+0000', c34792c1-2da4-5e4c-b4fa-18c40dcdd907, 4, 'search', 'samsung', 7, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202610, '2026-10-05 17:56:47+0000', 734bbc6f-021a-5daa-b184-620d71fd91d7, 4, 'view_product', 34, 'Xiaomi Redmi 15', '34', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202610, '2026-10-05 17:56:47+0000', 734bbc6f-021a-5daa-b184-620d71fd91d7, 4, 'view_product', 34, 'Xiaomi Redmi 15', '34', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202610, '2026-10-05 17:56:47+0000', 734bbc6f-021a-5daa-b184-620d71fd91d7, 4, 'view_product', 34, 'Xiaomi Redmi 15', '34', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:4', 202610, '2026-10-15 22:58:29+0000', 8659454f-3491-519e-a51d-e0402a13b041, 4, 'search', 'điện thoại gập', 6, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:4', 202610, '2026-10-15 22:58:29+0000', 8659454f-3491-519e-a51d-e0402a13b041, 4, 'search', 'điện thoại gập', 6, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:4', 202610, '2026-10-15 22:58:29+0000', 8659454f-3491-519e-a51d-e0402a13b041, 4, 'search', 'điện thoại gập', 6, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202610, '2026-10-16 05:55:56+0000', 473fce35-7416-57df-97eb-9abcb5ca1b0f, 4, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202610, '2026-10-16 05:55:56+0000', 473fce35-7416-57df-97eb-9abcb5ca1b0f, 4, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202610, '2026-10-16 05:55:56+0000', 473fce35-7416-57df-97eb-9abcb5ca1b0f, 4, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202610, '2026-10-23 06:57:53+0000', ec33ece6-3cac-525a-991a-674c3aba6221, 4, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202610, '2026-10-23 06:57:53+0000', ec33ece6-3cac-525a-991a-674c3aba6221, 4, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202610, '2026-10-23 06:57:53+0000', ec33ece6-3cac-525a-991a-674c3aba6221, 4, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:4', 202610, '2026-10-23 07:02:53+0000', 6c6b4d6b-d9d0-5ea7-9a73-8c2fb4783ed9, 4, 'comment_create', 67, 'Tai nghe Sony WH-1000XM6', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:4', 202610, '2026-10-23 07:02:53+0000', 6c6b4d6b-d9d0-5ea7-9a73-8c2fb4783ed9, 4, 'comment_create', 67, 'Tai nghe Sony WH-1000XM6', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202611, '2026-11-06 00:01:58+0000', 6504bf2e-73e7-56a7-8b14-7a65a3f833d7, 4, 'view_product', 30, 'Samsung Galaxy Z Fold7', '30', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202611, '2026-11-06 00:01:58+0000', 6504bf2e-73e7-56a7-8b14-7a65a3f833d7, 4, 'view_product', 30, 'Samsung Galaxy Z Fold7', '30', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:4', 202611, '2026-11-06 00:01:58+0000', 6504bf2e-73e7-56a7-8b14-7a65a3f833d7, 4, 'view_product', 30, 'Samsung Galaxy Z Fold7', '30', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:4', 202611, '2026-11-06 00:21:58+0000', 154f23fb-dec9-5510-9e98-586eabcdb7c5, 4, 'cart_add', 30, 'Samsung Galaxy Z Fold7', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:4', 202611, '2026-11-06 00:21:58+0000', 154f23fb-dec9-5510-9e98-586eabcdb7c5, 4, 'cart_add', 30, 'Samsung Galaxy Z Fold7', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:4', 202611, '2026-11-06 19:01:58+0000', 51d55cd6-d57a-5892-aea2-e835bf2e28e1, 4, 'checkout_completed', '1002', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:4', 202611, '2026-11-06 19:01:58+0000', 51d55cd6-d57a-5892-aea2-e835bf2e28e1, 4, 'checkout_completed', '1002', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202609, '2026-09-02 17:56:21+0000', 5ae542da-7aa6-5999-8364-9081fe0a714d, 5, 'search', 'anker', 7, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202609, '2026-09-02 17:56:21+0000', 5ae542da-7aa6-5999-8364-9081fe0a714d, 5, 'search', 'anker', 7, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202609, '2026-09-02 17:56:21+0000', 5ae542da-7aa6-5999-8364-9081fe0a714d, 5, 'search', 'anker', 7, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-03 07:30:19+0000', b8ced4ff-07ee-5d2f-b14b-50b255ba03a4, 5, 'view_product', 47, 'Lenovo ThinkPad X1', '47', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-03 07:30:19+0000', b8ced4ff-07ee-5d2f-b14b-50b255ba03a4, 5, 'view_product', 47, 'Lenovo ThinkPad X1', '47', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-03 07:30:19+0000', b8ced4ff-07ee-5d2f-b14b-50b255ba03a4, 5, 'view_product', 47, 'Lenovo ThinkPad X1', '47', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-03 13:07:59+0000', 39d3d0ea-0ec8-5c08-86c4-beefa44c28c8, 5, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-03 13:07:59+0000', 39d3d0ea-0ec8-5c08-86c4-beefa44c28c8, 5, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-03 13:07:59+0000', 39d3d0ea-0ec8-5c08-86c4-beefa44c28c8, 5, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202609, '2026-09-03 16:56:23+0000', 6b450afb-e607-52e6-850b-444da5b21f9e, 5, 'search', 'sạc dự phòng', 4, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202609, '2026-09-03 16:56:23+0000', 6b450afb-e607-52e6-850b-444da5b21f9e, 5, 'search', 'sạc dự phòng', 4, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202609, '2026-09-03 16:56:23+0000', 6b450afb-e607-52e6-850b-444da5b21f9e, 5, 'search', 'sạc dự phòng', 4, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-10 11:50:10+0000', 5ca751b2-70cc-5caf-bfd5-a89ea8053fe6, 5, 'view_product', 23, 'iPhone Air', '23', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-10 11:50:10+0000', 5ca751b2-70cc-5caf-bfd5-a89ea8053fe6, 5, 'view_product', 23, 'iPhone Air', '23', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-10 11:50:10+0000', 5ca751b2-70cc-5caf-bfd5-a89ea8053fe6, 5, 'view_product', 23, 'iPhone Air', '23', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:5', 202609, '2026-09-10 11:55:10+0000', bf0e4c08-a262-5e47-a10f-c613c34dfb83, 5, 'cart_add', 23, 'iPhone Air', 1, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:5', 202609, '2026-09-10 11:55:10+0000', bf0e4c08-a262-5e47-a10f-c613c34dfb83, 5, 'cart_add', 23, 'iPhone Air', 1, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:5', 202609, '2026-09-11 20:50:10+0000', 0c7c97a8-d1d0-598f-a785-4a8d234272e0, 5, 'checkout_completed', '1006', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:5', 202609, '2026-09-11 20:50:10+0000', 0c7c97a8-d1d0-598f-a785-4a8d234272e0, 5, 'checkout_completed', '1006', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-16 00:05:17+0000', c0af8f45-a335-5023-b5e9-ecc5cd690e67, 5, 'view_product', 49, 'MacBook Air M2 2022', '49', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-16 00:05:17+0000', c0af8f45-a335-5023-b5e9-ecc5cd690e67, 5, 'view_product', 49, 'MacBook Air M2 2022', '49', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-16 00:05:17+0000', c0af8f45-a335-5023-b5e9-ecc5cd690e67, 5, 'view_product', 49, 'MacBook Air M2 2022', '49', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202609, '2026-09-16 10:36:14+0000', 68fa0bb5-6270-5ba8-a7b8-ab846ea70c7e, 5, 'search', 'laptop sinh viên', 10, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202609, '2026-09-16 10:36:14+0000', 68fa0bb5-6270-5ba8-a7b8-ab846ea70c7e, 5, 'search', 'laptop sinh viên', 10, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202609, '2026-09-16 10:36:14+0000', 68fa0bb5-6270-5ba8-a7b8-ab846ea70c7e, 5, 'search', 'laptop sinh viên', 10, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202609, '2026-09-16 13:57:19+0000', 8a653347-9898-5532-9b4c-c367b528adf3, 5, 'search', 'macbook', 11, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202609, '2026-09-16 13:57:19+0000', 8a653347-9898-5532-9b4c-c367b528adf3, 5, 'search', 'macbook', 11, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202609, '2026-09-16 13:57:19+0000', 8a653347-9898-5532-9b4c-c367b528adf3, 5, 'search', 'macbook', 11, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:5', 202609, '2026-09-17 20:50:10+0000', 98be5419-d426-5006-8142-43f08acbcb50, 5, 'review_create', 23, 'iPhone Air', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:5', 202609, '2026-09-17 20:50:10+0000', 98be5419-d426-5006-8142-43f08acbcb50, 5, 'review_create', 23, 'iPhone Air', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:5', 202609, '2026-09-22 22:37:05+0000', 3c9a4d2e-6d87-51ff-9cba-2ebec5d04f9b, 5, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:5', 202609, '2026-09-22 22:37:05+0000', 3c9a4d2e-6d87-51ff-9cba-2ebec5d04f9b, 5, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-24 21:50:19+0000', b570099a-0512-5f02-b92a-23d277e4c6b9, 5, 'view_product', 45, 'Lenovo Legion Pro 7', '45', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-24 21:50:19+0000', b570099a-0512-5f02-b92a-23d277e4c6b9, 5, 'view_product', 45, 'Lenovo Legion Pro 7', '45', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-24 21:50:19+0000', b570099a-0512-5f02-b92a-23d277e4c6b9, 5, 'view_product', 45, 'Lenovo Legion Pro 7', '45', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-30 13:06:18+0000', 6041a33c-4762-593d-a799-702b6c456790, 5, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-30 13:06:18+0000', 6041a33c-4762-593d-a799-702b6c456790, 5, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202609, '2026-09-30 13:06:18+0000', 6041a33c-4762-593d-a799-702b6c456790, 5, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:5', 202609, '2026-09-30 21:21:29+0000', 2005fc7a-7919-5f82-9906-4feb05fe778f, 5, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:5', 202609, '2026-09-30 21:21:29+0000', 2005fc7a-7919-5f82-9906-4feb05fe778f, 5, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:5', 202610, '2026-10-09 09:41:04+0000', 6de8e9df-f4bf-5303-9171-a4c07cf848b2, 5, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:5', 202610, '2026-10-09 09:41:04+0000', 6de8e9df-f4bf-5303-9171-a4c07cf848b2, 5, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202610, '2026-10-14 12:36:19+0000', fe390fa7-99cf-5470-9623-f8476e19d462, 5, 'search', 'anker', 9, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202610, '2026-10-14 12:36:19+0000', fe390fa7-99cf-5470-9623-f8476e19d462, 5, 'search', 'anker', 9, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202610, '2026-10-14 12:36:19+0000', fe390fa7-99cf-5470-9623-f8476e19d462, 5, 'search', 'anker', 9, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202610, '2026-10-22 00:31:20+0000', 96ad1b30-57fe-5d03-9b0a-ff0d3dbd73e0, 5, 'search', 'tai nghe', 9, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202610, '2026-10-22 00:31:20+0000', 96ad1b30-57fe-5d03-9b0a-ff0d3dbd73e0, 5, 'search', 'tai nghe', 9, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:5', 202610, '2026-10-22 00:31:20+0000', 96ad1b30-57fe-5d03-9b0a-ff0d3dbd73e0, 5, 'search', 'tai nghe', 9, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202610, '2026-10-22 02:18:24+0000', 7e13c112-9e60-5c4a-9fb1-32b9d3e7f87c, 5, 'view_product', 47, 'Lenovo ThinkPad X1', '47', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202610, '2026-10-22 02:18:24+0000', 7e13c112-9e60-5c4a-9fb1-32b9d3e7f87c, 5, 'view_product', 47, 'Lenovo ThinkPad X1', '47', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202610, '2026-10-22 02:18:24+0000', 7e13c112-9e60-5c4a-9fb1-32b9d3e7f87c, 5, 'view_product', 47, 'Lenovo ThinkPad X1', '47', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:5', 202610, '2026-10-22 02:23:24+0000', 8a72b8f1-dc99-5913-817e-aab9bb374618, 5, 'comment_create', 47, 'Lenovo ThinkPad X1', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:5', 202610, '2026-10-22 02:23:24+0000', 8a72b8f1-dc99-5913-817e-aab9bb374618, 5, 'comment_create', 47, 'Lenovo ThinkPad X1', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202610, '2026-10-27 20:48:21+0000', ac9024ee-6dde-5179-baa6-29072530ece1, 5, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202610, '2026-10-27 20:48:21+0000', ac9024ee-6dde-5179-baa6-29072530ece1, 5, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202610, '2026-10-27 20:48:21+0000', ac9024ee-6dde-5179-baa6-29072530ece1, 5, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:5', 202610, '2026-10-27 21:05:21+0000', 7ae8c3ad-8c4b-5474-8d0b-00920999a341, 5, 'cart_add', 66, 'Sạc dự phòng Anker 20K', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:5', 202610, '2026-10-27 21:05:21+0000', 7ae8c3ad-8c4b-5474-8d0b-00920999a341, 5, 'cart_add', 66, 'Sạc dự phòng Anker 20K', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202611, '2026-11-08 14:53:09+0000', 154c37ea-44b3-5a7e-a325-bbd4b3aef5ad, 5, 'view_product', 50, 'MacBook Air M4', '50', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202611, '2026-11-08 14:53:09+0000', 154c37ea-44b3-5a7e-a325-bbd4b3aef5ad, 5, 'view_product', 50, 'MacBook Air M4', '50', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:5', 202611, '2026-11-08 14:53:09+0000', 154c37ea-44b3-5a7e-a325-bbd4b3aef5ad, 5, 'view_product', 50, 'MacBook Air M4', '50', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202609, '2026-09-02 02:26:40+0000', b4080128-a960-52fd-a6d6-e4436450649e, 6, 'view_product', 22, 'iPhone 17 Pro Max', '22', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202609, '2026-09-02 02:26:40+0000', b4080128-a960-52fd-a6d6-e4436450649e, 6, 'view_product', 22, 'iPhone 17 Pro Max', '22', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202609, '2026-09-02 02:26:40+0000', b4080128-a960-52fd-a6d6-e4436450649e, 6, 'view_product', 22, 'iPhone 17 Pro Max', '22', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:6', 202609, '2026-09-02 11:11:24+0000', 72e066ab-66f1-5839-8279-3d5f4a900508, 6, 'search', 'oppo', 8, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:6', 202609, '2026-09-02 11:11:24+0000', 72e066ab-66f1-5839-8279-3d5f4a900508, 6, 'search', 'oppo', 8, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:6', 202609, '2026-09-02 11:11:24+0000', 72e066ab-66f1-5839-8279-3d5f4a900508, 6, 'search', 'oppo', 8, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202609, '2026-09-02 11:25:10+0000', 5428ddda-3e85-52b2-8bd1-3ddef263ba79, 6, 'view_product', 30, 'Samsung Galaxy Z Fold7', '30', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202609, '2026-09-02 11:25:10+0000', 5428ddda-3e85-52b2-8bd1-3ddef263ba79, 6, 'view_product', 30, 'Samsung Galaxy Z Fold7', '30', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202609, '2026-09-02 11:25:10+0000', 5428ddda-3e85-52b2-8bd1-3ddef263ba79, 6, 'view_product', 30, 'Samsung Galaxy Z Fold7', '30', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202609, '2026-09-03 07:56:58+0000', 3bf4d338-1721-5d29-9ae4-baf7aeae19d2, 6, 'view_product', 31, 'Samsung Galaxy S25 Ultra', '31', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202609, '2026-09-03 07:56:58+0000', 3bf4d338-1721-5d29-9ae4-baf7aeae19d2, 6, 'view_product', 31, 'Samsung Galaxy S25 Ultra', '31', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202609, '2026-09-03 07:56:58+0000', 3bf4d338-1721-5d29-9ae4-baf7aeae19d2, 6, 'view_product', 31, 'Samsung Galaxy S25 Ultra', '31', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:6', 202609, '2026-09-03 08:01:58+0000', 38871c87-2ea0-5e43-b4f9-5d581875dd1a, 6, 'comment_create', 31, 'Samsung Galaxy S25 Ultra', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:6', 202609, '2026-09-03 08:01:58+0000', 38871c87-2ea0-5e43-b4f9-5d581875dd1a, 6, 'comment_create', 31, 'Samsung Galaxy S25 Ultra', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:6', 202609, '2026-09-03 08:15:58+0000', 6033d7c7-fd39-5af4-93dc-f639beb5b933, 6, 'cart_add', 31, 'Samsung Galaxy S25 Ultra', 1, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:6', 202609, '2026-09-03 08:15:58+0000', 6033d7c7-fd39-5af4-93dc-f639beb5b933, 6, 'cart_add', 31, 'Samsung Galaxy S25 Ultra', 1, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:6', 202609, '2026-09-04 14:56:58+0000', fecfed67-07f1-5c60-a3ab-53dcbb728c8f, 6, 'checkout_completed', '1008', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:6', 202609, '2026-09-04 14:56:58+0000', fecfed67-07f1-5c60-a3ab-53dcbb728c8f, 6, 'checkout_completed', '1008', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:6', 202609, '2026-09-08 06:35:10+0000', 8f358c7d-d64e-5250-9cc0-a8224aa0b497, 6, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:6', 202609, '2026-09-08 06:35:10+0000', 8f358c7d-d64e-5250-9cc0-a8224aa0b497, 6, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:6', 202609, '2026-09-08 14:56:58+0000', 7e833ef5-8d0d-5045-8a34-51ba74c0ab23, 6, 'review_create', 31, 'Samsung Galaxy S25 Ultra', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:6', 202609, '2026-09-08 14:56:58+0000', 7e833ef5-8d0d-5045-8a34-51ba74c0ab23, 6, 'review_create', 31, 'Samsung Galaxy S25 Ultra', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:6', 202609, '2026-09-13 09:26:55+0000', 1e99dc3a-4647-5a5f-81cd-3319cab22b10, 6, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:6', 202609, '2026-09-13 09:26:55+0000', 1e99dc3a-4647-5a5f-81cd-3319cab22b10, 6, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:6', 202609, '2026-09-15 23:07:03+0000', 0cac1900-d963-59b1-b22d-c400d4e16806, 6, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:6', 202609, '2026-09-15 23:07:03+0000', 0cac1900-d963-59b1-b22d-c400d4e16806, 6, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202609, '2026-09-20 17:23:46+0000', 5e9961d0-3d64-59a7-935d-a3f44889af77, 6, 'view_product', 42, 'Dell Latitude 7350', '42', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202609, '2026-09-20 17:23:46+0000', 5e9961d0-3d64-59a7-935d-a3f44889af77, 6, 'view_product', 42, 'Dell Latitude 7350', '42', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202609, '2026-09-20 17:23:46+0000', 5e9961d0-3d64-59a7-935d-a3f44889af77, 6, 'view_product', 42, 'Dell Latitude 7350', '42', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:6', 202609, '2026-09-20 17:41:46+0000', 4043c87f-509d-5872-93d2-a8854f19fbf4, 6, 'cart_add', 42, 'Dell Latitude 7350', 1, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:6', 202609, '2026-09-20 17:41:46+0000', 4043c87f-509d-5872-93d2-a8854f19fbf4, 6, 'cart_add', 42, 'Dell Latitude 7350', 1, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:6', 202609, '2026-09-21 07:23:46+0000', fe195369-a481-5440-bf79-a3b3dd70c14a, 6, 'checkout_completed', '1007', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:6', 202609, '2026-09-21 07:23:46+0000', fe195369-a481-5440-bf79-a3b3dd70c14a, 6, 'checkout_completed', '1007', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:6', 202609, '2026-09-26 07:23:46+0000', 94b8597d-fb39-5da8-a358-2459df51b9ff, 6, 'review_create', 42, 'Dell Latitude 7350', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:6', 202609, '2026-09-26 07:23:46+0000', 94b8597d-fb39-5da8-a358-2459df51b9ff, 6, 'review_create', 42, 'Dell Latitude 7350', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202609, '2026-09-26 08:17:54+0000', 37a12969-9370-5b2c-b1b7-226ba0b63827, 6, 'view_product', 28, 'Samsung Galaxy A56', '28', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202609, '2026-09-26 08:17:54+0000', 37a12969-9370-5b2c-b1b7-226ba0b63827, 6, 'view_product', 28, 'Samsung Galaxy A56', '28', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202609, '2026-09-26 08:17:54+0000', 37a12969-9370-5b2c-b1b7-226ba0b63827, 6, 'view_product', 28, 'Samsung Galaxy A56', '28', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-03 11:11:49+0000', 663cf02c-010c-57a5-87cb-d8e12c3bc231, 6, 'view_product', 24, 'OPPO Find N5', '24', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-03 11:11:49+0000', 663cf02c-010c-57a5-87cb-d8e12c3bc231, 6, 'view_product', 24, 'OPPO Find N5', '24', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-03 11:11:49+0000', 663cf02c-010c-57a5-87cb-d8e12c3bc231, 6, 'view_product', 24, 'OPPO Find N5', '24', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-04 00:26:13+0000', d88dcd69-14ec-5911-a837-d60c8b3f86a7, 6, 'view_product', 47, 'Lenovo ThinkPad X1', '47', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-04 00:26:13+0000', d88dcd69-14ec-5911-a837-d60c8b3f86a7, 6, 'view_product', 47, 'Lenovo ThinkPad X1', '47', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-04 00:26:13+0000', d88dcd69-14ec-5911-a837-d60c8b3f86a7, 6, 'view_product', 47, 'Lenovo ThinkPad X1', '47', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:6', 202610, '2026-10-04 00:31:13+0000', c0546aae-a1be-501e-8368-ec6d08f3582a, 6, 'comment_create', 47, 'Lenovo ThinkPad X1', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:6', 202610, '2026-10-04 00:31:13+0000', c0546aae-a1be-501e-8368-ec6d08f3582a, 6, 'comment_create', 47, 'Lenovo ThinkPad X1', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:6', 202610, '2026-10-05 15:40:45+0000', 3a269ca9-c4a0-5939-96a8-d5bc9db30954, 6, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:6', 202610, '2026-10-05 15:40:45+0000', 3a269ca9-c4a0-5939-96a8-d5bc9db30954, 6, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-06 07:20:51+0000', 2220c93b-f485-5fca-9c0f-239ff5abb31f, 6, 'view_product', 43, 'Dell XPS 13', '43', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-06 07:20:51+0000', 2220c93b-f485-5fca-9c0f-239ff5abb31f, 6, 'view_product', 43, 'Dell XPS 13', '43', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-06 07:20:51+0000', 2220c93b-f485-5fca-9c0f-239ff5abb31f, 6, 'view_product', 43, 'Dell XPS 13', '43', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-09 23:04:42+0000', a3097010-bad4-5072-a3dc-63d3b0ee3c66, 6, 'view_product', 43, 'Dell XPS 13', '43', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-09 23:04:42+0000', a3097010-bad4-5072-a3dc-63d3b0ee3c66, 6, 'view_product', 43, 'Dell XPS 13', '43', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-09 23:04:42+0000', a3097010-bad4-5072-a3dc-63d3b0ee3c66, 6, 'view_product', 43, 'Dell XPS 13', '43', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:6', 202610, '2026-10-13 15:04:07+0000', c8468fd6-f8a2-5990-a76e-4908b7f23214, 6, 'search', 'oppo', 10, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:6', 202610, '2026-10-13 15:04:07+0000', c8468fd6-f8a2-5990-a76e-4908b7f23214, 6, 'search', 'oppo', 10, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:6', 202610, '2026-10-13 15:04:07+0000', c8468fd6-f8a2-5990-a76e-4908b7f23214, 6, 'search', 'oppo', 10, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-14 00:47:29+0000', 8778cb71-0cd2-58f0-be30-6a90c3eba093, 6, 'view_product', 43, 'Dell XPS 13', '43', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-14 00:47:29+0000', 8778cb71-0cd2-58f0-be30-6a90c3eba093, 6, 'view_product', 43, 'Dell XPS 13', '43', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-14 00:47:29+0000', 8778cb71-0cd2-58f0-be30-6a90c3eba093, 6, 'view_product', 43, 'Dell XPS 13', '43', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:6', 202610, '2026-10-14 00:52:29+0000', e06400e5-4776-531f-9f88-45822957b9ac, 6, 'comment_create', 43, 'Dell XPS 13', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:6', 202610, '2026-10-14 00:52:29+0000', e06400e5-4776-531f-9f88-45822957b9ac, 6, 'comment_create', 43, 'Dell XPS 13', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:6', 202610, '2026-10-14 00:58:29+0000', 08800887-2194-55e6-ad9b-30a23a1e1091, 6, 'cart_add', 43, 'Dell XPS 13', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:6', 202610, '2026-10-14 00:58:29+0000', 08800887-2194-55e6-ad9b-30a23a1e1091, 6, 'cart_add', 43, 'Dell XPS 13', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:6', 202610, '2026-10-14 02:33:38+0000', 52cf9e59-0b2c-5059-bad1-705ef6b7fd30, 6, 'search', 'xiaomi 15', 8, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:6', 202610, '2026-10-14 02:33:38+0000', 52cf9e59-0b2c-5059-bad1-705ef6b7fd30, 6, 'search', 'xiaomi 15', 8, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:6', 202610, '2026-10-14 02:33:38+0000', 52cf9e59-0b2c-5059-bad1-705ef6b7fd30, 6, 'search', 'xiaomi 15', 8, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-20 02:46:00+0000', 79605157-b447-5a3b-a857-231e1a79fe5a, 6, 'view_product', 41, 'Dell Inspiron 16', '41', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-20 02:46:00+0000', 79605157-b447-5a3b-a857-231e1a79fe5a, 6, 'view_product', 41, 'Dell Inspiron 16', '41', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-20 02:46:00+0000', 79605157-b447-5a3b-a857-231e1a79fe5a, 6, 'view_product', 41, 'Dell Inspiron 16', '41', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-26 12:37:45+0000', 13921ac6-a46e-5e24-ac11-55714a42c912, 6, 'view_product', 45, 'Lenovo Legion Pro 7', '45', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-26 12:37:45+0000', 13921ac6-a46e-5e24-ac11-55714a42c912, 6, 'view_product', 45, 'Lenovo Legion Pro 7', '45', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-26 12:37:45+0000', 13921ac6-a46e-5e24-ac11-55714a42c912, 6, 'view_product', 45, 'Lenovo Legion Pro 7', '45', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:6', 202610, '2026-10-26 12:50:45+0000', c038ab97-2079-5ddd-a650-d66c4a504aae, 6, 'cart_add', 45, 'Lenovo Legion Pro 7', 1, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:6', 202610, '2026-10-26 12:50:45+0000', c038ab97-2079-5ddd-a650-d66c4a504aae, 6, 'cart_add', 45, 'Lenovo Legion Pro 7', 1, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-31 17:11:53+0000', 9c4da676-02f4-5044-98bc-4898fc73f793, 6, 'view_product', 40, 'Dell Alienware 16', '40', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-31 17:11:53+0000', 9c4da676-02f4-5044-98bc-4898fc73f793, 6, 'view_product', 40, 'Dell Alienware 16', '40', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:6', 202610, '2026-10-31 17:11:53+0000', 9c4da676-02f4-5044-98bc-4898fc73f793, 6, 'view_product', 40, 'Dell Alienware 16', '40', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:6', 202611, '2026-11-02 03:36:11+0000', a04ed00f-f5de-54ed-8d2f-c4808344a9d9, 6, 'search', 'oppo', 5, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:6', 202611, '2026-11-02 03:36:11+0000', a04ed00f-f5de-54ed-8d2f-c4808344a9d9, 6, 'search', 'oppo', 5, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:6', 202611, '2026-11-02 03:36:11+0000', a04ed00f-f5de-54ed-8d2f-c4808344a9d9, 6, 'search', 'oppo', 5, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-05 03:47:49+0000', 8844d46e-6397-5847-9518-297bd4f3ade1, 7, 'view_product', 59, 'Samsung Galaxy Tab S6 Lite', '59', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-05 03:47:49+0000', 8844d46e-6397-5847-9518-297bd4f3ade1, 7, 'view_product', 59, 'Samsung Galaxy Tab S6 Lite', '59', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-05 03:47:49+0000', 8844d46e-6397-5847-9518-297bd4f3ade1, 7, 'view_product', 59, 'Samsung Galaxy Tab S6 Lite', '59', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:7', 202609, '2026-09-05 04:05:49+0000', e7f3490c-c9bb-5c0f-a819-a516a2b1b75e, 7, 'cart_add', 59, 'Samsung Galaxy Tab S6 Lite', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:7', 202609, '2026-09-05 04:05:49+0000', e7f3490c-c9bb-5c0f-a819-a516a2b1b75e, 7, 'cart_add', 59, 'Samsung Galaxy Tab S6 Lite', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:7', 202609, '2026-09-05 19:47:49+0000', a722718e-f921-5339-ad99-821999ea5a8f, 7, 'checkout_completed', '1010', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:7', 202609, '2026-09-05 19:47:49+0000', a722718e-f921-5339-ad99-821999ea5a8f, 7, 'checkout_completed', '1010', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:7', 202609, '2026-09-07 08:58:25+0000', 6596f4a5-1b3e-5704-a3de-d7787cdb69cc, 7, 'search', 'oppo', 4, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:7', 202609, '2026-09-07 08:58:25+0000', 6596f4a5-1b3e-5704-a3de-d7787cdb69cc, 7, 'search', 'oppo', 4, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:7', 202609, '2026-09-07 08:58:25+0000', 6596f4a5-1b3e-5704-a3de-d7787cdb69cc, 7, 'search', 'oppo', 4, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-07 15:09:41+0000', 98379f9f-1593-5ebb-9d35-478d51e2e5c7, 7, 'view_product', 28, 'Samsung Galaxy A56', '28', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-07 15:09:41+0000', 98379f9f-1593-5ebb-9d35-478d51e2e5c7, 7, 'view_product', 28, 'Samsung Galaxy A56', '28', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-07 15:09:41+0000', 98379f9f-1593-5ebb-9d35-478d51e2e5c7, 7, 'view_product', 28, 'Samsung Galaxy A56', '28', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:7', 202609, '2026-09-07 19:47:49+0000', f7d0dfcb-e076-5f55-b607-a7cb963944dc, 7, 'review_create', 59, 'Samsung Galaxy Tab S6 Lite', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:7', 202609, '2026-09-07 19:47:49+0000', f7d0dfcb-e076-5f55-b607-a7cb963944dc, 7, 'review_create', 59, 'Samsung Galaxy Tab S6 Lite', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-08 02:49:13+0000', aff40d47-c3a1-5718-aa85-93f8b584f3c3, 7, 'view_product', 20, 'iPhone 17', '20', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-08 02:49:13+0000', aff40d47-c3a1-5718-aa85-93f8b584f3c3, 7, 'view_product', 20, 'iPhone 17', '20', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-08 02:49:13+0000', aff40d47-c3a1-5718-aa85-93f8b584f3c3, 7, 'view_product', 20, 'iPhone 17', '20', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:7', 202609, '2026-09-08 03:06:13+0000', 62826eb4-3672-52f2-8764-aa3bee11bd02, 7, 'cart_add', 20, 'iPhone 17', 1, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:7', 202609, '2026-09-08 03:06:13+0000', 62826eb4-3672-52f2-8764-aa3bee11bd02, 7, 'cart_add', 20, 'iPhone 17', 1, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:7', 202609, '2026-09-09 03:49:13+0000', a5990a9d-be35-589d-ba54-06ede2aa26e2, 7, 'checkout_completed', '1009', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:7', 202609, '2026-09-09 03:49:13+0000', a5990a9d-be35-589d-ba54-06ede2aa26e2, 7, 'checkout_completed', '1009', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-09 23:03:37+0000', ac781ac2-64b6-595d-b9bd-a94691b4f0aa, 7, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-09 23:03:37+0000', ac781ac2-64b6-595d-b9bd-a94691b4f0aa, 7, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-09 23:03:37+0000', ac781ac2-64b6-595d-b9bd-a94691b4f0aa, 7, 'view_product', 66, 'Sạc dự phòng Anker 20K', '66', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-10 13:44:21+0000', 9e01e2ee-ea31-5af1-8a90-069f91b48686, 7, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-10 13:44:21+0000', 9e01e2ee-ea31-5af1-8a90-069f91b48686, 7, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-10 13:44:21+0000', 9e01e2ee-ea31-5af1-8a90-069f91b48686, 7, 'view_product', 67, 'Tai nghe Sony WH-1000XM6', '67', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:7', 202609, '2026-09-11 05:47:17+0000', b8c07dfe-943a-53db-8899-e156cc0f0858, 7, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:7', 202609, '2026-09-11 05:47:17+0000', b8c07dfe-943a-53db-8899-e156cc0f0858, 7, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:7', 202609, '2026-09-15 03:49:13+0000', 6923f91b-9e04-5fad-8cae-c8714994fae1, 7, 'review_create', 20, 'iPhone 17', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:7', 202609, '2026-09-15 03:49:13+0000', 6923f91b-9e04-5fad-8cae-c8714994fae1, 7, 'review_create', 20, 'iPhone 17', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:7', 202609, '2026-09-15 21:21:04+0000', 96456cb3-08c8-5106-a684-18012d864ba1, 7, 'search', 'tab s11', 5, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:7', 202609, '2026-09-15 21:21:04+0000', 96456cb3-08c8-5106-a684-18012d864ba1, 7, 'search', 'tab s11', 5, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:7', 202609, '2026-09-15 21:21:04+0000', 96456cb3-08c8-5106-a684-18012d864ba1, 7, 'search', 'tab s11', 5, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-18 21:47:39+0000', 674f8036-d219-52fb-89d0-860daaf3c8e3, 7, 'view_product', 58, 'Samsung Galaxy Tab S11 Ultra', '58', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-18 21:47:39+0000', 674f8036-d219-52fb-89d0-860daaf3c8e3, 7, 'view_product', 58, 'Samsung Galaxy Tab S11 Ultra', '58', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-18 21:47:39+0000', 674f8036-d219-52fb-89d0-860daaf3c8e3, 7, 'view_product', 58, 'Samsung Galaxy Tab S11 Ultra', '58', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:7', 202609, '2026-09-18 21:52:39+0000', 2317a0b6-4cf4-5e56-92b7-b187805a8cd5, 7, 'comment_create', 58, 'Samsung Galaxy Tab S11 Ultra', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:7', 202609, '2026-09-18 21:52:39+0000', 2317a0b6-4cf4-5e56-92b7-b187805a8cd5, 7, 'comment_create', 58, 'Samsung Galaxy Tab S11 Ultra', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-24 01:34:51+0000', 38c9a0be-13e4-5e97-8b48-476ea64b2ca8, 7, 'view_product', 54, 'iPad Pro M4', '54', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-24 01:34:51+0000', 38c9a0be-13e4-5e97-8b48-476ea64b2ca8, 7, 'view_product', 54, 'iPad Pro M4', '54', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202609, '2026-09-24 01:34:51+0000', 38c9a0be-13e4-5e97-8b48-476ea64b2ca8, 7, 'view_product', 54, 'iPad Pro M4', '54', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:7', 202609, '2026-09-24 01:43:51+0000', b7189b14-7007-5638-9254-286c8e653b1d, 7, 'cart_add', 54, 'iPad Pro M4', 1, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:7', 202609, '2026-09-24 01:43:51+0000', b7189b14-7007-5638-9254-286c8e653b1d, 7, 'cart_add', 54, 'iPad Pro M4', 1, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:7', 202609, '2026-09-25 12:34:51+0000', 044867f9-1afc-597e-8bc9-b608996be0d3, 7, 'checkout_completed', '1011', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:7', 202609, '2026-09-25 12:34:51+0000', 044867f9-1afc-597e-8bc9-b608996be0d3, 7, 'checkout_completed', '1011', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:7', 202609, '2026-09-28 12:34:51+0000', 48fb851e-ad99-5c0b-aabe-5de1dc2d0c67, 7, 'review_create', 54, 'iPad Pro M4', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:7', 202609, '2026-09-28 12:34:51+0000', 48fb851e-ad99-5c0b-aabe-5de1dc2d0c67, 7, 'review_create', 54, 'iPad Pro M4', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:7', 202610, '2026-10-03 18:37:09+0000', e0c0f5fe-7666-5c56-b683-3b73ea94de05, 7, 'search', 'tab s11', 2, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:7', 202610, '2026-10-03 18:37:09+0000', e0c0f5fe-7666-5c56-b683-3b73ea94de05, 7, 'search', 'tab s11', 2, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:7', 202610, '2026-10-03 18:37:09+0000', e0c0f5fe-7666-5c56-b683-3b73ea94de05, 7, 'search', 'tab s11', 2, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:7', 202610, '2026-10-07 04:35:03+0000', 6a1693ea-445b-5cc6-b22d-443a0a285383, 7, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:7', 202610, '2026-10-07 04:35:03+0000', 6a1693ea-445b-5cc6-b22d-443a0a285383, 7, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:7', 202610, '2026-10-07 18:04:45+0000', f3584dd2-3fde-5868-9ba7-ac5d008e0a56, 7, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:7', 202610, '2026-10-07 18:04:45+0000', f3584dd2-3fde-5868-9ba7-ac5d008e0a56, 7, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202610, '2026-10-12 07:38:29+0000', 592367ae-b2d0-5ed3-8849-6ff32d0d3e97, 7, 'view_product', 32, 'Xiaomi 15', '32', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202610, '2026-10-12 07:38:29+0000', 592367ae-b2d0-5ed3-8849-6ff32d0d3e97, 7, 'view_product', 32, 'Xiaomi 15', '32', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202610, '2026-10-12 07:38:29+0000', 592367ae-b2d0-5ed3-8849-6ff32d0d3e97, 7, 'view_product', 32, 'Xiaomi 15', '32', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:7', 202610, '2026-10-12 07:43:29+0000', 1c2fb466-1e11-5bfb-bc41-53cd1644e2fe, 7, 'comment_create', 32, 'Xiaomi 15', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:7', 202610, '2026-10-12 07:43:29+0000', 1c2fb466-1e11-5bfb-bc41-53cd1644e2fe, 7, 'comment_create', 32, 'Xiaomi 15', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:7', 202610, '2026-10-27 16:14:10+0000', 70c77f89-36f6-599e-b6d5-cc1d2c204c45, 7, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:7', 202610, '2026-10-27 16:14:10+0000', 70c77f89-36f6-599e-b6d5-cc1d2c204c45, 7, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:7', 202610, '2026-10-29 20:47:41+0000', bdfa8f9e-418e-5a9c-8475-97a8ce2d6428, 7, 'search', 'xiaomi 15', 6, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:7', 202610, '2026-10-29 20:47:41+0000', bdfa8f9e-418e-5a9c-8475-97a8ce2d6428, 7, 'search', 'xiaomi 15', 6, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:7', 202610, '2026-10-29 20:47:41+0000', bdfa8f9e-418e-5a9c-8475-97a8ce2d6428, 7, 'search', 'xiaomi 15', 6, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:7', 202611, '2026-11-02 05:40:13+0000', 71ed828e-7b64-5f20-85dd-04173b14baee, 7, 'search', 'điện thoại gập', 5, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:7', 202611, '2026-11-02 05:40:13+0000', 71ed828e-7b64-5f20-85dd-04173b14baee, 7, 'search', 'điện thoại gập', 5, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:7', 202611, '2026-11-02 05:40:13+0000', 71ed828e-7b64-5f20-85dd-04173b14baee, 7, 'search', 'điện thoại gập', 5, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202611, '2026-11-08 03:39:13+0000', 3b0ce3ff-4f35-50e6-a577-097b383f11d0, 7, 'view_product', 56, 'Samsung Galaxy Tab A9+', '56', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202611, '2026-11-08 03:39:13+0000', 3b0ce3ff-4f35-50e6-a577-097b383f11d0, 7, 'view_product', 56, 'Samsung Galaxy Tab A9+', '56', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:7', 202611, '2026-11-08 03:39:13+0000', 3b0ce3ff-4f35-50e6-a577-097b383f11d0, 7, 'view_product', 56, 'Samsung Galaxy Tab A9+', '56', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:8', 202609, '2026-09-02 07:43:59+0000', 8d58059c-f7ca-55a1-afcd-b90686d2184d, 8, 'search', 'dell xps', 4, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:8', 202609, '2026-09-02 07:43:59+0000', 8d58059c-f7ca-55a1-afcd-b90686d2184d, 8, 'search', 'dell xps', 4, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:8', 202609, '2026-09-02 07:43:59+0000', 8d58059c-f7ca-55a1-afcd-b90686d2184d, 8, 'search', 'dell xps', 4, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:8', 202609, '2026-09-19 06:06:48+0000', aa94727c-8d07-5c26-97be-2e7a98b92f25, 8, 'search', 'macbook', 7, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:8', 202609, '2026-09-19 06:06:48+0000', aa94727c-8d07-5c26-97be-2e7a98b92f25, 8, 'search', 'macbook', 7, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:8', 202609, '2026-09-19 06:06:48+0000', aa94727c-8d07-5c26-97be-2e7a98b92f25, 8, 'search', 'macbook', 7, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202609, '2026-09-19 18:54:36+0000', d276c711-0471-500d-9104-80a34e5aa192, 8, 'view_product', 38, 'Asus VivoBook S 14', '38', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202609, '2026-09-19 18:54:36+0000', d276c711-0471-500d-9104-80a34e5aa192, 8, 'view_product', 38, 'Asus VivoBook S 14', '38', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202609, '2026-09-19 18:54:36+0000', d276c711-0471-500d-9104-80a34e5aa192, 8, 'view_product', 38, 'Asus VivoBook S 14', '38', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202609, '2026-09-20 20:44:38+0000', bf4e6b77-d681-5055-b983-25b13bad02d5, 8, 'view_product', 32, 'Xiaomi 15', '32', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202609, '2026-09-20 20:44:38+0000', bf4e6b77-d681-5055-b983-25b13bad02d5, 8, 'view_product', 32, 'Xiaomi 15', '32', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202609, '2026-09-20 20:44:38+0000', bf4e6b77-d681-5055-b983-25b13bad02d5, 8, 'view_product', 32, 'Xiaomi 15', '32', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202609, '2026-09-26 03:31:47+0000', 1961a9c4-0a4c-532f-8a15-55220fd1a0e4, 8, 'view_product', 60, 'Lenovo Tab 4G', '60', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202609, '2026-09-26 03:31:47+0000', 1961a9c4-0a4c-532f-8a15-55220fd1a0e4, 8, 'view_product', 60, 'Lenovo Tab 4G', '60', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202609, '2026-09-26 03:31:47+0000', 1961a9c4-0a4c-532f-8a15-55220fd1a0e4, 8, 'view_product', 60, 'Lenovo Tab 4G', '60', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:8', 202609, '2026-09-28 04:19:34+0000', e5a24fad-98be-5482-bdd6-c65c4ade5154, 8, 'search', 'laptop gaming', 5, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:8', 202609, '2026-09-28 04:19:34+0000', e5a24fad-98be-5482-bdd6-c65c4ade5154, 8, 'search', 'laptop gaming', 5, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:8', 202609, '2026-09-28 04:19:34+0000', e5a24fad-98be-5482-bdd6-c65c4ade5154, 8, 'search', 'laptop gaming', 5, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202610, '2026-10-03 15:21:05+0000', c5a677c4-1c7d-5a3f-93e1-c2c604abd16c, 8, 'view_product', 38, 'Asus VivoBook S 14', '38', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202610, '2026-10-03 15:21:05+0000', c5a677c4-1c7d-5a3f-93e1-c2c604abd16c, 8, 'view_product', 38, 'Asus VivoBook S 14', '38', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202610, '2026-10-03 15:21:05+0000', c5a677c4-1c7d-5a3f-93e1-c2c604abd16c, 8, 'view_product', 38, 'Asus VivoBook S 14', '38', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:8', 202610, '2026-10-05 14:08:03+0000', a1195ed2-6253-58e4-aba8-fe47f58daa3e, 8, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:8', 202610, '2026-10-05 14:08:03+0000', a1195ed2-6253-58e4-aba8-fe47f58daa3e, 8, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:8', 202610, '2026-10-08 07:16:23+0000', 706f68fe-c2ac-5c7e-a69b-6201c98822c3, 8, 'search', 'laptop gaming', 7, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:8', 202610, '2026-10-08 07:16:23+0000', 706f68fe-c2ac-5c7e-a69b-6201c98822c3, 8, 'search', 'laptop gaming', 7, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:8', 202610, '2026-10-08 07:16:23+0000', 706f68fe-c2ac-5c7e-a69b-6201c98822c3, 8, 'search', 'laptop gaming', 7, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202610, '2026-10-14 15:56:32+0000', e5962465-d7af-5f2d-985e-1527b5193557, 8, 'view_product', 48, 'MacBook Air M1 2020', '48', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202610, '2026-10-14 15:56:32+0000', e5962465-d7af-5f2d-985e-1527b5193557, 8, 'view_product', 48, 'MacBook Air M1 2020', '48', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202610, '2026-10-14 15:56:32+0000', e5962465-d7af-5f2d-985e-1527b5193557, 8, 'view_product', 48, 'MacBook Air M1 2020', '48', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:8', 202610, '2026-10-14 16:10:32+0000', 9da01a44-305c-5dff-acbb-7adf4c5b2763, 8, 'cart_add', 48, 'MacBook Air M1 2020', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:8', 202610, '2026-10-14 16:10:32+0000', 9da01a44-305c-5dff-acbb-7adf4c5b2763, 8, 'cart_add', 48, 'MacBook Air M1 2020', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:8', 202610, '2026-10-16 18:04:03+0000', a699be06-71df-5ce5-8496-ce78cfe16a3e, 8, 'search', 'dell xps', 10, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:8', 202610, '2026-10-16 18:04:03+0000', a699be06-71df-5ce5-8496-ce78cfe16a3e, 8, 'search', 'dell xps', 10, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:8', 202610, '2026-10-16 18:04:03+0000', a699be06-71df-5ce5-8496-ce78cfe16a3e, 8, 'search', 'dell xps', 10, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202610, '2026-10-20 14:50:57+0000', a8c63c5a-40ef-59a1-a353-90b436045d71, 8, 'view_product', 56, 'Samsung Galaxy Tab A9+', '56', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202610, '2026-10-20 14:50:57+0000', a8c63c5a-40ef-59a1-a353-90b436045d71, 8, 'view_product', 56, 'Samsung Galaxy Tab A9+', '56', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202610, '2026-10-20 14:50:57+0000', a8c63c5a-40ef-59a1-a353-90b436045d71, 8, 'view_product', 56, 'Samsung Galaxy Tab A9+', '56', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202610, '2026-10-21 02:42:18+0000', 23e00974-21a6-55e1-abf7-2b7f6d672287, 8, 'view_product', 36, 'Asus ROG Zephyrus G16', '36', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202610, '2026-10-21 02:42:18+0000', 23e00974-21a6-55e1-abf7-2b7f6d672287, 8, 'view_product', 36, 'Asus ROG Zephyrus G16', '36', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202610, '2026-10-21 02:42:18+0000', 23e00974-21a6-55e1-abf7-2b7f6d672287, 8, 'view_product', 36, 'Asus ROG Zephyrus G16', '36', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202610, '2026-10-24 15:32:47+0000', e84cb65c-4093-59c4-a380-de7ac5615528, 8, 'view_product', 44, 'Lenovo LOQ 15', '44', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202610, '2026-10-24 15:32:47+0000', e84cb65c-4093-59c4-a380-de7ac5615528, 8, 'view_product', 44, 'Lenovo LOQ 15', '44', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202610, '2026-10-24 15:32:47+0000', e84cb65c-4093-59c4-a380-de7ac5615528, 8, 'view_product', 44, 'Lenovo LOQ 15', '44', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-01 12:50:25+0000', 90ebc872-6451-5684-abf0-ad202eae7213, 8, 'view_product', 38, 'Asus VivoBook S 14', '38', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-01 12:50:25+0000', 90ebc872-6451-5684-abf0-ad202eae7213, 8, 'view_product', 38, 'Asus VivoBook S 14', '38', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-01 12:50:25+0000', 90ebc872-6451-5684-abf0-ad202eae7213, 8, 'view_product', 38, 'Asus VivoBook S 14', '38', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-02 15:19:11+0000', 6f9a34cf-5ac9-5b44-a24a-a20c5e1a2d02, 8, 'view_product', 64, 'Xiaomi Redmi Pad Pro', '64', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-02 15:19:11+0000', 6f9a34cf-5ac9-5b44-a24a-a20c5e1a2d02, 8, 'view_product', 64, 'Xiaomi Redmi Pad Pro', '64', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-02 15:19:11+0000', 6f9a34cf-5ac9-5b44-a24a-a20c5e1a2d02, 8, 'view_product', 64, 'Xiaomi Redmi Pad Pro', '64', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:8', 202611, '2026-11-02 15:26:11+0000', f36842e6-b41a-55a2-93bc-f70aac6bf8ca, 8, 'cart_add', 64, 'Xiaomi Redmi Pad Pro', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:8', 202611, '2026-11-02 15:26:11+0000', f36842e6-b41a-55a2-93bc-f70aac6bf8ca, 8, 'cart_add', 64, 'Xiaomi Redmi Pad Pro', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-03 16:05:50+0000', a8845c32-ad4d-5c53-a2d8-b0297e56d23f, 8, 'view_product', 48, 'MacBook Air M1 2020', '48', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-03 16:05:50+0000', a8845c32-ad4d-5c53-a2d8-b0297e56d23f, 8, 'view_product', 48, 'MacBook Air M1 2020', '48', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-03 16:05:50+0000', a8845c32-ad4d-5c53-a2d8-b0297e56d23f, 8, 'view_product', 48, 'MacBook Air M1 2020', '48', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:8', 202611, '2026-11-03 16:10:50+0000', eaa756e6-a693-548d-86a9-7a9ee93d22b4, 8, 'comment_create', 48, 'MacBook Air M1 2020', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:8', 202611, '2026-11-03 16:10:50+0000', eaa756e6-a693-548d-86a9-7a9ee93d22b4, 8, 'comment_create', 48, 'MacBook Air M1 2020', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:8', 202611, '2026-11-03 22:19:11+0000', 3014919c-8228-5b6b-9061-48c67d770cc7, 8, 'checkout_completed', '1013', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:8', 202611, '2026-11-03 22:19:11+0000', 3014919c-8228-5b6b-9061-48c67d770cc7, 8, 'checkout_completed', '1013', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:8', 202611, '2026-11-05 03:28:50+0000', 7d7f09ee-b19a-5f4d-b7dc-fd05b86b745b, 8, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:8', 202611, '2026-11-05 03:28:50+0000', 7d7f09ee-b19a-5f4d-b7dc-fd05b86b745b, 8, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-07 00:20:54+0000', ace7f273-723f-5b54-811d-4606be3fdcff, 8, 'view_product', 49, 'MacBook Air M2 2022', '49', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-07 00:20:54+0000', ace7f273-723f-5b54-811d-4606be3fdcff, 8, 'view_product', 49, 'MacBook Air M2 2022', '49', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-07 00:20:54+0000', ace7f273-723f-5b54-811d-4606be3fdcff, 8, 'view_product', 49, 'MacBook Air M2 2022', '49', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-07 06:21:26+0000', 09bcfccb-0c3a-5619-8a5a-e9656710dda2, 8, 'view_product', 50, 'MacBook Air M4', '50', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-07 06:21:26+0000', 09bcfccb-0c3a-5619-8a5a-e9656710dda2, 8, 'view_product', 50, 'MacBook Air M4', '50', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-07 06:21:26+0000', 09bcfccb-0c3a-5619-8a5a-e9656710dda2, 8, 'view_product', 50, 'MacBook Air M4', '50', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:8', 202611, '2026-11-07 06:44:26+0000', 35b73868-fd09-58d8-b645-405ce2e10e08, 8, 'cart_add', 50, 'MacBook Air M4', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:8', 202611, '2026-11-07 06:44:26+0000', 35b73868-fd09-58d8-b645-405ce2e10e08, 8, 'cart_add', 50, 'MacBook Air M4', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-07 09:43:13+0000', b7a4c757-5405-54d7-b5e0-6849a6ce61a4, 8, 'view_product', 42, 'Dell Latitude 7350', '42', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-07 09:43:13+0000', b7a4c757-5405-54d7-b5e0-6849a6ce61a4, 8, 'view_product', 42, 'Dell Latitude 7350', '42', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:8', 202611, '2026-11-07 09:43:13+0000', b7a4c757-5405-54d7-b5e0-6849a6ce61a4, 8, 'view_product', 42, 'Dell Latitude 7350', '42', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:8', 202611, '2026-11-07 09:48:13+0000', 9121f5de-0bb1-5b4e-8c3b-f4651a5add97, 8, 'comment_create', 42, 'Dell Latitude 7350', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:8', 202611, '2026-11-07 09:48:13+0000', 9121f5de-0bb1-5b4e-8c3b-f4651a5add97, 8, 'comment_create', 42, 'Dell Latitude 7350', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:8', 202611, '2026-11-07 10:00:13+0000', 7522f8a1-c76c-524d-b368-2e8f5fa724bf, 8, 'cart_add', 42, 'Dell Latitude 7350', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:8', 202611, '2026-11-07 10:00:13+0000', 7522f8a1-c76c-524d-b368-2e8f5fa724bf, 8, 'cart_add', 42, 'Dell Latitude 7350', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:8', 202611, '2026-11-08 13:43:13+0000', 1e78d7b8-1c4a-52e2-8720-8074b073b469, 8, 'checkout_completed', '1012', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:8', 202611, '2026-11-08 13:43:13+0000', 1e78d7b8-1c4a-52e2-8720-8074b073b469, 8, 'checkout_completed', '1012', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:8', 202611, '2026-11-09 03:21:26+0000', c349d859-855f-50db-87b1-7664074106cb, 8, 'checkout_completed', '1014', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:8', 202611, '2026-11-09 03:21:26+0000', c349d859-855f-50db-87b1-7664074106cb, 8, 'checkout_completed', '1014', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-02 14:21:52+0000', 4833282d-63c3-5c9e-ac46-62c6effd9700, 9, 'view_product', 55, 'iPad Mini 7', '55', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-02 14:21:52+0000', 4833282d-63c3-5c9e-ac46-62c6effd9700, 9, 'view_product', 55, 'iPad Mini 7', '55', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-02 14:21:52+0000', 4833282d-63c3-5c9e-ac46-62c6effd9700, 9, 'view_product', 55, 'iPad Mini 7', '55', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:9', 202609, '2026-09-02 14:26:52+0000', 0159d846-1be1-5bad-a9bb-763e6046213b, 9, 'comment_create', 55, 'iPad Mini 7', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:9', 202609, '2026-09-02 14:26:52+0000', 0159d846-1be1-5bad-a9bb-763e6046213b, 9, 'comment_create', 55, 'iPad Mini 7', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:9', 202609, '2026-09-02 14:28:52+0000', 4f680677-da04-52ac-bb5b-a582c92e64d2, 9, 'cart_add', 55, 'iPad Mini 7', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:9', 202609, '2026-09-02 14:28:52+0000', 4f680677-da04-52ac-bb5b-a582c92e64d2, 9, 'cart_add', 55, 'iPad Mini 7', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-02 21:52:03+0000', d985f897-0f02-51e4-912a-0673fe989911, 9, 'view_product', 27, 'OPPO Reno12 Pro', '27', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-02 21:52:03+0000', d985f897-0f02-51e4-912a-0673fe989911, 9, 'view_product', 27, 'OPPO Reno12 Pro', '27', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-02 21:52:03+0000', d985f897-0f02-51e4-912a-0673fe989911, 9, 'view_product', 27, 'OPPO Reno12 Pro', '27', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:9', 202609, '2026-09-03 16:21:52+0000', 1e9f3d7a-befa-5ba3-b6d5-9b19f0034822, 9, 'checkout_completed', '1015', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:9', 202609, '2026-09-03 16:21:52+0000', 1e9f3d7a-befa-5ba3-b6d5-9b19f0034822, 9, 'checkout_completed', '1015', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:9', 202609, '2026-09-05 16:21:52+0000', 3f58d016-ee54-59d6-a799-defd2e07ed20, 9, 'review_create', 55, 'iPad Mini 7', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:9', 202609, '2026-09-05 16:21:52+0000', 3f58d016-ee54-59d6-a799-defd2e07ed20, 9, 'review_create', 55, 'iPad Mini 7', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:9', 202609, '2026-09-07 21:05:35+0000', 02eacd08-c2ae-5fa9-9739-7d738db07797, 9, 'search', 'iphone', 2, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:9', 202609, '2026-09-07 21:05:35+0000', 02eacd08-c2ae-5fa9-9739-7d738db07797, 9, 'search', 'iphone', 2, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:9', 202609, '2026-09-07 21:05:35+0000', 02eacd08-c2ae-5fa9-9739-7d738db07797, 9, 'search', 'iphone', 2, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-08 22:28:14+0000', 90951b35-6ea0-5a13-b7b9-336816bd2b5a, 9, 'view_product', 20, 'iPhone 17', '20', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-08 22:28:14+0000', 90951b35-6ea0-5a13-b7b9-336816bd2b5a, 9, 'view_product', 20, 'iPhone 17', '20', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-08 22:28:14+0000', 90951b35-6ea0-5a13-b7b9-336816bd2b5a, 9, 'view_product', 20, 'iPhone 17', '20', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-09 01:38:35+0000', 3cc7be79-cfed-52c1-a35d-014b4a5a766f, 9, 'view_product', 31, 'Samsung Galaxy S25 Ultra', '31', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-09 01:38:35+0000', 3cc7be79-cfed-52c1-a35d-014b4a5a766f, 9, 'view_product', 31, 'Samsung Galaxy S25 Ultra', '31', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-09 01:38:35+0000', 3cc7be79-cfed-52c1-a35d-014b4a5a766f, 9, 'view_product', 31, 'Samsung Galaxy S25 Ultra', '31', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:9', 202609, '2026-09-09 01:43:35+0000', 7ff75051-757e-5e52-969f-63a045b313d6, 9, 'comment_create', 31, 'Samsung Galaxy S25 Ultra', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:9', 202609, '2026-09-09 01:43:35+0000', 7ff75051-757e-5e52-969f-63a045b313d6, 9, 'comment_create', 31, 'Samsung Galaxy S25 Ultra', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:9', 202609, '2026-09-09 01:50:35+0000', 27b019fb-0310-5581-85c9-ac8c8342c3dd, 9, 'cart_add', 31, 'Samsung Galaxy S25 Ultra', 2, '/GioHang/AddToCart');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, quantity, route) VALUES ('customer:9', 202609, '2026-09-09 01:50:35+0000', 27b019fb-0310-5581-85c9-ac8c8342c3dd, 9, 'cart_add', 31, 'Samsung Galaxy S25 Ultra', 2, '/GioHang/AddToCart');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:9', 202609, '2026-09-10 02:38:35+0000', 0a9a504d-b9bf-5c03-bc76-6438a0e6fd87, 9, 'checkout_completed', '1016', '/ThanhToan/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, resource_id, route) VALUES ('customer:9', 202609, '2026-09-10 02:38:35+0000', 0a9a504d-b9bf-5c03-bc76-6438a0e6fd87, 9, 'checkout_completed', '1016', '/ThanhToan/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-10 07:50:59+0000', d53828d0-eda6-5abd-a62a-f90997da5bde, 9, 'view_product', 42, 'Dell Latitude 7350', '42', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-10 07:50:59+0000', d53828d0-eda6-5abd-a62a-f90997da5bde, 9, 'view_product', 42, 'Dell Latitude 7350', '42', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-10 07:50:59+0000', d53828d0-eda6-5abd-a62a-f90997da5bde, 9, 'view_product', 42, 'Dell Latitude 7350', '42', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:9', 202609, '2026-09-10 11:54:27+0000', d5939afb-e9e4-590e-a90c-0fba5da1ed57, 9, 'search', 'máy tính bảng', 3, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:9', 202609, '2026-09-10 11:54:27+0000', d5939afb-e9e4-590e-a90c-0fba5da1ed57, 9, 'search', 'máy tính bảng', 3, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:9', 202609, '2026-09-10 11:54:27+0000', d5939afb-e9e4-590e-a90c-0fba5da1ed57, 9, 'search', 'máy tính bảng', 3, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:9', 202609, '2026-09-15 02:38:35+0000', 98b60715-78b7-55f9-93db-2404ce04b41b, 9, 'review_create', 31, 'Samsung Galaxy S25 Ultra', '/ProductFeedback/CreateReview');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:9', 202609, '2026-09-15 02:38:35+0000', 98b60715-78b7-55f9-93db-2404ce04b41b, 9, 'review_create', 31, 'Samsung Galaxy S25 Ultra', '/ProductFeedback/CreateReview');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-19 11:11:20+0000', 080b8764-5bc1-5010-a0c0-7d2f037c3828, 9, 'view_product', 62, 'Xiaomi Pad 7 Pro', '62', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-19 11:11:20+0000', 080b8764-5bc1-5010-a0c0-7d2f037c3828, 9, 'view_product', 62, 'Xiaomi Pad 7 Pro', '62', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-19 11:11:20+0000', 080b8764-5bc1-5010-a0c0-7d2f037c3828, 9, 'view_product', 62, 'Xiaomi Pad 7 Pro', '62', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-22 10:53:04+0000', 0ebc2007-0b39-5aab-91f0-b5c196676c28, 9, 'view_product', 64, 'Xiaomi Redmi Pad Pro', '64', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-22 10:53:04+0000', 0ebc2007-0b39-5aab-91f0-b5c196676c28, 9, 'view_product', 64, 'Xiaomi Redmi Pad Pro', '64', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202609, '2026-09-22 10:53:04+0000', 0ebc2007-0b39-5aab-91f0-b5c196676c28, 9, 'view_product', 64, 'Xiaomi Redmi Pad Pro', '64', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:9', 202609, '2026-09-28 07:35:54+0000', d91047f2-46e8-5856-85fb-54ded2926045, 9, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:9', 202609, '2026-09-28 07:35:54+0000', d91047f2-46e8-5856-85fb-54ded2926045, 9, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202610, '2026-10-15 00:24:32+0000', 29655111-ed76-50bc-b43a-c77400254cd7, 9, 'view_product', 52, 'iPad Air 6', '52', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202610, '2026-10-15 00:24:32+0000', 29655111-ed76-50bc-b43a-c77400254cd7, 9, 'view_product', 52, 'iPad Air 6', '52', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202610, '2026-10-15 00:24:32+0000', 29655111-ed76-50bc-b43a-c77400254cd7, 9, 'view_product', 52, 'iPad Air 6', '52', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:9', 202610, '2026-10-15 08:56:23+0000', 1ef5198f-0e51-5c56-bb8e-88a19dd64533, 9, 'search', 'samsung', 6, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:9', 202610, '2026-10-15 08:56:23+0000', 1ef5198f-0e51-5c56-bb8e-88a19dd64533, 9, 'search', 'samsung', 6, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:9', 202610, '2026-10-15 08:56:23+0000', 1ef5198f-0e51-5c56-bb8e-88a19dd64533, 9, 'search', 'samsung', 6, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:9', 202610, '2026-10-15 23:09:25+0000', 3e04caee-1bfb-5adb-9d70-b86209df191a, 9, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:9', 202610, '2026-10-15 23:09:25+0000', 3e04caee-1bfb-5adb-9d70-b86209df191a, 9, 'login', '/Account/Login');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202610, '2026-10-21 10:52:41+0000', 40da5365-a607-515a-b09d-d92f9337f4e8, 9, 'view_product', 31, 'Samsung Galaxy S25 Ultra', '31', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202610, '2026-10-21 10:52:41+0000', 40da5365-a607-515a-b09d-d92f9337f4e8, 9, 'view_product', 31, 'Samsung Galaxy S25 Ultra', '31', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202610, '2026-10-21 10:52:41+0000', 40da5365-a607-515a-b09d-d92f9337f4e8, 9, 'view_product', 31, 'Samsung Galaxy S25 Ultra', '31', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202610, '2026-10-22 11:12:45+0000', 12639846-56e7-5b50-930b-83d48a26d442, 9, 'view_product', 65, 'Xiaomi Redmi Pad SE', '65', '/SanPham/ChiTietSP');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202610, '2026-10-22 11:12:45+0000', 12639846-56e7-5b50-930b-83d48a26d442, 9, 'view_product', 65, 'Xiaomi Redmi Pad SE', '65', '/SanPham/ChiTietSP');
  INSERT INTO product_views_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, resource_id, route) VALUES ('customer:9', 202610, '2026-10-22 11:12:45+0000', 12639846-56e7-5b50-930b-83d48a26d442, 9, 'view_product', 65, 'Xiaomi Redmi Pad SE', '65', '/SanPham/ChiTietSP');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:9', 202610, '2026-10-22 11:17:45+0000', 6a9903e0-ebf4-5f32-8d72-3184dfc1834c, 9, 'comment_create', 65, 'Xiaomi Redmi Pad SE', '/ProductFeedback/CreateComment');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, product_id, product_name, route) VALUES ('customer:9', 202610, '2026-10-22 11:17:45+0000', 6a9903e0-ebf4-5f32-8d72-3184dfc1834c, 9, 'comment_create', 65, 'Xiaomi Redmi Pad SE', '/ProductFeedback/CreateComment');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:9', 202610, '2026-10-25 18:34:54+0000', 5c7ddd4c-dbf3-5748-bc6b-5d70f748582a, 9, 'search', 'máy tính bảng', 12, '/Search/Index');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:9', 202610, '2026-10-25 18:34:54+0000', 5c7ddd4c-dbf3-5748-bc6b-5d70f748582a, 9, 'search', 'máy tính bảng', 12, '/Search/Index');
  INSERT INTO search_history_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, search_term, result_count, route) VALUES ('customer:9', 202610, '2026-10-25 18:34:54+0000', 5c7ddd4c-dbf3-5748-bc6b-5d70f748582a, 9, 'search', 'máy tính bảng', 12, '/Search/Index');
APPLY BATCH;
BEGIN BATCH
  INSERT INTO user_actions_by_user_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:9', 202611, '2026-11-04 07:57:33+0000', 6a24a0ca-417c-5d95-8ac3-68ff04ab9201, 9, 'login', '/Account/Login');
  INSERT INTO user_actions_by_type_month (actor_id, month_bucket, occurred_at, event_id, customer_id, action_type, route) VALUES ('customer:9', 202611, '2026-11-04 07:57:33+0000', 6a24a0ca-417c-5d95-8ac3-68ff04ab9201, 9, 'login', '/Account/Login');
APPLY BATCH;

-- Kiểm tra số dòng (đếm trong từng partition, không dùng ALLOW FILTERING):
SELECT count(*) FROM user_actions_by_user_month WHERE actor_id = 'customer:4' AND month_bucket IN (202609, 202610, 202611);
