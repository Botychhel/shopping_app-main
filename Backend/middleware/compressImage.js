// middleware/compressImage.js - CREATE NEW FILE
const sharp = require('sharp'); // Add to package.json: npm install sharp

const compressImage = async (req, res, next) => {
  if (!req.file) return next();
  
  try {
    const compressedImage = await sharp(req.file.buffer)
      .resize(800, 800, { // Resize to max 800x800
        fit: 'inside',
        withoutEnlargement: true
      })
      .jpeg({ quality: 80 }) // Convert to JPEG with 80% quality
      .toBuffer();
    
    req.file.buffer = compressedImage;
    req.file.size = compressedImage.length;
    req.file.mimetype = 'image/jpeg';
    req.file.originalname = req.file.originalname.replace(/\.[^/.]+$/, ".jpg");
    
    next();
  } catch (error) {
    next(error);
  }
};

module.exports = compressImage;