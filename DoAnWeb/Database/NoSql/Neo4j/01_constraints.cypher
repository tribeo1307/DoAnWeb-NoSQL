// 01_constraints.cypher - Ràng buộc và index (chạy trước 02_seed_data.cypher).
// Website tự tạo 3 constraint đầu khi khởi động (Neo4jConnection.cs); chạy lại an toàn nhờ IF NOT EXISTS.
// Chạy trong Neo4j Browser (http://localhost:7474) hoặc: cypher-shell -u neo4j -p <mật khẩu> -f 01_constraints.cypher

// Mỗi node định danh bằng cặp (dataset, sqlId) -> không trùng trong cùng một dataset
CREATE CONSTRAINT doanweb_customer_key IF NOT EXISTS FOR (n:Customer) REQUIRE (n.dataset, n.sqlId) IS UNIQUE;
CREATE CONSTRAINT doanweb_product_key IF NOT EXISTS FOR (n:Product) REQUIRE (n.dataset, n.sqlId) IS UNIQUE;
CREATE CONSTRAINT doanweb_category_key IF NOT EXISTS FOR (n:Category) REQUIRE (n.dataset, n.sqlId) IS UNIQUE;
// Node mở rộng Brand (chỉ dùng trong dataset demo)
CREATE CONSTRAINT demo_brand_key IF NOT EXISTS FOR (n:Brand) REQUIRE (n.dataset, n.name) IS UNIQUE;

// Index phục vụ tìm kiếm / lọc
CREATE TEXT INDEX product_name_text IF NOT EXISTS FOR (p:Product) ON (p.name);
CREATE RANGE INDEX product_price IF NOT EXISTS FOR (p:Product) ON (p.price);

// Kiểm tra
SHOW CONSTRAINTS YIELD name, labelsOrTypes, properties, type;
SHOW INDEXES YIELD name, type, labelsOrTypes, properties, state;
