// 02_seed_data.cypher - Tạo node và quan hệ mẫu.
// Dataset riêng 'demo' để worker đồng bộ của website (dataset 'doanweb') không xóa mất dữ liệu demo.
// Chạy trong Neo4j Browser (bật 'Enable multi statement query editor') hoặc:
//   cypher-shell -u neo4j -p <mật khẩu> -f 02_seed_data.cypher
:param dataset => 'demo';

// Xóa dữ liệu demo cũ để chạy lại được nhiều lần
MATCH (n {dataset: $dataset}) DETACH DELETE n;

// ---- TẠO NODE ----
// 4 Category
UNWIND [{id: 1, name: "Điện thoại"}, {id: 2, name: "Laptop"}, {id: 3, name: "Tablet"}, {id: 4, name: "Phụ kiện"}] AS row
CREATE (:Category {dataset: $dataset, sqlId: row.id, name: row.name});
// Brand (node mở rộng, chỉ có trong dataset demo)
UNWIND ["Anker", "Apple", "Asus", "Dell", "Lenovo", "OPPO", "Samsung", "Sony", "Xiaomi"] AS b
CREATE (:Brand {dataset: $dataset, name: b});
// 48 Product
UNWIND [
  {id: 20, name: "iPhone 17", price: 21990000, cat: 1, brand: "Apple"},
  {id: 21, name: "iPhone 17 Pro", price: 28990000, cat: 1, brand: "Apple"},
  {id: 22, name: "iPhone 17 Pro Max", price: 32990000, cat: 1, brand: "Apple"},
  {id: 23, name: "iPhone Air", price: 18990000, cat: 1, brand: "Apple"},
  {id: 24, name: "OPPO Find N5", price: 34990000, cat: 1, brand: "OPPO"},
  {id: 25, name: "OPPO Find N3 Flip", price: 19990000, cat: 1, brand: "OPPO"},
  {id: 26, name: "OPPO Find X8 Pro", price: 25990000, cat: 1, brand: "OPPO"},
  {id: 27, name: "OPPO Reno12 Pro", price: 12990000, cat: 1, brand: "OPPO"},
  {id: 28, name: "Samsung Galaxy A56", price: 9990000, cat: 1, brand: "Samsung"},
  {id: 29, name: "Samsung Galaxy Z Flip7", price: 26990000, cat: 1, brand: "Samsung"},
  {id: 30, name: "Samsung Galaxy Z Fold7", price: 41990000, cat: 1, brand: "Samsung"},
  {id: 31, name: "Samsung Galaxy S25 Ultra", price: 29990000, cat: 1, brand: "Samsung"},
  {id: 32, name: "Xiaomi 15", price: 17990000, cat: 1, brand: "Xiaomi"},
  {id: 33, name: "Xiaomi 15 Ultra", price: 24990000, cat: 1, brand: "Xiaomi"},
  {id: 34, name: "Xiaomi Redmi 15", price: 4590000, cat: 1, brand: "Xiaomi"},
  {id: 35, name: "Xiaomi Redmi Note 14 Pro+", price: 13990000, cat: 1, brand: "Xiaomi"},
  {id: 36, name: "Asus ROG Zephyrus G16", price: 43990000, cat: 2, brand: "Asus"},
  {id: 37, name: "Asus TUF Gaming F16", price: 26990000, cat: 2, brand: "Asus"},
  {id: 38, name: "Asus VivoBook S 14", price: 17990000, cat: 2, brand: "Asus"},
  {id: 39, name: "Asus ZenBook Duo", price: 73990000, cat: 2, brand: "Asus"},
  {id: 40, name: "Dell Alienware 16", price: 85990000, cat: 2, brand: "Dell"},
  {id: 41, name: "Dell Inspiron 16", price: 24990000, cat: 2, brand: "Dell"},
  {id: 42, name: "Dell Latitude 7350", price: 23990000, cat: 2, brand: "Dell"},
  {id: 43, name: "Dell XPS 13", price: 38990000, cat: 2, brand: "Dell"},
  {id: 44, name: "Lenovo LOQ 15", price: 25990000, cat: 2, brand: "Lenovo"},
  {id: 45, name: "Lenovo Legion Pro 7", price: 55990000, cat: 2, brand: "Lenovo"},
  {id: 46, name: "Lenovo ThinkBook 16", price: 21990000, cat: 2, brand: "Lenovo"},
  {id: 47, name: "Lenovo ThinkPad X1", price: 42990000, cat: 2, brand: "Lenovo"},
  {id: 48, name: "MacBook Air M1 2020", price: 16990000, cat: 2, brand: "Apple"},
  {id: 49, name: "MacBook Air M2 2022", price: 22990000, cat: 2, brand: "Apple"},
  {id: 50, name: "MacBook Air M4", price: 32990000, cat: 2, brand: "Apple"},
  {id: 51, name: "MacBook Pro M4", price: 43990000, cat: 2, brand: "Apple"},
  {id: 52, name: "iPad Air 6", price: 15990000, cat: 3, brand: "Apple"},
  {id: 53, name: "iPad Air M3", price: 20990000, cat: 3, brand: "Apple"},
  {id: 54, name: "iPad Pro M4", price: 28990000, cat: 3, brand: "Apple"},
  {id: 55, name: "iPad Mini 7", price: 14990000, cat: 3, brand: "Apple"},
  {id: 56, name: "Samsung Galaxy Tab A9+", price: 5490000, cat: 3, brand: "Samsung"},
  {id: 57, name: "Samsung Galaxy Tab A9", price: 3490000, cat: 3, brand: "Samsung"},
  {id: 58, name: "Samsung Galaxy Tab S11 Ultra", price: 27990000, cat: 3, brand: "Samsung"},
  {id: 59, name: "Samsung Galaxy Tab S6 Lite", price: 7990000, cat: 3, brand: "Samsung"},
  {id: 60, name: "Lenovo Tab 4G", price: 3950000, cat: 3, brand: "Lenovo"},
  {id: 61, name: "Lenovo Tab Plus", price: 5590000, cat: 3, brand: "Lenovo"},
  {id: 62, name: "Xiaomi Pad 7 Pro", price: 10990000, cat: 3, brand: "Xiaomi"},
  {id: 63, name: "Xiaomi Redmi Pad 2", price: 5490000, cat: 3, brand: "Xiaomi"},
  {id: 64, name: "Xiaomi Redmi Pad Pro", price: 7490000, cat: 3, brand: "Xiaomi"},
  {id: 65, name: "Xiaomi Redmi Pad SE", price: 4590000, cat: 3, brand: "Xiaomi"},
  {id: 66, name: "Sạc dự phòng Anker 20K", price: 990000, cat: 4, brand: "Anker"},
  {id: 67, name: "Tai nghe Sony WH-1000XM6", price: 9990000, cat: 4, brand: "Sony"}
] AS row
CREATE (:Product {dataset: $dataset, sqlId: row.id, name: row.name, price: row.price, available: true, categoryId: row.cat, brand: row.brand});
// 10 Customer (khách 11 bị khóa: active=false)
UNWIND [{id: 4, name: "Nguyễn Văn An", active: true}, {id: 5, name: "Trần Thị Bình", active: true}, {id: 6, name: "Lê Minh Cường", active: true}, {id: 7, name: "Phạm Thị Dung", active: true}, {id: 8, name: "Hoàng Văn Em", active: true}, {id: 9, name: "Vũ Thị Giang", active: true}, {id: 10, name: "Đỗ Minh Hải", active: true}, {id: 11, name: "Bùi Thị Kiều", active: false}, {id: 12, name: "Ngô Văn Long", active: true}, {id: 13, name: "Đặng Thị Mai", active: true}] AS row
CREATE (:Customer {dataset: $dataset, sqlId: row.id, name: row.name, active: row.active});

// ---- TẠO QUAN HỆ ----
// (Product)-[:BELONGS_TO]->(Category)
MATCH (p:Product {dataset: $dataset}), (c:Category {dataset: $dataset}) WHERE p.categoryId = c.sqlId
CREATE (p)-[:BELONGS_TO]->(c);
// (Product)-[:MADE_BY]->(Brand)
MATCH (p:Product {dataset: $dataset}), (b:Brand {dataset: $dataset}) WHERE p.brand = b.name
CREATE (p)-[:MADE_BY]->(b);
// (Customer)-[:VIEWED {lastViewedAt: epoch ms, giống ứng dụng}]->(Product): 82 quan hệ
UNWIND [
  {c: 4, p: 20, at: 1789995578000},
  {c: 4, p: 21, at: 1789399002000},
  {c: 4, p: 26, at: 1789322497000},
  {c: 4, p: 27, at: 1788573846000},
  {c: 4, p: 30, at: 1793923318000},
  {c: 4, p: 32, at: 1788994468000},
  {c: 4, p: 34, at: 1791223007000},
  {c: 4, p: 66, at: 1792130156000},
  {c: 4, p: 67, at: 1792738673000},
  {c: 5, p: 23, at: 1789041010000},
  {c: 5, p: 45, at: 1790286619000},
  {c: 5, p: 47, at: 1792635504000},
  {c: 5, p: 49, at: 1789517117000},
  {c: 5, p: 50, at: 1794149589000},
  {c: 5, p: 66, at: 1793134101000},
  {c: 5, p: 67, at: 1790773578000},
  {c: 6, p: 22, at: 1788316000000},
  {c: 6, p: 24, at: 1791025909000},
  {c: 6, p: 28, at: 1790410674000},
  {c: 6, p: 30, at: 1788348310000},
  {c: 6, p: 31, at: 1788422218000},
  {c: 6, p: 40, at: 1793466713000},
  {c: 6, p: 41, at: 1792464360000},
  {c: 6, p: 42, at: 1789925026000},
  {c: 6, p: 43, at: 1791938849000},
  {c: 6, p: 45, at: 1793018265000},
  {c: 6, p: 47, at: 1791073573000},
  {c: 7, p: 20, at: 1788835753000},
  {c: 7, p: 28, at: 1788793781000},
  {c: 7, p: 32, at: 1791790709000},
  {c: 7, p: 54, at: 1790213691000},
  {c: 7, p: 56, at: 1794109153000},
  {c: 7, p: 58, at: 1789768059000},
  {c: 7, p: 59, at: 1788580069000},
  {c: 7, p: 66, at: 1788995017000},
  {c: 7, p: 67, at: 1789047861000},
  {c: 8, p: 32, at: 1789937078000},
  {c: 8, p: 36, at: 1792550538000},
  {c: 8, p: 38, at: 1793537425000},
  {c: 8, p: 42, at: 1794044593000},
  {c: 8, p: 44, at: 1792855967000},
  {c: 8, p: 48, at: 1793721950000},
  {c: 8, p: 49, at: 1794010854000},
  {c: 8, p: 50, at: 1794032486000},
  {c: 8, p: 56, at: 1792507857000},
  {c: 8, p: 60, at: 1790393507000},
  {c: 8, p: 64, at: 1793632751000},
  {c: 9, p: 20, at: 1788906494000},
  {c: 9, p: 27, at: 1788385923000},
  {c: 9, p: 31, at: 1792579961000},
  {c: 9, p: 42, at: 1789026659000},
  {c: 9, p: 52, at: 1792023872000},
  {c: 9, p: 55, at: 1788358912000},
  {c: 9, p: 62, at: 1789816280000},
  {c: 9, p: 64, at: 1790074384000},
  {c: 9, p: 65, at: 1792667565000},
  {c: 10, p: 39, at: 1788888847000},
  {c: 10, p: 40, at: 1788663297000},
  {c: 10, p: 42, at: 1793889801000},
  {c: 10, p: 43, at: 1793706011000},
  {c: 10, p: 49, at: 1789022057000},
  {c: 10, p: 56, at: 1790814736000},
  {c: 10, p: 67, at: 1791344589000},
  {c: 12, p: 20, at: 1791429516000},
  {c: 12, p: 22, at: 1788522581000},
  {c: 12, p: 23, at: 1789074097000},
  {c: 12, p: 27, at: 1790347618000},
  {c: 12, p: 28, at: 1792223560000},
  {c: 12, p: 29, at: 1792086787000},
  {c: 12, p: 31, at: 1793497409000},
  {c: 12, p: 35, at: 1789700216000},
  {c: 12, p: 45, at: 1793974123000},
  {c: 12, p: 66, at: 1791376458000},
  {c: 13, p: 22, at: 1790732592000},
  {c: 13, p: 27, at: 1791925748000},
  {c: 13, p: 41, at: 1790463811000},
  {c: 13, p: 52, at: 1792913412000},
  {c: 13, p: 60, at: 1789590563000},
  {c: 13, p: 61, at: 1788512894000},
  {c: 13, p: 62, at: 1788235412000},
  {c: 13, p: 66, at: 1789329227000},
  {c: 13, p: 67, at: 1790863199000}
] AS row
MATCH (c:Customer {dataset: $dataset, sqlId: row.c}), (p:Product {dataset: $dataset, sqlId: row.p})
CREATE (c)-[:VIEWED {lastViewedAt: row.at}]->(p);
// (Customer)-[:PURCHASED {quantity, orderCount}]->(Product): 25 quan hệ
UNWIND [
  {c: 4, p: 20, q: 1, o: 1},
  {c: 4, p: 21, q: 1, o: 1},
  {c: 4, p: 27, q: 1, o: 1},
  {c: 4, p: 30, q: 1, o: 1},
  {c: 4, p: 32, q: 1, o: 1},
  {c: 5, p: 23, q: 1, o: 1},
  {c: 6, p: 31, q: 1, o: 1},
  {c: 6, p: 42, q: 1, o: 1},
  {c: 7, p: 20, q: 1, o: 1},
  {c: 7, p: 54, q: 1, o: 1},
  {c: 7, p: 59, q: 1, o: 1},
  {c: 8, p: 42, q: 1, o: 1},
  {c: 8, p: 50, q: 1, o: 1},
  {c: 8, p: 64, q: 1, o: 1},
  {c: 9, p: 31, q: 1, o: 1},
  {c: 9, p: 55, q: 1, o: 1},
  {c: 10, p: 67, q: 2, o: 1},
  {c: 12, p: 22, q: 1, o: 1},
  {c: 12, p: 31, q: 1, o: 1},
  {c: 12, p: 66, q: 3, o: 1},
  {c: 13, p: 22, q: 1, o: 1},
  {c: 13, p: 41, q: 1, o: 1},
  {c: 13, p: 52, q: 1, o: 1},
  {c: 13, p: 60, q: 1, o: 1},
  {c: 13, p: 61, q: 1, o: 1}
] AS row
MATCH (c:Customer {dataset: $dataset, sqlId: row.c}), (p:Product {dataset: $dataset, sqlId: row.p})
CREATE (c)-[:PURCHASED {quantity: row.q, orderCount: row.o}]->(p);
// (Customer)-[:REVIEWED {reviewId, rating}]->(Product): 35 quan hệ
UNWIND [
  {c: 6, p: 30, r: 4, id: "demo-review-0"},
  {c: 6, p: 31, r: 4, id: "demo-review-1"},
  {c: 7, p: 59, r: 4, id: "demo-review-2"},
  {c: 12, p: 22, r: 1, id: "demo-review-3"},
  {c: 7, p: 59, r: 2, id: "demo-review-4"},
  {c: 13, p: 61, r: 4, id: "demo-review-5"},
  {c: 6, p: 31, r: 3, id: "demo-review-6"},
  {c: 7, p: 28, r: 5, id: "demo-review-7"},
  {c: 4, p: 27, r: 5, id: "demo-review-8"},
  {c: 10, p: 67, r: 5, id: "demo-review-9"},
  {c: 10, p: 43, r: 5, id: "demo-review-10"},
  {c: 4, p: 26, r: 5, id: "demo-review-11"},
  {c: 9, p: 31, r: 1, id: "demo-review-12"},
  {c: 7, p: 20, r: 4, id: "demo-review-13"},
  {c: 4, p: 32, r: 4, id: "demo-review-14"},
  {c: 9, p: 62, r: 3, id: "demo-review-15"},
  {c: 8, p: 38, r: 5, id: "demo-review-16"},
  {c: 4, p: 21, r: 5, id: "demo-review-17"},
  {c: 13, p: 60, r: 2, id: "demo-review-18"},
  {c: 6, p: 42, r: 1, id: "demo-review-19"},
  {c: 13, p: 41, r: 3, id: "demo-review-20"},
  {c: 7, p: 54, r: 3, id: "demo-review-21"},
  {c: 10, p: 56, r: 4, id: "demo-review-22"},
  {c: 13, p: 41, r: 5, id: "demo-review-23"},
  {c: 13, p: 22, r: 1, id: "demo-review-24"},
  {c: 12, p: 66, r: 5, id: "demo-review-25"},
  {c: 13, p: 27, r: 4, id: "demo-review-26"},
  {c: 12, p: 29, r: 4, id: "demo-review-27"},
  {c: 9, p: 52, r: 3, id: "demo-review-28"},
  {c: 5, p: 47, r: 3, id: "demo-review-29"},
  {c: 13, p: 52, r: 2, id: "demo-review-30"},
  {c: 12, p: 31, r: 5, id: "demo-review-31"},
  {c: 8, p: 64, r: 4, id: "demo-review-32"},
  {c: 12, p: 31, r: 5, id: "demo-review-33"},
  {c: 4, p: 30, r: 5, id: "demo-review-34"}
] AS row
MATCH (c:Customer {dataset: $dataset, sqlId: row.c}), (p:Product {dataset: $dataset, sqlId: row.p})
CREATE (c)-[:REVIEWED {reviewId: row.id, rating: row.r}]->(p);

// Kiểm tra: số node theo nhãn và số quan hệ theo loại
MATCH (n {dataset: $dataset}) RETURN labels(n)[0] AS label, count(*) AS nodes ORDER BY label;
MATCH ({dataset: $dataset})-[r]->() RETURN type(r) AS relationship, count(*) AS total ORDER BY relationship;
