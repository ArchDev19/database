// MongoDB (non-relational): product reviews — flexible documents, validated schema.
db = db.getSiblingDB('store');

db.createCollection('reviews', {
  validator: {
    $jsonSchema: {
      bsonType: 'object',
      required: ['sku', 'rating', 'body', 'createdAt'],
      properties: {
        sku: { bsonType: 'string', pattern: '^[A-Z0-9-]{3,32}$' },
        rating: { bsonType: 'int', minimum: 1, maximum: 5 },
        body: { bsonType: 'string', maxLength: 2000 },
        tags: { bsonType: 'array', items: { bsonType: 'string' }, maxItems: 10 },
        createdAt: { bsonType: 'date' },
      },
    },
  },
  validationAction: 'error',
});

db.reviews.createIndex({ sku: 1, createdAt: -1 });

// CRUD
db.reviews.insertMany([
  { sku: 'AX1', rating: 5, body: 'Increíble cancelación de ruido', tags: ['anc', 'battery'], createdAt: new Date() },
  { sku: 'AX1', rating: 4, body: 'Muy cómodos', tags: ['comfort'], createdAt: new Date() },
]);
db.reviews.find({ sku: 'AX1' }).sort({ createdAt: -1 }).limit(10);
db.reviews.updateOne({ sku: 'AX1', rating: 4 }, { $addToSet: { tags: 'verified' } });
db.reviews.deleteMany({ rating: { $lt: 2 } });

// Aggregation: average rating per product
db.reviews.aggregate([{ $group: { _id: '$sku', avg: { $avg: '$rating' }, count: { $sum: 1 } } }]);
