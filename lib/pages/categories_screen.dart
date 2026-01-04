import 'package:flutter/material.dart';
import 'package:shopping_app/pages/category_products_screen.dart';

class CategoriesScreen extends StatelessWidget {
  // Define all categories with their icons
  final List<Map<String, dynamic>> categories = [
    {
      'name': 'Headphone',
      'icon': Icons.headphones,
      'color': Colors.blue,
    },
    {
      'name': 'Laptop',
      'icon': Icons.laptop,
      'color': Colors.green,
    },
    {
      'name': 'Watch',
      'icon': Icons.watch,
      'color': Colors.orange,
    },
    {
      'name': 'TV',
      'icon': Icons.tv,
      'color': Colors.purple,
    },
    {
      'name': 'Phone',
      'icon': Icons.phone_iphone,
      'color': Colors.red,
    },
    {
      'name': 'Computer',
      'icon': Icons.computer,
      'color': Colors.teal,
    },
    {
      'name': 'Camera',
      'icon': Icons.camera_alt,
      'color': Colors.brown,
    },
    {
      'name': 'Gaming',
      'icon': Icons.sports_esports,
      'color': Colors.indigo,
    },
    {
      'name': 'Audio',
      'icon': Icons.speaker,
      'color': Colors.cyan,
    },
    {
      'name': 'Other',
      'icon': Icons.category,
      'color': Colors.grey,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('All Categories'),
        backgroundColor: Color(0xfff2f2f2),
        elevation: 0,
      ),
      backgroundColor: Color(0xfff2f2f2),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Browse Categories',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Choose a category to explore products',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 20),
            
            // Categories Grid
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                ),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  return _buildCategoryCard(context, categories[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, Map<String, dynamic> category) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () {
          // Navigate to category products screen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CategoryProductsScreen(
                category: category['name'],
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                category['color'].withOpacity(0.1),
                category['color'].withOpacity(0.3),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Category Icon
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: category['color'].withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  category['icon'],
                  size: 32,
                  color: category['color'],
                ),
              ),
              SizedBox(height: 12),
              
              // Category Name
              Text(
                category['name'],
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              
              // Optional: Product count (you can add this later)
              /*
              SizedBox(height: 4),
              FutureBuilder<int>(
                future: _getProductCount(category['name']),
                builder: (context, snapshot) {
                  final count = snapshot.data ?? 0;
                  return Text(
                    '$count products',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  );
                },
              ),
              */
            ],
          ),
        ),
      ),
    );
  }

  // Optional: Method to get product count for each category
  /*
  Future<int> _getProductCount(String category) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('category', isEqualTo: category)
          .get();
      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }
  */
}