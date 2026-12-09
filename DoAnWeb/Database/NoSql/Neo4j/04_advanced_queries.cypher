// 04_advanced_queries.cypher - Truy vấn nâng cao Neo4j: gợi ý nhiều bước, độ tương đồng, đường đi ngắn nhất,
// đường đi độ dài thay đổi, subquery EXISTS/COUNT, centrality, PROFILE.
// Chạy sau 02_seed_data.cypher.
:param dataset => 'demo';

// N-A01 "Người mua sản phẩm này cũng mua" (2 bước quan hệ) cho Samsung Galaxy S25 Ultra (id 31 – có 3 khách mua)
MATCH (p:Product {dataset: $dataset, sqlId: 31})<-[:PURCHASED]-(other:Customer)-[:PURCHASED]->(rec:Product)
WHERE rec <> p
RETURN rec.sqlId AS id, rec.name AS goi_y, count(DISTINCT other) AS so_nguoi_mua_chung
ORDER BY so_nguoi_mua_chung DESC, id LIMIT 5;

// N-A02 Gợi ý cá nhân hóa - cùng công thức chấm điểm với website (Neo4jProductGraphRepository.cs):
// cùng danh mục sản phẩm đang xem +5, danh mục khách từng quan tâm +3,
// sản phẩm mà "người giống mình" đã xem +2 / đánh giá ≥4 sao +4 / mua +6. Loại sản phẩm đã mua.
:param customerId => 4;
:param productId => 21;
CALL {
  MATCH (:Product {dataset: $dataset, sqlId: $productId})-[:BELONGS_TO]->(:Category)<-[:BELONGS_TO]-(p:Product)
  RETURN p, 5.0 AS w
  UNION ALL
  MATCH (:Customer {dataset: $dataset, sqlId: $customerId})-[:VIEWED|PURCHASED|REVIEWED]->(seed:Product)
  WITH DISTINCT seed LIMIT 30
  MATCH (seed)-[:BELONGS_TO]->(:Category)<-[:BELONGS_TO]-(p:Product)
  RETURN p, 3.0 AS w
  UNION ALL
  MATCH (:Product {dataset: $dataset, sqlId: $productId})<-[a:VIEWED|PURCHASED|REVIEWED]-(peer:Customer)-[b:VIEWED|PURCHASED|REVIEWED]->(p:Product)
  WHERE peer.active AND peer.sqlId <> $customerId
    AND (type(a) <> 'REVIEWED' OR a.rating >= 4) AND (type(b) <> 'REVIEWED' OR b.rating >= 4)
  RETURN p, CASE type(b) WHEN 'PURCHASED' THEN 6.0 WHEN 'REVIEWED' THEN 4.0 ELSE 2.0 END AS w
}
WITH p, sum(w) AS diem
WHERE p.sqlId <> $productId AND p.available
  AND NOT EXISTS { MATCH (:Customer {dataset: $dataset, sqlId: $customerId})-[:PURCHASED]->(p) }
RETURN p.sqlId AS id, p.name AS goi_y, diem ORDER BY diem DESC, id LIMIT 8;

// N-A03 Khách hàng tương tự khách 4 theo độ tương đồng Jaccard trên tập sản phẩm đã tương tác
MATCH (me:Customer {dataset: $dataset, sqlId: 4})-[:VIEWED|PURCHASED]->(p:Product)<-[:VIEWED|PURCHASED]-(other:Customer)
WITH me, other, count(DISTINCT p) AS chung
MATCH (me)-[:VIEWED|PURCHASED]->(a:Product) WITH me, other, chung, count(DISTINCT a) AS cua_toi
MATCH (other)-[:VIEWED|PURCHASED]->(b:Product)
WITH other, chung, cua_toi, count(DISTINCT b) AS cua_ho
RETURN other.name AS khach_tuong_tu, chung AS sp_chung,
       round(1.0 * chung / (cua_toi + cua_ho - chung), 3) AS jaccard
ORDER BY jaccard DESC LIMIT 5;

// N-A04 Đường đi ngắn nhất giữa 2 khách hàng qua các sản phẩm đã xem hoặc đã mua (truy vết kết nối)
MATCH (a:Customer {dataset: $dataset, sqlId: 4}), (b:Customer {dataset: $dataset, sqlId: 8})
MATCH path = shortestPath((a)-[:PURCHASED|VIEWED*..12]-(b))
RETURN path, length(path) AS so_buoc,
       [n IN nodes(path) | coalesce(n.name, toString(n.sqlId))] AS cac_node;

// N-A05 Đường đi độ dài thay đổi: các sản phẩm khác danh mục mà khách 4 "chạm tới" trong ≤ 4 bước
MATCH (me:Customer {dataset: $dataset, sqlId: 4})-[:VIEWED|PURCHASED*1..4]-(p:Product)
WHERE NOT (me)-[:VIEWED|PURCHASED]->(p)
WITH DISTINCT p
MATCH (p)-[:BELONGS_TO]->(cat:Category)
RETURN cat.name AS danh_muc, collect(p.name)[0..5] AS vi_du, count(p) AS so_san_pham
ORDER BY so_san_pham DESC;

// N-A06 Thống kê theo danh mục: số khách mua, tổng số lượng, sao trung bình, lượt xem (CALL subquery + COUNT subquery)
MATCH (cat:Category {dataset: $dataset})
CALL {
  WITH cat
  OPTIONAL MATCH (cat)<-[:BELONGS_TO]-(:Product)<-[o:PURCHASED]-(c:Customer)
  RETURN count(DISTINCT c) AS so_khach_mua, coalesce(sum(o.quantity), 0) AS tong_so_luong
}
CALL {
  WITH cat
  OPTIONAL MATCH (cat)<-[:BELONGS_TO]-(:Product)<-[r:REVIEWED]-()
  RETURN round(avg(r.rating), 2) AS sao_tb
}
RETURN cat.name AS danh_muc, so_khach_mua, tong_so_luong, sao_tb,
       COUNT { (cat)<-[:BELONGS_TO]-(:Product)<-[:VIEWED]-() } AS luot_xem
ORDER BY tong_so_luong DESC;

// N-A07 Thương hiệu yêu thích của từng khách (gom theo Brand qua 2 bước quan hệ)
MATCH (c:Customer {dataset: $dataset})-[r:VIEWED|PURCHASED]->(:Product)-[:MADE_BY]->(b:Brand)
WITH c, b, sum(CASE type(r) WHEN 'PURCHASED' THEN 3 ELSE 1 END) AS diem
ORDER BY diem DESC
WITH c, collect({hang: b.name, diem: diem})[0] AS top
RETURN c.name AS khach, top.hang AS thuong_hieu_yeu_thich, top.diem AS diem ORDER BY khach;

// N-A08 Degree centrality: sản phẩm có nhiều kết nối nhất (xem + mua + đánh giá)
MATCH (p:Product {dataset: $dataset})
RETURN p.name AS san_pham,
       COUNT { (p)<-[:VIEWED]-() } AS xem,
       COUNT { (p)<-[:PURCHASED]-() } AS mua,
       COUNT { (p)<-[:REVIEWED]-() } AS danh_gia,
       COUNT { (p)<-[]-(:Customer) } AS tong_ket_noi
ORDER BY tong_ket_noi DESC LIMIT 10;

// N-A09 Sản phẩm được xem nhiều nhưng chưa ai mua (cơ hội khuyến mãi) - EXISTS subquery
MATCH (p:Product {dataset: $dataset})<-[:VIEWED]-(c:Customer)
WHERE NOT EXISTS { (p)<-[:PURCHASED]-(:Customer) }
RETURN p.name AS san_pham, p.price AS gia, count(c) AS luot_xem
ORDER BY luot_xem DESC LIMIT 10;

// N-A10 Cặp sản phẩm hay được xem cùng nhau bởi cùng một khách (market basket)
MATCH (p1:Product {dataset: $dataset})<-[:VIEWED]-(c:Customer)-[:VIEWED]->(p2:Product)
WHERE p1.sqlId < p2.sqlId
RETURN p1.name AS sp1, p2.name AS sp2, count(c) AS so_khach
ORDER BY so_khach DESC LIMIT 10;

// N-A11 Khách hàng đánh giá thấp (≤ 2 sao) và các sản phẩm cùng danh mục để chăm sóc lại
MATCH (c:Customer {dataset: $dataset})-[r:REVIEWED]->(p:Product)-[:BELONGS_TO]->(cat:Category)
WHERE r.rating <= 2
MATCH (cat)<-[:BELONGS_TO]-(alt:Product) WHERE alt <> p AND alt.available
WITH c, p, r, alt ORDER BY alt.price DESC
RETURN c.name AS khach, p.name AS sp_bi_che, r.rating AS sao, collect(alt.name)[0..3] AS de_xuat_thay_the;

// (Tùy chọn) PageRank bằng Graph Data Science - chỉ chạy được nếu đã cài plugin GDS:
// CALL gds.graph.project('demoGraph', ['Customer','Product'], {VIEWED:{orientation:'UNDIRECTED'}, PURCHASED:{orientation:'UNDIRECTED'}});
// CALL gds.pageRank.stream('demoGraph') YIELD nodeId, score
// RETURN gds.util.asNode(nodeId).name AS node, round(score, 3) AS pagerank ORDER BY pagerank DESC LIMIT 10;

// N-A12 PROFILE: xem kế hoạch thực thi (NodeUniqueIndexSeek nhờ constraint, không quét toàn bộ node)
PROFILE
MATCH (p:Product {dataset: $dataset, sqlId: 21})<-[:PURCHASED]-(:Customer)-[:PURCHASED]->(rec:Product)
RETURN rec.name, count(*) AS n ORDER BY n DESC;
