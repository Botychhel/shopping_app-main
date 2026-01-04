import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../core/providers/auth_provider.dart' as app_auth;
import '../../core/services/database.dart';
import '../../core/widgets/support_widget.dart';
import '../../shared/models/product_model.dart';
import '../products/product_image_upload_screen.dart';

class AddProductScreen extends StatefulWidget {
  @override
  _AddProductScreenState createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final DatabaseService _databaseService = DatabaseService();

  String _selectedCategory = 'None';
  String _selectedStatus = 'active';
  bool _isLoading = false;
  bool _isLoadingCategories = false;
  List<String> _imageUrls = [];
  List<String> _categories = [];

  @override
  void initState() {
    super.initState();
    _initializeForm();
    _loadCategories();
  }

  void _initializeForm() {
    _selectedCategory = 'None';
    _selectedStatus = 'active';
    _imageUrls = [];
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoadingCategories = true;
    });

    try {
      final categories = await _databaseService.getCategories();
      setState(() {
        _categories = categories;
        // If current category doesn't exist in the list, add it
        if (!_categories.contains(_selectedCategory)) {
          _categories.add(_selectedCategory);
        }
      });
    } catch (e) {
      // Fallback to default categories
      setState(() {
        _categories = [
          'None',
          'Clothing',
          'Books',
          'Home & Garden',
          'Sports',
          'Beauty',
          'Toys',
          'Automotive',
        ];
      });
    } finally {
      setState(() {
        _isLoadingCategories = false;
      });
    }
  }

  Future<void> _addProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final product = Product(
        id: FirebaseFirestore.instance.collection('products').doc().id,
        name: _nameController.text.trim(),
        price: double.parse(_priceController.text),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        imageUrl: _imageUrls.isNotEmpty ? _imageUrls.first : null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        addedBy:
            Provider.of<app_auth.AuthProvider>(
              context,
              listen: false,
            ).user?.uid ??
            'admin',
        status: _selectedStatus,
        hasImages: _imageUrls.isNotEmpty,
      );

      await _databaseService.addProduct(product);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Product added successfully!')));

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error adding product: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _navigateToImageUpload() async {
    final productId = FirebaseFirestore.instance
        .collection('products')
        .doc()
        .id;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductImageUploadScreen(productId: productId),
      ),
    );

    if (result != null && result is List<String>) {
      setState(() {
        _imageUrls = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Add New Product',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: Icon(Icons.save, color: Color(0xFFfd6f3e)),
            onPressed: _isLoading ? null : _addProduct,
            tooltip: 'Save Product',
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFFfd6f3e),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Adding Product...',
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                ],
              ),
            )
          : GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      _buildSectionHeader('Product Images'),
                      SizedBox(height: 12),

                      // Product Images
                      _ProductImageSection(
                        imageUrls: _imageUrls,
                        onAddImages: _navigateToImageUpload,
                      ),

                      SizedBox(height: 32),

                      // Basic Information Header
                      _buildSectionHeader('Basic Information'),
                      SizedBox(height: 20),

                      // Product Name
                      _buildTextField(
                        controller: _nameController,
                        label: 'Product Name',
                        hintText: 'Enter product name',
                        icon: Icons.shopping_bag_outlined,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter product name';
                          }
                          return null;
                        },
                      ),

                      SizedBox(height: 20),

                      // Price and Status Row
                      Row(
                        children: [
                          // Price
                          Expanded(
                            child: _buildTextField(
                              controller: _priceController,
                              label: 'Price',
                              hintText: '0.00',
                              icon: Icons.attach_money_outlined,
                              keyboardType: TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter price';
                                }
                                if (double.tryParse(value) == null) {
                                  return 'Please enter a valid price';
                                }
                                return null;
                              },
                            ),
                          ),
                          SizedBox(width: 16),

                          // Status
                          Expanded(
                            child: _buildDropdown(
                              value: _selectedStatus,
                              label: 'Status',
                              items: ['active', 'inactive'],
                              itemBuilder: (value) {
                                return Text(
                                  value == 'active' ? 'Active' : 'Inactive',
                                  style: TextStyle(
                                    color: value == 'active'
                                        ? Colors.green
                                        : Colors.grey,
                                  ),
                                );
                              },
                              onChanged: (value) {
                                setState(() {
                                  _selectedStatus = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20),

                      // Category
                      _buildDropdown(
                        value: _selectedCategory,
                        label: 'Category',
                        items: _categories,
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value!;
                          });
                        },
                      ),

                      SizedBox(height: 20),

                      // Description
                      _buildSectionHeader('Description'),
                      SizedBox(height: 12),
                      _buildDescriptionField(),

                      SizedBox(height: 32),

                      // Add Button
                      _buildSubmitButton(),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  // Helper widget for section headers
  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  // Improved text field builder
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hintText,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(color: Colors.grey[500]),
            prefixIcon: Icon(icon, color: Colors.grey[600], size: 20),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Color(0xFFfd6f3e), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }

  // Improved dropdown builder
  Widget _buildDropdown({
    required String? value,
    required String label,
    required List<String> items,
    required Function(String?) onChanged,
    Widget Function(String)? itemBuilder,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: DropdownButtonFormField<String>(
            value: value,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              prefixIcon: Icon(
                Icons.category_outlined,
                color: Colors.grey[600],
                size: 20,
              ),
            ),
            items: items.map((item) {
              return DropdownMenuItem(
                value: item,
                child: itemBuilder != null
                    ? itemBuilder(item)
                    : Text(item, style: TextStyle(fontSize: 16)),
              );
            }).toList(),
            onChanged: onChanged,
            style: TextStyle(fontSize: 16, color: Colors.black87),
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(12),
            icon: Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
          ),
        ),
      ],
    );
  }

  // Improved description field
  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      maxLines: 5,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter product description';
        }
        return null;
      },
      style: TextStyle(fontSize: 16),
      decoration: InputDecoration(
        hintText: 'Describe your product...',
        hintStyle: TextStyle(color: Colors.grey[500]),
        alignLabelWithHint: true,
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Color(0xFFfd6f3e), width: 2),
        ),
        contentPadding: EdgeInsets.all(16),
      ),
    );
  }

  // Improved submit button
  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _addProduct,
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFFfd6f3e),
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: EdgeInsets.symmetric(vertical: 16),
        ),
        child: Text(
          'Add Product',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}

class _ProductImageSection extends StatelessWidget {
  final List<String> imageUrls;
  final VoidCallback onAddImages;

  const _ProductImageSection({
    required this.imageUrls,
    required this.onAddImages,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 8),

        if (imageUrls.isNotEmpty)
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: imageUrls.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: NetworkImage(imageUrls[index]),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

        SizedBox(height: 8),

        OutlinedButton.icon(
          onPressed: onAddImages,
          icon: Icon(Icons.add_photo_alternate),
          label: Text('Add Images'),
        ),

        if (imageUrls.isEmpty)
          Text(
            'No images added',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
      ],
    );
  }
}
