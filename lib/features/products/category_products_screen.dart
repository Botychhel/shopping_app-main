import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/widgets/product_display.dart';
import '../../core/widgets/support_widget.dart';
import '../../shared/models/product_model.dart';
import 'product_detail.dart';

class CategoryProductsScreen extends StatefulWidget {
  final String category;

  const CategoryProductsScreen({Key? key, required this.category}) : super(key: key);

  @override
  _CategoryProductsScreenState createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  String _searchQuery = '';
  String _sortBy = 'newest';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.category,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: IconThemeData(color: Colors.black87),
        actions: [
          _buildSortButton(),
        ],
      ),
      body: Column(
        children: [
          // Search and Info Section
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search in ${widget.category}...',
                      hintStyle: TextStyle(color: Colors.grey[600]),
                      prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: Colors.grey[600]),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    ),
                  ),
                ),
                
                SizedBox(height: 12),
                
                // Results Info and Sort
                Row(
                  children: [
                    // Results Count
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('products')
                          .where('category', isEqualTo: widget.category)
                          .where('status', isEqualTo: 'active')
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return Text(
                            'Loading...',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          );
                        }
                        
                        int totalCount = snapshot.data!.docs.length;
                        int filteredCount = _applySearchFilter(snapshot.data!.docs).length;
                        
                        return Text(
                          filteredCount == totalCount
                              ? '$filteredCount products'
                              : '$filteredCount of $totalCount products',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      },
                    ),
                    
                    Spacer(),
                    
                    // Sort Indicator
                    GestureDetector(
                      onTap: () => _showSortBottomSheet(),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.sort, size: 16, color: Colors.grey[600]),
                            SizedBox(width: 4),
                            Text(
                              _getSortDisplayName(),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Products Grid
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('products')
                  .where('category', isEqualTo: widget.category)
                  .where('status', isEqualTo: 'active')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildLoadingWidget();
                }
                
                if (snapshot.hasError) {
                  return _buildErrorWidget('Error loading products');
                }
                
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildEmptyState();
                }
                
                List<QueryDocumentSnapshot> docs = snapshot.data!.docs;
                
                // Apply search filter
                docs = _applySearchFilter(docs);
                
                // Apply sorting
                docs = _applySorting(docs);
                
                if (docs.isEmpty) {
                  return _buildNoResultsState();
                }
                
                return _buildProductsGrid(docs);
              },
            ),
          ),
        ],
      ),
    );
  }

  // Improved Sort Button
  Widget _buildSortButton() {
    return IconButton(
      icon: Icon(Icons.sort, color: Color(0xFFfd6f3e)),
      onPressed: _showSortBottomSheet,
      tooltip: 'Sort Products',
    );
  }

  // Bottom Sheet for Sorting
  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Sort By',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 16),
              ..._buildSortOptions(),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildSortOptions() {
    final options = [
      {'value': 'newest', 'label': 'Newest First', 'icon': Icons.new_releases},
      {'value': 'price_low', 'label': 'Price: Low to High', 'icon': Icons.arrow_upward},
      {'value': 'price_high', 'label': 'Price: High to Low', 'icon': Icons.arrow_downward},
      {'value': 'name', 'label': 'Name: A to Z', 'icon': Icons.sort_by_alpha},
    ];

    return options.map((option) {
      final isSelected = _sortBy == option['value'];
      return ListTile(
        leading: Icon(
          option['icon'] as IconData,
          color: isSelected ? Color(0xFFfd6f3e) : Colors.grey[600],
        ),
        title: Text(
          option['label'] as String,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? Color(0xFFfd6f3e) : Colors.black87,
          ),
        ),
        trailing: isSelected
            ? Icon(Icons.check, color: Color(0xFFfd6f3e))
            : null,
        onTap: () {
          setState(() {
            _sortBy = option['value'] as String;
          });
          Navigator.pop(context);
        },
      );
    }).toList();
  }

  String _getSortDisplayName() {
    switch (_sortBy) {
      case 'price_low':
        return 'Price: Low to High';
      case 'price_high':
        return 'Price: High to Low';
      case 'name':
        return 'Name: A to Z';
      case 'newest':
      default:
        return 'Newest';
    }
  }

  List<QueryDocumentSnapshot> _applySearchFilter(List<QueryDocumentSnapshot> docs) {
    if (_searchQuery.isEmpty) return docs;
    
    return docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final name = data['name']?.toString().toLowerCase() ?? '';
      final description = data['description']?.toString().toLowerCase() ?? '';
      final searchLower = _searchQuery.toLowerCase();
      
      return name.contains(searchLower) || description.contains(searchLower);
    }).toList();
  }

  List<QueryDocumentSnapshot> _applySorting(List<QueryDocumentSnapshot> docs) {
    docs.sort((a, b) {
      final aData = a.data() as Map<String, dynamic>;
      final bData = b.data() as Map<String, dynamic>;
      
      switch (_sortBy) {
        case 'price_low':
          final aPrice = aData['price']?.toDouble() ?? 0.0;
          final bPrice = bData['price']?.toDouble() ?? 0.0;
          return aPrice.compareTo(bPrice);
        case 'price_high':
          final aPrice = aData['price']?.toDouble() ?? 0.0;
          final bPrice = bData['price']?.toDouble() ?? 0.0;
          return bPrice.compareTo(aPrice);
        case 'name':
          final aName = aData['name']?.toString() ?? '';
          final bName = bData['name']?.toString() ?? '';
          return aName.compareTo(bName);
        case 'newest':
        default:
          final aTime = aData['createdAt'] as Timestamp?;
          final bTime = bData['createdAt'] as Timestamp?;
          if (aTime == null || bTime == null) return 0;
          return bTime.compareTo(aTime);
      }
    });
    
    return docs;
  }

  Widget _buildLoadingWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFfd6f3e)),
          ),
          SizedBox(height: 16),
          Text(
            'Loading products...',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
            ),
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => setState(() {}),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFfd6f3e),
            ),
            child: Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.category_outlined, size: 64, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            'No products in ${widget.category}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Check back later for new products',
            style: TextStyle(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            'No products found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: TextStyle(
              color: Colors.grey[500],
            ),
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              _searchController.clear();
              setState(() {
                _searchQuery = '';
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFfd6f3e),
            ),
            child: Text('Clear Search'),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsGrid(List<QueryDocumentSnapshot> docs) {
    return GridView.builder(
      padding: EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.75,
      ),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final doc = docs[index];
        final product = Product.fromFirestore(doc);
        
        return ProductDisplay(
          product: product,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProductDetail(product: product.toMap()),
              ),
            );
          },
        );
      },
    );
  }
}