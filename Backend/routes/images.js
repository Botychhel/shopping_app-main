const express = require('express');
const router = express.Router();
const { upload, handleMulterError } = require('../middleware/upload');
const ImageController = require('../controllers/imageController');

router.get('/', (req, res) => {
  res.json({
    success: true,
    message: 'Image routes are working',
    endpoints: [
      'POST /upload - Upload single image',
      'POST /upload-multiple - Upload multiple images',
      'GET /:id - Get image by ID',
      'GET /:id/info - Get image metadata',
      'DELETE /:id - Delete image',
      'GET /product/:productId - Get images by product'
    ]
  });
});

// Debug route to test file upload
router.post('/debug-upload', upload.single('image'), (req, res) => {
  console.log('🔍 DEBUG Upload Details:');
  console.log('Headers:', req.headers);
  console.log('Body:', req.body);
  console.log('File:', req.file ? {
    fieldname: req.file.fieldname,
    originalname: req.file.originalname,
    encoding: req.file.encoding,
    mimetype: req.file.mimetype,
    size: req.file.size,
    bufferLength: req.file.buffer ? req.file.buffer.length : 'no buffer'
  } : 'No file received');

  res.json({
    success: true,
    debug: {
      headers: req.headers,
      body: req.body,
      file: req.file ? {
        fieldname: req.file.fieldname,
        originalname: req.file.originalname,
        mimetype: req.file.mimetype,
        size: req.file.size
      } : null
    }
  });
});

// Upload single image
router.post('/upload', 
  upload.single('image'), 
  handleMulterError,
  ImageController.uploadImage
);

// Upload multiple images
router.post('/upload-multiple',
  upload.array('images', 10), // Max 10 images
  handleMulterError,
  ImageController.uploadMultipleImages
);

// Get image by ID (returns actual image file)
router.get('/:id', ImageController.getImage);

// Get image info (metadata without file)
router.get('/:id/info', ImageController.getImageInfo);

// Delete all images for a product
router.delete('/product/:productId', async (req, res) => {
  try {
    const result = await Image.deleteMany({ productId: req.params.productId });
    res.json({
      success: true,
      message: `Deleted ${result.deletedCount} images`,
      deletedCount: result.deletedCount
    });
  } catch (error) {
    console.error('Delete product images error:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to delete product images'
    });
  }
});

// Delete single image by ID
router.delete('/:id', ImageController.deleteImage);

// Get images by product ID
router.get('/product/:productId', ImageController.getImagesByProduct);

module.exports = router;