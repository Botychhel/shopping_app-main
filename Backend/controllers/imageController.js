const path = require('path');
const Image = require('../models/Image');

class ImageController {
  // Upload image
  static async uploadImage(req, res) {
    try {
      console.log('🔄 Upload request:', {
        body: req.body,
        file: req.file ? {
          originalname: req.file.originalname,
          mimetype: req.file.mimetype,
          size: req.file.size
        } : 'No file'
      });

      if (!req.file) {
        return res.status(400).json({
          success: false,
          error: 'No image file provided'
        });
      }

      // Ensure correct MIME type
      let finalMimetype = req.file.mimetype;
      const fileExtension = path.extname(req.file.originalname).toLowerCase();
      
      const mimeTypeMap = {
        '.jpg': 'image/jpeg',
        '.jpeg': 'image/jpeg', 
        '.png': 'image/png',
        '.gif': 'image/gif',
        '.webp': 'image/webp'
      };

      if (finalMimetype === 'application/octet-stream') {
        finalMimetype = mimeTypeMap[fileExtension] || 'image/jpeg';
        console.log('🔄 Corrected MIME type to:', finalMimetype);
      }

      const image = new Image({
        filename: `${Date.now()}-${Math.round(Math.random() * 1E9)}-${req.file.originalname}`,
        originalName: req.file.originalname,
        mimetype: finalMimetype,
        size: req.file.size,
        buffer: req.file.buffer,
        productId: req.body.productId,
        userId: req.body.userId,
        category: req.body.category || 'product',
        description: req.body.description
      });

      await image.save();
      console.log('✅ Image saved with ID:', image._id);

      res.status(201).json({
        success: true,
        message: 'Image uploaded successfully',
        data: {
          imageId: image._id,
          filename: image.filename,
          originalName: image.originalName,
          url: `${req.protocol}://${req.get('host')}/api/images/${image._id}`,
          size: image.size,
          mimetype: image.mimetype,
          category: image.category,
          uploadedAt: image.createdAt
        }
      });
    } catch (error) {
      console.error('❌ Upload error:', error);
      res.status(500).json({
        success: false,
        error: 'Failed to upload image: ' + error.message
      });
    }
  }

  // Upload multiple images
  static async uploadMultipleImages(req, res) {
    try {
      console.log('🔄 Multiple upload request:', {
        body: req.body,
        files: req.files ? req.files.map(file => ({
          originalname: file.originalname,
          mimetype: file.mimetype,
          size: file.size
        })) : 'No files'
      });

      if (!req.files || req.files.length === 0) {
        return res.status(400).json({
          success: false,
          error: 'No image files provided'
        });
      }

      const images = await Promise.all(
        req.files.map(async (file) => {
          let finalMimetype = file.mimetype;
          const fileExtension = path.extname(file.originalname).toLowerCase();
          
          const mimeTypeMap = {
            '.jpg': 'image/jpeg',
            '.jpeg': 'image/jpeg', 
            '.png': 'image/png',
            '.gif': 'image/gif',
            '.webp': 'image/webp'
          };

          if (finalMimetype === 'application/octet-stream') {
            finalMimetype = mimeTypeMap[fileExtension] || 'image/jpeg';
          }

          const image = new Image({
            filename: `${Date.now()}-${Math.round(Math.random() * 1E9)}-${file.originalname}`,
            originalName: file.originalname,
            mimetype: finalMimetype,
            size: file.size,
            buffer: file.buffer,
            productId: req.body.productId,
            userId: req.body.userId,
            category: req.body.category || 'product',
            description: req.body.description
          });
          
          return await image.save();
        })
      );

      const imageData = images.map(image => ({
        imageId: image._id,
        filename: image.filename,
        originalName: image.originalName,
        url: `${req.protocol}://${req.get('host')}/api/images/${image._id}`,
        size: image.size,
        mimetype: image.mimetype,
        category: image.category,
        uploadedAt: image.createdAt
      }));

      console.log(`✅ ${images.length} images saved successfully`);

      res.status(201).json({
        success: true,
        message: `${images.length} images uploaded successfully`,
        data: imageData
      });
    } catch (error) {
      console.error('❌ Multiple upload error:', error);
      res.status(500).json({
        success: false,
        error: 'Failed to upload images: ' + error.message
      });
    }
  }

  // Get image by ID
  static async getImage(req, res) {
    try {
      const image = await Image.findById(req.params.id);
      
      if (!image) {
        return res.status(404).json({
          success: false,
          error: 'Image not found'
        });
      }

      res.set({
        'Content-Type': image.mimetype,
        'Content-Length': image.size,
        'Content-Disposition': `inline; filename="${image.originalName}"`,
        'Cache-Control': 'public, max-age=31536000'
      });

      res.send(image.buffer);
    } catch (error) {
      console.error('Get image error:', error);
      res.status(500).json({
        success: false,
        error: 'Failed to retrieve image'
      });
    }
  }

  // Get image info (metadata without file)
  static async getImageInfo(req, res) {
    try {
      const image = await Image.findById(req.params.id).select('-buffer');
      
      if (!image) {
        return res.status(404).json({
          success: false,
          error: 'Image not found'
        });
      }

      res.json({
        success: true,
        data: {
          ...image.toObject(),
          url: `${req.protocol}://${req.get('host')}/api/images/${image._id}`
        }
      });
    } catch (error) {
      console.error('Get image info error:', error);
      res.status(500).json({
        success: false,
        error: 'Failed to retrieve image info'
      });
    }
  }

  // Delete image
  static async deleteImage(req, res) {
    try {
      const image = await Image.findByIdAndDelete(req.params.id);
      
      if (!image) {
        return res.status(404).json({
          success: false,
          error: 'Image not found'
        });
      }

      res.json({
        success: true,
        message: 'Image deleted successfully',
        deletedImage: {
          imageId: image._id,
          filename: image.filename
        }
      });
    } catch (error) {
      console.error('Delete error:', error);
      res.status(500).json({
        success: false,
        error: 'Failed to delete image'
      });
    }
  }

  // Get images by product ID
  static async getImagesByProduct(req, res) {
    try {
      const images = await Image.find({ productId: req.params.productId })
        .select('-buffer')
        .sort({ createdAt: -1 });
      
      const imageData = images.map(image => ({
        imageId: image._id,
        url: `${req.protocol}://${req.get('host')}/api/images/${image._id}`,
        filename: image.originalName,
        size: image.size,
        mimetype: image.mimetype,
        category: image.category,
        uploadedAt: image.createdAt
      }));

      res.json({
        success: true,
        data: imageData,
        count: imageData.length
      });
    } catch (error) {
      console.error('Get images error:', error);
      res.status(500).json({
        success: false,
        error: 'Failed to retrieve images'
      });
    }
  }
}

module.exports = ImageController;