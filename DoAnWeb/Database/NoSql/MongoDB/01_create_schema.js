// 01_create_schema.js - Tạo collection, schema validation ($jsonSchema) và index.
// Chạy: mongosh "mongodb://127.0.0.1:27017/DoAnWebFeedback" 01_create_schema.js
// An toàn khi chạy lại: không xóa dữ liệu, chỉ tạo mới hoặc cập nhật validator/index.
// validationLevel 'moderate': document cũ không hợp lệ vẫn giữ nguyên, mọi lần ghi mới phải hợp lệ.

const common = {
    productId:      { bsonType: 'int', minimum: 1, description: 'Id sản phẩm trong tb_SanPham (SQL Server)' },
    customerId:     { bsonType: ['int', 'null'], minimum: 1, description: 'Id tài khoản SQL; không có với khách vãng lai' },
    authorName:     { bsonType: ['string', 'null'], maxLength: 100 },
    email:          { bsonType: ['string', 'null'], maxLength: 200 },
    guestOwnerHash: { bsonType: ['string', 'null'] },
    content:        { bsonType: 'string', minLength: 1, maxLength: 2000 },
    createdAt:      { bsonType: 'date' },
    updatedAt:      { bsonType: 'date' },
    isVisible:      { bsonType: 'bool' },
    isDeleted:      { bsonType: 'bool' }
};
const required = ['productId', 'content', 'createdAt', 'isVisible', 'isDeleted'];

const schemas = {
    product_reviews: {
        $jsonSchema: {
            bsonType: 'object', required: required,
            properties: Object.assign({}, common, {
                // null được phép vì đánh giá cũ chuyển từ SQL có thể không có số sao
                rating: { bsonType: ['int', 'null'], minimum: 1, maximum: 5 },
                legacySqlReviewId: { bsonType: ['int', 'null'] }
            })
        }
    },
    product_comments: {
        $jsonSchema: { bsonType: 'object', required: required, properties: common }
    }
};

const existing = db.getCollectionNames();
for (const name of Object.keys(schemas)) {
    if (existing.includes(name)) {
        db.runCommand({ collMod: name, validator: schemas[name], validationLevel: 'moderate', validationAction: 'error' });
        print('Cập nhật validator: ' + name);
    } else {
        db.createCollection(name, { validator: schemas[name], validationLevel: 'moderate', validationAction: 'error' });
        print('Tạo collection: ' + name);
    }
}
if (!existing.includes('feedback_migrations')) db.createCollection('feedback_migrations');

// Index dùng bởi website (giống init.js) - theo quy tắc ESR: Equality -> Sort -> Range
db.product_reviews.createIndex({ productId: 1, isDeleted: 1, isVisible: 1, createdAt: -1, _id: -1 }, { name: 'reviews_product_date' });
db.product_reviews.createIndex({ productId: 1, rating: 1 }, { name: 'reviews_product_rating' });
db.product_reviews.createIndex({ customerId: 1 }, { name: 'reviews_customer' });
db.product_reviews.createIndex({ legacySqlReviewId: 1 },
    { name: 'reviews_legacy_sql_id', unique: true, partialFilterExpression: { legacySqlReviewId: { $type: 'int' } } });
db.product_comments.createIndex({ productId: 1, isDeleted: 1, isVisible: 1, createdAt: -1, _id: -1 }, { name: 'comments_product_date' });
db.product_comments.createIndex({ customerId: 1 }, { name: 'comments_customer' });

// Index bổ sung cho truy vấn nâng cao (text search tiếng Việt không dấu dùng language 'none')
db.product_reviews.createIndex({ content: 'text' }, { name: 'reviews_content_text', default_language: 'none' });
db.product_comments.createIndex({ content: 'text' }, { name: 'comments_content_text', default_language: 'none' });

// Kiểm tra
printjson(db.getCollectionInfos({ name: 'product_reviews' })[0].options.validator.$jsonSchema.required);
printjson(db.product_reviews.getIndexes().map(i => i.name));
printjson(db.product_comments.getIndexes().map(i => i.name));

// Thử chèn document sai schema -> phải bị từ chối (rating = 9)
try {
    db.product_reviews.insertOne({ productId: NumberInt(1), content: 'test', rating: NumberInt(9), createdAt: new Date(), isVisible: true, isDeleted: false });
    print('LỖI: document sai schema vẫn được chèn!');
} catch (e) {
    print('OK - schema validation đã chặn document sai: ' + e.codeName);
}
