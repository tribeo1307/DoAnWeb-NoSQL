// 03_basic_queries.cypher - Truy vấn cơ bản Neo4j: tạo node/quan hệ, đọc, lọc, sắp xếp, phân trang, sửa, xóa.
// Chạy sau 02_seed_data.cypher. Trong Neo4j Browser nên chạy từng câu để xem dạng đồ thị/bảng và chụp ảnh.
:param dataset => 'demo';

// N-B01 Xem toàn bộ đồ thị demo: khách hàng - sản phẩm - danh mục
MATCH (c:Customer {dataset: $dataset})-[r:VIEWED|PURCHASED|REVIEWED]->(p:Product)-[b:BELONGS_TO]->(cat:Category)
RETURN c, r, p, b, cat LIMIT 150;

// N-B02 Danh sách laptop, giá giảm dần
MATCH (p:Product {dataset: $dataset})-[:BELONGS_TO]->(:Category {name: 'Laptop'})
RETURN p.sqlId AS id, p.name AS ten, p.price AS gia, p.brand AS hang
ORDER BY gia DESC;

// N-B03 Lọc theo khoảng giá + phân trang (trang 2, mỗi trang 5 sản phẩm), dùng range index product_price
MATCH (p:Product {dataset: $dataset})
WHERE p.price >= 10000000 AND p.price <= 30000000
RETURN p.sqlId AS id, p.name AS ten, p.price AS gia
ORDER BY gia ASC SKIP 5 LIMIT 5;

// N-B04 Tìm sản phẩm theo tên (text index product_name_text)
MATCH (p:Product {dataset: $dataset}) WHERE p.name CONTAINS 'Galaxy'
RETURN p.sqlId AS id, p.name AS ten, p.price AS gia ORDER BY ten;

// N-B05 Tạo node mới + 2 quan hệ (MERGE để chạy lại không tạo trùng)
MATCH (cat:Category {dataset: $dataset, name: 'Phụ kiện'}), (b:Brand {dataset: $dataset, name: 'Apple'})
MERGE (p:Product {dataset: $dataset, sqlId: 1000})
  ON CREATE SET p.name = 'AirPods Pro 3', p.price = 6490000, p.available = true, p.categoryId = 4, p.brand = 'Apple'
MERGE (p)-[:BELONGS_TO]->(cat)
MERGE (p)-[:MADE_BY]->(b)
RETURN p, cat, b;

// N-B06 Tạo quan hệ: khách 4 xem và mua sản phẩm mới
MATCH (c:Customer {dataset: $dataset, sqlId: 4}), (p:Product {dataset: $dataset, sqlId: 1000})
MERGE (c)-[v:VIEWED]->(p) SET v.lastViewedAt = timestamp()
MERGE (c)-[o:PURCHASED]->(p) ON CREATE SET o.quantity = 1, o.orderCount = 1
RETURN c.name AS khach, type(v) AS qh1, type(o) AS qh2, p.name AS san_pham;

// N-B07 Sửa thuộc tính: giảm giá sản phẩm và tăng số lượng mua
MATCH (c:Customer {dataset: $dataset, sqlId: 4})-[o:PURCHASED]->(p:Product {dataset: $dataset, sqlId: 1000})
SET p.price = 5990000, o.quantity = o.quantity + 1, o.orderCount = o.orderCount + 1
RETURN p.name, p.price, o.quantity, o.orderCount;

// N-B08 Xóa 1 quan hệ (khách hủy đơn -> bỏ PURCHASED)
MATCH (:Customer {dataset: $dataset, sqlId: 4})-[o:PURCHASED]->(:Product {dataset: $dataset, sqlId: 1000})
DELETE o RETURN count(*) AS da_xoa;

// N-B09 Xóa node cùng mọi quan hệ (DETACH DELETE)
MATCH (p:Product {dataset: $dataset, sqlId: 1000}) DETACH DELETE p RETURN count(*) AS da_xoa;

// N-B10 Số sản phẩm theo danh mục
MATCH (p:Product {dataset: $dataset})-[:BELONGS_TO]->(cat:Category)
RETURN cat.name AS danh_muc, count(p) AS so_san_pham ORDER BY so_san_pham DESC;

// N-B11 Những sản phẩm khách 4 đã mua / đã xem / đã đánh giá
MATCH (c:Customer {dataset: $dataset, sqlId: 4})-[r:VIEWED|PURCHASED|REVIEWED]->(p:Product)
RETURN type(r) AS hanh_dong, p.name AS san_pham, r.rating AS so_sao, r.quantity AS so_luong
ORDER BY hanh_dong, san_pham;

// N-B12 Khách hàng bị khóa (active = false) và số quan hệ của họ
MATCH (c:Customer {dataset: $dataset}) WHERE c.active = false
OPTIONAL MATCH (c)-[r]->()
RETURN c.sqlId AS id, c.name AS ten, count(r) AS so_quan_he;
