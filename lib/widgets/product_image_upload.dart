// lib/widgets/product_image_upload.dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/image_service.dart';

class ProductImageUpload extends StatefulWidget {
  final String?
  productId; // Make it nullable since we might not have ID initially
  final String? productName;
  final Function(String)?
  onProductIdChanged; // Callback when product ID is available

  const ProductImageUpload({
    Key? key,
    this.productId,
    this.productName,
    this.onProductIdChanged,
  }) : super(key: key);

  @override
  _ProductImageUploadState createState() => _ProductImageUploadState();
}

class _ProductImageUploadState extends State<ProductImageUpload> {
  List<Map<String, dynamic>> uploadedImages = [];
  bool isUploading = false;
  String? _currentProductId;

  @override
  void initState() {
    super.initState();
    _currentProductId = widget.productId;
  }

  @override
  void didUpdateWidget(ProductImageUpload oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.productId != oldWidget.productId) {
      setState(() {
        _currentProductId = widget.productId;
      });
    }
  }

  Future<void> _pickAndUploadImage() async {
    if (_currentProductId == null || _currentProductId == 'temp_product_id') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please save the product first before adding images'),
        ),
      );
      return;
    }

    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1024,
      maxHeight: 1024,
    );

    if (image != null) {
      setState(() {
        isUploading = true;
      });

      print('📸 Uploading image for product: $_currentProductId');

      final imageData = await ImageService.uploadImage(
        image: image,
        productId: _currentProductId!, // Use the real product ID
        category: 'product',
        description: 'Image for ${widget.productName ?? "product"}',
      );

      setState(() {
        isUploading = false;
        if (imageData != null) {
          uploadedImages.add(imageData);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('✅ Image uploaded successfully!')),
          );
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('❌ Failed to upload image')));
        }
      });
    }
  }

  Future<void> _deleteImage(int index) async {
    final imageId = uploadedImages[index]['imageId'];
    final success = await ImageService.deleteImage(imageId);

    if (success) {
      setState(() {
        uploadedImages.removeAt(index);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Image deleted successfully')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to delete image')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Product Images',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(width: 8),
            if (_currentProductId == null ||
                _currentProductId == 'temp_product_id')
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Save product first',
                  style: TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
          ],
        ),
        SizedBox(height: 16),

        // Upload button
        ElevatedButton.icon(
          onPressed:
              (_currentProductId == null ||
                  _currentProductId == 'temp_product_id' ||
                  isUploading)
              ? null
              : _pickAndUploadImage,
          icon: Icon(Icons.add_photo_alternate),
          label: Text(isUploading ? 'Uploading...' : 'Add Image'),
        ),

        SizedBox(height: 16),

        // Product ID info
        if (_currentProductId != null && _currentProductId != 'temp_product_id')
          Text(
            'Product ID: ${_currentProductId!.substring(0, 8)}...',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),

        SizedBox(height: 16),

        // Display uploaded images
        if (uploadedImages.isNotEmpty)
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(uploadedImages.length, (index) {
              final image = uploadedImages[index];
              return Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        image['url'],
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(Icons.error, color: Colors.red);
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => _deleteImage(index),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.close, color: Colors.white, size: 16),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),

        if (uploadedImages.isEmpty && !isUploading)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(32),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Icon(Icons.photo_library, size: 48, color: Colors.grey),
                SizedBox(height: 8),
                Text('No images uploaded yet'),
                if (_currentProductId == null ||
                    _currentProductId == 'temp_product_id')
                  Text(
                    'Save the product first, then add images',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
