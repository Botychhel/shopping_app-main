// lib/widgets/product_display.dart
import 'package:flutter/material.dart';
import '../services/image_service.dart';

class ProductDisplay extends StatefulWidget {
  final String productId;
  final String productName;
  final double price;
  
  const ProductDisplay({
    Key? key,
    required this.productId,
    required this.productName,
    required this.price,
  }) : super(key: key);
  
  @override
  _ProductDisplayState createState() => _ProductDisplayState();
}

class _ProductDisplayState extends State<ProductDisplay> {
  List<Map<String, dynamic>> productImages = [];
  bool isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _loadProductImages();
  }
  
  Future<void> _loadProductImages() async {
    setState(() {
      isLoading = true;
    });
    
    final images = await ImageService.getProductImages(widget.productId);
    
    setState(() {
      productImages = images ?? [];
      isLoading = false;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image
          Container(
            height: 200,
            width: double.infinity,
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : productImages.isEmpty
                    ? Container(
                        color: Colors.grey[200],
                        child: Icon(Icons.photo, size: 48, color: Colors.grey),
                      )
                    : Image.network(
                        productImages.first['url'],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[200],
                            child: Icon(Icons.error, color: Colors.red),
                          );
                        },
                      ),
          ),
          
          Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.productName,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  '\$${widget.price.toStringAsFixed(2)}',
                  style: TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                
                // Image count
                if (productImages.isNotEmpty)
                  Text(
                    '${productImages.length} image(s)',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}