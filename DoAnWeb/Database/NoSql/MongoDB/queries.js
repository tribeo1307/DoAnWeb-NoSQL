// Replace sampleProductId with an existing tb_SanPham.Id before running the queries.
if (typeof sampleProductId !== 'number' || !Number.isInteger(sampleProductId) || sampleProductId <= 0) {
    throw new Error('Set sampleProductId to an existing SQL product ID.');
}
const visible = { productId: sampleProductId, isVisible: true, isDeleted: false };
printjson(db.product_reviews.find(visible).sort({ createdAt: -1, _id: -1 }).limit(5).toArray());
printjson(db.product_reviews.find({ ...visible, rating: 5 }).toArray());
printjson(db.product_comments.find({ ...visible, content: /sản phẩm/i }).sort({ createdAt: -1, _id: -1 }).limit(5).toArray());
printjson(db.product_reviews.aggregate([
    { $match: visible },
    { $group: { _id: '$productId', count: { $sum: 1 }, averageRating: { $avg: '$rating' } } }
]).toArray());
printjson(db.product_reviews.aggregate([
    { $match: visible },
    { $group: { _id: '$rating', count: { $sum: 1 } } },
    { $sort: { _id: -1 } }
]).toArray());
printjson(db.product_reviews.getIndexes());
printjson(db.feedback_migrations.find({ _id: 'sql_reviews_v1:product:' + sampleProductId }).toArray());
