// Run with mongosh against the configured database. No existing data is removed.
db.product_reviews.createIndex(
    { productId: 1, isDeleted: 1, isVisible: 1, createdAt: -1, _id: -1 },
    { name: 'reviews_product_date' }
);
db.product_reviews.createIndex({ productId: 1, rating: 1 }, { name: 'reviews_product_rating' });
db.product_reviews.createIndex({ customerId: 1 }, { name: 'reviews_customer' });
db.product_reviews.createIndex(
    { legacySqlReviewId: 1 },
    { name: 'reviews_legacy_sql_id', unique: true, partialFilterExpression: { legacySqlReviewId: { $type: 'int' } } }
);
db.product_comments.createIndex(
    { productId: 1, isDeleted: 1, isVisible: 1, createdAt: -1, _id: -1 },
    { name: 'comments_product_date' }
);
db.product_comments.createIndex({ customerId: 1 }, { name: 'comments_customer' });
print('MongoDB feedback indexes ready.');
