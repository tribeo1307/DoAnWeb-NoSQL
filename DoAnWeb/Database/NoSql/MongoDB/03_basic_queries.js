// 03_basic_queries.js - Truy vấn cơ bản: thêm, sửa, xóa, tìm theo điều kiện, sắp xếp, phân trang.
// Chạy sau 02_seed_data.js:  mongosh "mongodb://127.0.0.1:27017/DoAnWebFeedback" 03_basic_queries.js
// Có thể chạy từng khối trong tab mongosh của MongoDB Compass để chụp ảnh minh chứng.
var visible = { isVisible: true, isDeleted: false };
var show = (title, value) => { print('\n=== ' + title + ' ==='); printjson(value); };

// M-B01 (Create) Khách hàng Nguyễn Văn An (customerId 4) gửi đánh giá mới cho iPhone 17 Pro (productId 21)
const ins = db.product_reviews.insertOne({
    productId: NumberInt(21), customerId: NumberInt(4), authorName: 'Nguyễn Văn An',
    content: 'Camera chụp đêm rất đẹp, sạc nhanh.', rating: NumberInt(5),
    createdAt: new Date(), updatedAt: new Date(), isVisible: true, isDeleted: false, seedTag: 'demo-query'
});
show('M-B01 insertOne', ins);
const newId = ins.insertedId;

// M-B02 (Read) Đọc lại document vừa thêm theo _id
show('M-B02 findOne theo _id', db.product_reviews.findOne({ _id: newId }));

// M-B03 (Update) Khách sửa nội dung và số sao ($set)
show('M-B03 updateOne', db.product_reviews.updateOne(
    { _id: newId, isDeleted: false },
    { $set: { content: 'Camera đẹp, sạc nhanh, nhưng hơi nóng khi quay 4K.', rating: NumberInt(4), updatedAt: new Date() } }));

// M-B04 (Delete mềm) Website không xóa cứng: đặt isDeleted = true để ẩn khỏi mọi truy vấn
show('M-B04 xóa mềm', db.product_reviews.updateOne({ _id: newId },
    { $set: { isDeleted: true, isVisible: false, updatedAt: new Date() } }));

// M-B05 (Delete cứng) Dọn document thử nghiệm
show('M-B05 deleteMany', db.product_reviews.deleteMany({ seedTag: 'demo-query' }));

// M-B06 Tìm đánh giá 5 sao đang hiển thị, mới nhất trước
show('M-B06 đánh giá 5 sao', db.product_reviews.find({ ...visible, rating: 5 },
    { _id: 0, productId: 1, authorName: 1, rating: 1, content: 1, createdAt: 1 }).sort({ createdAt: -1 }).limit(5).toArray());

// M-B07 Tìm theo khoảng: đánh giá thấp (1-2 sao) trong tháng 10/2026 để chăm sóc khách hàng
show('M-B07 đánh giá 1-2 sao tháng 10', db.product_reviews.find({
    ...visible, rating: { $gte: 1, $lte: 2 },
    createdAt: { $gte: ISODate('2026-10-01T00:00:00Z'), $lt: ISODate('2026-11-01T00:00:00Z') }
}, { _id: 0, productId: 1, authorName: 1, rating: 1, content: 1 }).toArray());

// M-B08 Tìm theo từ khóa (regex, không phân biệt hoa thường) - giống ô tìm kiếm trên trang quản lý phản hồi
show('M-B08 bình luận có chữ "bảo hành"', db.product_comments.find({ ...visible, content: /bảo hành/i },
    { _id: 0, productId: 1, authorName: 1, content: 1 }).toArray());

// M-B09 Phân trang: trang 2, mỗi trang 5 đánh giá (skip/limit giống website)
const page = 2, pageSize = 5;
show('M-B09 phân trang trang ' + page, db.product_reviews.find(visible, { _id: 0, productId: 1, rating: 1, createdAt: 1 })
    .sort({ createdAt: -1, _id: -1 }).skip((page - 1) * pageSize).limit(pageSize).toArray());

// M-B10 Đếm: số đánh giá đang hiển thị / bị ẩn / bị xóa
show('M-B10 đếm theo trạng thái', {
    hienThi: db.product_reviews.countDocuments(visible),
    biAn: db.product_reviews.countDocuments({ isVisible: false, isDeleted: false }),
    daXoa: db.product_reviews.countDocuments({ isDeleted: true })
});

// M-B11 Quản trị viên ẩn hàng loạt bình luận mẫu của khách vãng lai (updateMany), rồi hiện lại
show('M-B11 updateMany (ẩn) rồi khôi phục', [
    db.product_comments.updateMany({ customerId: { $exists: false }, isVisible: true, seedTag: 'demo-v1' },
        { $set: { isVisible: false, hiddenBy: 'demo' } }),
    db.product_comments.updateMany({ hiddenBy: 'demo' }, { $set: { isVisible: true }, $unset: { hiddenBy: '' } })
]);

// M-B12 Lấy danh sách đánh giá của khách 4 – Nguyễn Văn An (dùng index reviews_customer)
show('M-B12 đánh giá của khách 4', db.product_reviews.find({ customerId: 4, isDeleted: false },
    { _id: 0, productId: 1, rating: 1, content: 1 }).sort({ createdAt: -1 }).toArray());
