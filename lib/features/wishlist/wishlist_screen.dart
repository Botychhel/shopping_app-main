import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '/core/providers/cart_provider.dart';
import '/core/widgets/support_widget.dart';

class WishlistScreen extends StatefulWidget {
  @override
  _WishlistScreenState createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  final User? user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Wishlist'),
        backgroundColor: Color(0xfff2f2f2),
      ),
      body: user == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Please login to view your wishlist'),
                ],
              ),
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user?.uid)
                  .collection('wishlist')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.favorite_border,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text('Your wishlist is empty'),
                        SizedBox(height: 8),
                        Text('Add some products to your wishlist!'),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final item = snapshot.data!.docs[index];
                    final data = item.data() as Map<String, dynamic>;

                    return _WishlistItem(
                      itemId: item.id,
                      productId: data['productId'],
                      name: data['name'] ?? 'Product',
                      price: data['price']?.toDouble() ?? 0.0,
                      imageUrl: data['imageUrl'],
                      onRemove: () => _removeFromWishlist(item.id),
                    );
                  },
                );
              },
            ),
    );
  }

  Future<void> _removeFromWishlist(String itemId) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('wishlist')
        .doc(itemId)
        .delete();
  }
}

class _WishlistItem extends StatelessWidget {
  final String itemId;
  final String productId;
  final String name;
  final double price;
  final String? imageUrl;
  final VoidCallback onRemove;

  const _WishlistItem({
    required this.itemId,
    required this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey[200],
          ),
          child: imageUrl != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.shopping_bag, color: Colors.grey);
                    },
                  ),
                )
              : Icon(Icons.shopping_bag, color: Colors.grey),
        ),
        title: Text(name, style: TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text('\$${price.toStringAsFixed(2)}'),
        trailing: Consumer<CartProvider>(
          builder: (context, cart, child) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.shopping_cart, color: Color(0xFFfd6f3e)),
                  onPressed: () {
                    cart.addToCart(
                      productId: productId,
                      name: name,
                      price: price,
                      imageUrl: imageUrl,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.white,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Added to cart!',
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        duration: Duration(seconds: 3),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: onRemove,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
