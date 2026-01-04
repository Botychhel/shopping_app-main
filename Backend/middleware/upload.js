// middleware/upload.js - COMPLETELY REPLACE this file
const multer = require('multer');
const path = require('path');

const storage = multer.memoryStorage();

// Enhanced file filter with MIME type correction
// middleware/upload.js - ENHANCE FILE VALIDATION
const fileFilter = (req, file, cb) => {
  console.log('📁 File validation:', {
    originalname: file.originalname,
    mimetype: file.mimetype,
    size: file.size
  });

  // Check file extension
  const fileExtension = path.extname(file.originalname).toLowerCase();
  const allowedExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp'];
  
  // Check MIME type or extension
  const isImageMime = file.mimetype.startsWith('image/');
  const hasValidExtension = allowedExtensions.includes(fileExtension);
  
  if (isImageMime || hasValidExtension) {
    // Fix MIME type if needed
    if (!isImageMime && hasValidExtension) {
      const mimeMap = {
        '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg',
        '.png': 'image/png', '.gif': 'image/gif',
        '.webp': 'image/webp', '.bmp': 'image/bmp'
      };
      file.mimetype = mimeMap[fileExtension] || 'image/jpeg';
    }
    cb(null, true);
  } else {
    console.log('❌ Invalid file type:', file.mimetype, fileExtension);
    cb(new Error('Only image files are allowed (JPEG, PNG, GIF, WebP, BMP)'), false);
  }
};

const upload = multer({
  storage: storage,
  limits: {
    fileSize: 10 * 1024 * 1024, // 10MB
    files: 10
  },
  fileFilter: fileFilter
});

const handleMulterError = (error, req, res, next) => {
  if (error instanceof multer.MulterError) {
    if (error.code === 'LIMIT_FILE_SIZE') {
      return res.status(400).json({
        success: false,
        error: 'File too large. Maximum size is 10MB.'
      });
    }
  }
  
  if (error.message === 'Only image files are allowed!') {
    return res.status(400).json({
      success: false,
      error: 'Only image files are allowed (JPEG, PNG, GIF, etc.)'
    });
  }
  
  next(error);
};

module.exports = { upload, handleMulterError };