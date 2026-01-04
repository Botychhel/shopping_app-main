const mongoose = require('mongoose');

const imageSchema = new mongoose.Schema({
  filename: {
    type: String,
    required: true,
    unique: true
  },
  originalName: {
    type: String,
    required: true
  },
  mimetype: {
    type: String,
    required: true
  },
  size: {
    type: Number,
    required: true
  },
  buffer: {
    type: Buffer,
    required: true
  },
  productId: {
    type: String,
    index: true
  },
  userId: {
    type: String,
    index: true
  },
  category: {
    type: String,
    enum: ['product', 'profile', 'category', 'banner'],
    default: 'product'
  },
  description: {
    type: String,
    maxlength: 500
  }
}, {
  timestamps: true
});

// Virtual for image URL
imageSchema.virtual('url').get(function() {
  return `/api/images/${this._id}`;
});

// Method to get public image data (without buffer)
imageSchema.methods.toJSON = function() {
  const imageObject = this.toObject();
  delete imageObject.buffer;
  return imageObject;
};

// Auto-delete documents after 30 days (optional - comment if not needed)
// imageSchema.index({ createdAt: 1 }, { expireAfterSeconds: 2592000 });

module.exports = mongoose.model('Image', imageSchema);