import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/image_service.dart';

class CategoryProductsScreen extends StatefulWidget {
  final String category;

  const CategoryProductsScreen({Key? key, required this.category})
    : super(key: key);

  @override
  _CategoryProductsScreenState createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  List<Map<String, dynamic>> _products = [];
  bool _isLoading = true;
  Map<String, String?> _productImageUrls = {};

  @override
  void initState() {
    super.initState();
    _loadCategoryProducts();
  }

  void _loadCategoryProducts() async {
    try {
      print('🔄 Loading products for category: ${widget.category}');

      // Simple query without ordering to avoid index issues
      Query query = FirebaseFirestore.instance
          .collection('products')
          .where('category', isEqualTo: widget.category);

      final snapshot = await query.get();

      print('✅ Found ${snapshot.docs.length} products for ${widget.category}');

      // Process products with proper error handling for old data
      List<Map<String, dynamic>> products = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;

        // Debug print each product
        print('📦 Product: ${data['name']} - Category: ${data['category']}');

        // Ensure all required fields exist with defaults
        return {
          'id': doc.id,
          'name': data['name'] ?? 'Unnamed Product',
          'price': data['price'] ?? 0.0,
          'category': data['category'] ?? 'Other',
          'description': data['description'] ?? '',
          'createdAt': data['createdAt'] ?? Timestamp.now(),
          'updatedAt': data['updatedAt'] ?? Timestamp.now(),
          'addedBy': data['addedBy'] ?? 'admin',
          'status': data['status'] ?? 'active',
          'hasImages': data['hasImages'] ?? false, // Handle missing field
        };
      }).toList();

      // Manual sorting by createdAt
      products.sort((a, b) {
        try {
          final aTime = a['createdAt'] is Timestamp
              ? a['createdAt']
              : Timestamp.now();
          final bTime = b['createdAt'] is Timestamp
              ? b['createdAt']
              : Timestamp.now();
          return (bTime as Timestamp).compareTo(aTime as Timestamp);
        } catch (e) {
          return 0; // If sorting fails, keep original order
        }
      });

      setState(() {
        _products = products;
        _isLoading = false;
      });

      print('🎯 Final products list: ${_products.length} items');

      // Load images for all products
      for (var product in _products) {
        _loadProductImage(product['id']);
      }
    } catch (e) {
      print('❌ Error loading category products: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _loadProductImage(String productId) async {
    try {
      final images = await ImageService.getProductImages(productId);
      if (images != null && images.isNotEmpty) {
        setState(() {
          _productImageUrls[productId] = images.first['url'];
        });
      }
    } catch (e) {
      print('Error loading image for product $productId: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.category} Products'),
        backgroundColor: Color(0xfff2f2f2),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _products.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No ${widget.category} products found'),
                  SizedBox(height: 8),
                  Text('Check your product categories in Firebase'),
                ],
              ),
            )
          : _buildProductsList(),
    );
  }

  Widget _buildProductsList() {
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index];
        return _buildProductItem(product);
      },
    );
  }

  Widget _buildProductItem(Map<String, dynamic> product) {
    final imageUrl = _productImageUrls[product['id']];

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey[200],
          ),
          child: imageUrl != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.photo, color: Colors.grey);
                    },
                  ),
                )
              : Icon(Icons.photo, color: Colors.grey),
        ),
        title: Text(
          product['name'] ?? 'Unnamed Product',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('\$${product['price']?.toStringAsFixed(2) ?? '0.00'}'),
            Text(
              product['category'] ?? 'Uncategorized',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
