// 04_advanced_queries.js - Truy vấn nâng cao: aggregation pipeline ($group, $bucket, $facet, $lookup, $unwind),
// text search, cập nhật nguyên tử, explain() chứng minh dùng index.
// Chạy: mongosh "mongodb://127.0.0.1:27017/DoAnWebFeedback" 04_advanced_queries.js
var visible = { isVisible: true, isDeleted: false };
var show = (title, value) => { print('\n=== ' + title + ' ==='); printjson(value); };

// M-A01 Thống kê theo sản phẩm: số đánh giá, điểm trung bình, top 10 sản phẩm được đánh giá cao nhất (có ≥2 đánh giá)
show('M-A01 top sản phẩm theo điểm trung bình', db.product_reviews.aggregate([
    { $match: { ...visible, rating: { $ne: null } } },
    { $group: { _id: '$productId', soDanhGia: { $sum: 1 }, diemTB: { $avg: '$rating' } } },
    { $match: { soDanhGia: { $gte: 2 } } },
    { $project: { _id: 0, productId: '$_id', soDanhGia: 1, diemTB: { $round: ['$diemTB', 2] } } },
    { $sort: { diemTB: -1, soDanhGia: -1 } },
    { $limit: 10 }
]).toArray());

// M-A02 Phân bố số sao toàn shop (dùng cho biểu đồ thống kê)
show('M-A02 phân bố số sao', db.product_reviews.aggregate([
    { $match: { ...visible, rating: { $ne: null } } },
    { $group: { _id: '$rating', soLuong: { $sum: 1 } } },
    { $sort: { _id: -1 } }
]).toArray());

// M-A03 $facet: một lần truy vấn trả về đồng thời tổng quan, phân bố sao và 3 đánh giá mới nhất của 1 sản phẩm
const productId = db.product_reviews.aggregate([{ $match: visible }, { $group: { _id: '$productId', n: { $sum: 1 } } },
    { $sort: { n: -1 } }, { $limit: 1 }]).toArray()[0]._id;
show('M-A03 $facet cho productId ' + productId, db.product_reviews.aggregate([
    { $match: { ...visible, productId: productId } },
    { $facet: {
        tongQuan: [{ $group: { _id: null, soDanhGia: { $sum: 1 }, diemTB: { $avg: '$rating' } } }, { $project: { _id: 0 } }],
        phanBoSao: [{ $group: { _id: '$rating', n: { $sum: 1 } } }, { $sort: { _id: -1 } }],
        moiNhat: [{ $sort: { createdAt: -1 } }, { $limit: 3 }, { $project: { _id: 0, authorName: 1, rating: 1, content: 1 } }]
    } }
]).toArray());

// M-A04 $bucket: thống kê số đánh giá theo nhóm thời gian (tháng 9, 10, 11/2026)
show('M-A04 đánh giá theo tháng ($bucket)', db.product_reviews.aggregate([
    { $match: visible },
    { $bucket: {
        groupBy: '$createdAt',
        boundaries: [ISODate('2026-09-01'), ISODate('2026-10-01'), ISODate('2026-11-01'), ISODate('2026-12-01')],
        default: 'Khác',
        output: { soDanhGia: { $sum: 1 }, diemTB: { $avg: '$rating' } }
    } }
]).toArray());

// M-A05 $lookup + $unwind: với mỗi sản phẩm có đánh giá ≤ 3 sao, nối các bình luận/câu hỏi của sản phẩm đó
show('M-A05 $lookup đánh giá thấp + bình luận cùng sản phẩm', db.product_reviews.aggregate([
    { $match: { ...visible, rating: { $lte: 3 } } },
    { $lookup: {
        from: 'product_comments',
        let: { pid: '$productId' },
        pipeline: [
            { $match: { $expr: { $eq: ['$productId', '$$pid'] }, isVisible: true, isDeleted: false } },
            { $project: { _id: 0, authorName: 1, content: 1 } }
        ],
        as: 'binhLuan'
    } },
    { $unwind: { path: '$binhLuan', preserveNullAndEmptyArrays: true } },
    { $project: { _id: 0, productId: 1, rating: 1, danhGia: '$content', binhLuan: '$binhLuan.content' } },
    { $limit: 10 }
]).toArray());

// M-A06 Khách hàng tích cực nhất: gộp đánh giá + bình luận bằng $unionWith rồi $group
show('M-A06 top khách hàng tương tác', db.product_reviews.aggregate([
    { $match: { ...visible, customerId: { $type: 'int' } } },
    { $project: { customerId: 1, authorName: 1, loai: { $literal: 'review' } } },
    { $unionWith: { coll: 'product_comments', pipeline: [
        { $match: { isVisible: true, isDeleted: false, customerId: { $type: 'int' } } },
        { $project: { customerId: 1, authorName: 1, loai: { $literal: 'comment' } } }] } },
    { $group: { _id: '$customerId', ten: { $first: '$authorName' }, tong: { $sum: 1 },
        danhGia: { $sum: { $cond: [{ $eq: ['$loai', 'review'] }, 1, 0] } },
        binhLuan: { $sum: { $cond: [{ $eq: ['$loai', 'comment'] }, 1, 0] } } } },
    { $sort: { tong: -1 } }, { $limit: 5 }
]).toArray());

// M-A07 Text search: tìm đánh giá nói về "pin" hoặc "nóng", xếp theo độ liên quan (textScore)
show('M-A07 $text search', db.product_reviews.find(
    { $text: { $search: 'pin nóng' }, ...visible },
    { _id: 0, productId: 1, rating: 1, content: 1, score: { $meta: 'textScore' } }
).sort({ score: { $meta: 'textScore' } }).limit(5).toArray());

// M-A08 Cập nhật nguyên tử findOneAndUpdate + $inc + $push: quản trị viên trả lời một bình luận
// (thêm phần tử vào mảng lồng nhau 'replies' và tăng bộ đếm trong cùng một thao tác)
const target = db.product_comments.findOne({ ...visible, seedTag: 'demo-v1' }, { _id: 1 });
show('M-A08 findOneAndUpdate $push/$inc', db.product_comments.findOneAndUpdate(
    { _id: target._id },
    { $push: { replies: { by: 'Quản trị viên', content: 'Shop đã liên hệ qua email, cảm ơn bạn!', at: new Date() } },
      $inc: { replyCount: 1 }, $set: { updatedAt: new Date() } },
    { returnDocument: 'after', projection: { _id: 0, content: 1, replies: 1, replyCount: 1 } }));
db.product_comments.updateOne({ _id: target._id }, { $unset: { replies: '', replyCount: '' } }); // trả lại như cũ

// M-A09 explain(): chứng minh truy vấn trang chi tiết sản phẩm dùng index (IXSCAN), không quét toàn bộ (COLLSCAN)
const plan = db.product_reviews.find({ productId: productId, isDeleted: false, isVisible: true })
    .sort({ createdAt: -1, _id: -1 }).limit(5).explain('executionStats');
const stage = JSON.stringify(plan.queryPlanner.winningPlan);
show('M-A09 explain()', {
    dungIndex: stage.includes('IXSCAN') ? 'IXSCAN - reviews_product_date' : 'COLLSCAN',
    soKeyDaDuyet: plan.executionStats.totalKeysExamined,
    soDocDaDoc: plan.executionStats.totalDocsExamined,
    soKetQua: plan.executionStats.nReturned,
    thoiGianMs: plan.executionStats.executionTimeMillis
});

// M-A10 So sánh khi không có index phù hợp: ép dùng $natural -> COLLSCAN
const planNoIndex = db.product_reviews.find({ productId: productId, isDeleted: false, isVisible: true })
    .hint({ $natural: 1 }).explain('executionStats');
show('M-A10 explain() không index', {
    stage: JSON.stringify(planNoIndex.queryPlanner.winningPlan).includes('COLLSCAN') ? 'COLLSCAN' : 'khác',
    soDocDaDoc: planNoIndex.executionStats.totalDocsExamined,
    soKetQua: planNoIndex.executionStats.nReturned
});
