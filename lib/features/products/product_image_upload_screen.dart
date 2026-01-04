import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../core/services/image_service.dart';
import '../../core/widgets/support_widget.dart';

class ProductImageUploadScreen extends StatefulWidget {
  final String productId;

  const ProductImageUploadScreen({Key? key, required this.productId}) : super(key: key);

  @override
  _ProductImageUploadScreenState createState() => _ProductImageUploadScreenState();
}

class _ProductImageUploadScreenState extends State<ProductImageUploadScreen> {
  final ImagePicker _picker = ImagePicker();
  List<String> _imageUrls = [];
  bool _isLoading = false;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadExistingImages();
  }

  Future<void> _loadExistingImages() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final images = await ImageService.getProductImages(widget.productId);
      if (images != null) {
        setState(() {
          _imageUrls = images.map((img) => img['url'] as String).toList();
        });
      }
    } catch (e) {
      print('Error loading images: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (image != null) {
        await _uploadImage(File(image.path));
      }
    } catch (e) {
      _showError('Failed to pick image: $e');
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (image != null) {
        await _uploadImage(File(image.path));
      }
    } catch (e) {
      _showError('Failed to take photo: $e');
    }
  }

  Future<void> _uploadImage(File image) async {
    setState(() {
      _isUploading = true;
    });

    try {
      final imageUrl = await ImageService.uploadProductImage(
        image,
        widget.productId,
      );

      if (imageUrl != null) {
        setState(() {
          _imageUrls.add(imageUrl);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Image uploaded successfully!')),
        );
      } else {
        _showError('Failed to upload image');
      }
    } catch (e) {
      _showError('Error uploading image: $e');
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  Future<void> _removeImage(int index) async {
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove Image'),
        content: Text('Are you sure you want to remove this image?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              setState(() {
                _imageUrls.removeAt(index);
              });
              
              // Note: You might want to also delete from server
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Image removed')),
              );
            },
            child: Text(
              'Remove',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Product Images'),
        backgroundColor: Color(0xfff2f2f2),
        actions: [
          if (_imageUrls.isNotEmpty)
            IconButton(
              icon: Icon(Icons.done),
              onPressed: () {
                Navigator.pop(context, _imageUrls);
              },
            ),
        ],
      ),
      body: _isLoading
          ? AppWidget.loadingIndicator()
          : Column(
              children: [
                // Upload Buttons
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isUploading ? null : _pickImage,
                          icon: Icon(Icons.photo_library),
                          label: Text('Choose from Gallery'),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isUploading ? null : _takePhoto,
                          icon: Icon(Icons.camera_alt),
                          label: Text('Take Photo'),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Upload Progress
                if (_isUploading)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: LinearProgressIndicator(),
                  ),
                
                // Images Grid
                Expanded(
                  child: _imageUrls.isEmpty && !_isUploading
                      ? AppWidget.emptyState('No images uploaded yet')
                      : GridView.builder(
                          padding: EdgeInsets.all(16),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 1,
                          ),
                          itemCount: _imageUrls.length,
                          itemBuilder: (context, index) {
                            return Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    image: DecorationImage(
                                      image: NetworkImage(_imageUrls[index]),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () => _removeImage(index),
                                    child: Container(
                                      padding: EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}