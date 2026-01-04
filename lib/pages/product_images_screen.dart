// lib/pages/product_images_screen.dart
import 'package:flutter/material.dart';
import 'package:shopping_app/services/image_service.dart';

class ProductImagesScreen extends StatefulWidget {
  final String productId;
  final String productName;

  const ProductImagesScreen({
    Key? key,
    required this.productId,
    required this.productName,
  }) : super(key: key);

  @override
  _ProductImagesScreenState createState() => _ProductImagesScreenState();
}

class _ProductImagesScreenState extends State<ProductImagesScreen> {
  List<Map<String, dynamic>> images = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  Future<void> _loadImages() async {
    setState(() {
      isLoading = true;
    });
    
    final productImages = await ImageService.getProductImages(widget.productId);
    
    setState(() {
      images = productImages ?? [];
      isLoading = false;
    });
  }

  Future<void> _deleteImage(int index) async {
    final imageId = images[index]['imageId'];
    final success = await ImageService.deleteImage(imageId);
    
    if (success) {
      setState(() {
        images.removeAt(index);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image deleted successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.productName} Images'),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : images.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.photo_library, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No images uploaded yet'),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: EdgeInsets.all(16),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    final image = images[index];
                    return Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.grey[200],
                          ),
                          child: Image.network(
                            image['url'],
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () => _deleteImage(index),
                            child: Container(
                              padding: EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.delete, color: Colors.white, size: 16),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
    );
  }
}