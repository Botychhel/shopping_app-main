// features/admin/home_admin.dart (UPDATED - No charts)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:shopping_app/features/admin/categories_management.dart';
import 'package:shopping_app/features/admin/support_messages.dart';
import 'package:shopping_app/features/auth/login_screen.dart';
import '../../core/providers/auth_provider.dart' as app_auth; // Use alias
import '../../core/widgets/support_widget.dart';
import 'admin_products.dart';
import 'add_product_screen.dart';
import 'order_management.dart';
import 'user_management.dart';
import 'reports_screen.dart';

class HomeAdmin extends StatefulWidget {
  @override
  _HomeAdminState createState() => _HomeAdminState();
}

class _HomeAdminState extends State<HomeAdmin> {
  int _currentIndex = 0;
  final List<Widget> _screens = [
    AdminDashboard(),
    AdminProducts(),
    CategoriesManagement(),
    OrderManagement(),
    UserManagement(),
    SupportMessagesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('Admin Dashboard'),
        titleTextStyle: TextStyle(
          color: Colors.black,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        backgroundColor: Color(0xfff2f2f2),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AddProductScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.analytics),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ReportsScreen()),
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                // Use the alias to access the provider
                Provider.of<app_auth.AuthProvider>(
                  context,
                  listen: false,
                ).signOut();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LoginScreen(),
                  ), // Replace with your login screen
                  (route) => false,
                );
              } else if (value == 'reports') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ReportsScreen()),
                );
              }
            },
            itemBuilder: (context) {
              return [
                PopupMenuItem(
                  value: 'reports',
                  child: Row(
                    children: [
                      Icon(Icons.analytics, size: 20),
                      SizedBox(width: 8),
                      Text('Generate Reports'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout, size: 20, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Logout', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: 'Products',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: 'Categories',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.support_agent),
            label: 'Support',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
        ],
      ),
    );
  }
}

class AdminDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Overview',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 20),

          // Statistics Cards
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('support_messages')
                .where('status', isEqualTo: 'new')
                .snapshots(),
            builder: (context, snapshot) {
              return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('products')
                    .snapshots(),
                builder: (context, productsSnapshot) {
                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('orders')
                        .snapshots(),
                    builder: (context, ordersSnapshot) {
                      return StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .snapshots(),
                        builder: (context, usersSnapshot) {
                          final newSupportMessages = snapshot.data?.size ?? 0;
                          final productCount = productsSnapshot.data?.size ?? 0;
                          final orderCount = ordersSnapshot.data?.size ?? 0;
                          final userCount = usersSnapshot.data?.size ?? 0;
                          final totalRevenue = _calculateTotalRevenue(
                            ordersSnapshot.data,
                          );
                          final recentOrders = _getRecentOrdersCount(
                            ordersSnapshot.data,
                          );

                          return GridView.count(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 1.2,
                            children: [
                              _StatCard(
                                title: 'New Support',
                                value: newSupportMessages.toString(),
                                icon: Icons.support_agent,
                                color: Colors.orange,
                                subtitle: 'Messages needing attention',
                              ),
                              _StatCard(
                                title: 'Total Products',
                                value: productCount.toString(),
                                icon: Icons.inventory,
                                color: Colors.blue,
                                subtitle: 'Active items',
                              ),
                              _StatCard(
                                title: 'Total Orders',
                                value: orderCount.toString(),
                                icon: Icons.shopping_cart,
                                color: Colors.green,
                                subtitle: 'All time',
                              ),
                              _StatCard(
                                title: 'Total Users',
                                value: userCount.toString(),
                                icon: Icons.people,
                                color: Colors.orange,
                                subtitle: 'Registered users',
                              ),
                              _StatCard(
                                title: 'Total Revenue',
                                value: '\$${totalRevenue.toStringAsFixed(2)}',
                                icon: Icons.attach_money,
                                color: Colors.purple,
                                subtitle: 'Total sales',
                              ),
                              _StatCard(
                                title: 'Recent Orders',
                                value: recentOrders.toString(),
                                icon: Icons.trending_up,
                                color: Colors.red,
                                subtitle: 'Last 7 days',
                              ),
                              _StatCard(
                                title: 'Avg. Order',
                                value: orderCount > 0
                                    ? '\$${(totalRevenue / orderCount).toStringAsFixed(2)}'
                                    : '\$0.00',
                                icon: Icons.analytics,
                                color: Colors.teal,
                                subtitle: 'Average value',
                              ),
                            ],
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          ),

          SizedBox(height: 24),

          // Recent Activity Section
          _RecentActivitySection(),

          SizedBox(height: 24),

          // Quick Actions
          Text(
            'Quick Actions',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),

          GridView.count(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: [
              _ActionCard(
                title: 'Add Product',
                icon: Icons.add,
                color: Color(0xFFfd6f3e),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AddProductScreen()),
                  );
                },
              ),
              _ActionCard(
                title: 'Manage Products',
                icon: Icons.list,
                color: Colors.blue,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AdminProducts()),
                  );
                },
              ),
              _ActionCard(
                title: 'Order Management',
                icon: Icons.shopping_bag,
                color: Colors.green,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => OrderManagement()),
                  );
                },
              ),
              _ActionCard(
                title: 'Category Management',
                icon: Icons.category,
                color: Colors.purple,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CategoriesManagement(),
                    ),
                  );
                },
              ),
              _ActionCard(
                title: 'User Management',
                icon: Icons.people,
                color: Colors.purple,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => UserManagement()),
                  );
                },
              ),
              _ActionCard(
                title: 'Generate Reports',
                icon: Icons.analytics,
                color: Colors.orange,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ReportsScreen()),
                  );
                },
              ),
              _ActionCard(
                title: 'Message Support',
                icon: Icons.support_agent,
                color: Colors.red,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SupportMessagesScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  double _calculateTotalRevenue(QuerySnapshot? snapshot) {
    if (snapshot == null) return 0.0;
    double total = 0.0;
    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      total += (data['totalAmount'] ?? 0.0).toDouble();
    }
    return total;
  }

  int _getRecentOrdersCount(QuerySnapshot? snapshot) {
    if (snapshot == null) return 0;
    final weekAgo = DateTime.now().subtract(Duration(days: 7));
    int count = 0;
    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final orderDate = (data['orderDate'] as Timestamp).toDate();
      if (orderDate.isAfter(weekAgo)) {
        count++;
      }
    }
    return count;
  }
}

class _RecentActivitySection extends StatefulWidget {
  @override
  State<_RecentActivitySection> createState() => _RecentActivitySectionState();
}

class _RecentActivitySectionState extends State<_RecentActivitySection> {
  bool _showAll = false;
  DateTimeRange? _selectedDateRange;
  final int _initialLimit = 5;

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange,
    );

    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
      });
    }
  }

  void _clearDateRange() {
    setState(() {
      _selectedDateRange = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: _buildQuery().snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final orders = snapshot.data!.docs;
        final hasMoreOrders = orders.length == (_showAll ? 20 : _initialLimit);

        return Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.access_time, color: Colors.blue),
                    SizedBox(width: 8),
                    Text(
                      'Recent Activity',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    // Date range filter button
                    IconButton(
                      icon: Icon(Icons.date_range, size: 20),
                      onPressed: () => _selectDateRange(context),
                      tooltip: 'Filter by date range',
                    ),
                  ],
                ),

                // Date range display
                if (_selectedDateRange != null) ...[
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.filter_alt, size: 16, color: Colors.blue),
                      SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.start)} - ${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.end)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      GestureDetector(
                        onTap: _clearDateRange,
                        child: Icon(Icons.close, size: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                ],

                SizedBox(height: 12),

                if (orders.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      children: [
                        Icon(Icons.receipt_long, size: 48, color: Colors.grey),
                        SizedBox(height: 8),
                        Text(
                          _selectedDateRange != null
                              ? 'No orders in selected date range'
                              : 'No recent orders',
                          style: TextStyle(color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: [
                      ...orders.map((order) {
                        final data = order.data() as Map<String, dynamic>;
                        final amount = (data['totalAmount'] ?? 0.0).toDouble();
                        final date = (data['orderDate'] as Timestamp).toDate();
                        final status = data['status'] ?? 'pending';

                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: _getStatusColor(status),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Order #${order.id.substring(0, 8)}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      DateFormat(
                                        'MMM dd, yyyy - HH:mm',
                                      ).format(date),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '\$${amount.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),

                      // Show More/Less button
                      if (hasMoreOrders || _showAll) ...[
                        SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          child: TextButton(
                            onPressed: () {
                              setState(() {
                                _showAll = !_showAll;
                              });
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.blue,
                              padding: EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _showAll ? 'Show Less' : 'Show More',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  _showAll
                                      ? Icons.expand_less
                                      : Icons.expand_more,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Query _buildQuery() {
    Query query = FirebaseFirestore.instance
        .collection('orders')
        .orderBy('orderDate', descending: true);

    // Apply date range filter if selected
    if (_selectedDateRange != null) {
      query = query
          .where(
            'orderDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(
              _selectedDateRange!.start,
            ),
          )
          .where(
            'orderDate',
            isLessThanOrEqualTo: Timestamp.fromDate(
              _selectedDateRange!.end.add(Duration(days: 1)),
            ),
          );
    }

    // Apply limit based on showAll state
    if (!_showAll) {
      query = query.limit(_initialLimit);
    } else {
      query = query.limit(20); // Increase limit when showing all
    }

    return query;
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'delivered':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String subtitle;
  final VoidCallback? onTap;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 24, color: color),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Add this widget to replace the chart
class _SimpleBarChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  const _SimpleBarChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final maxValue = data.isNotEmpty
        ? data.map((e) => e['amount']).reduce((a, b) => a > b ? a : b)
        : 100.0;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sales Overview',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Container(
              height: 150,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: data.map((item) {
                  final height = (item['amount'] / maxValue) * 100;
                  return Expanded(
                    child: Column(
                      children: [
                        Text(
                          '\$${item['amount'].toStringAsFixed(0)}',
                          style: TextStyle(fontSize: 10),
                        ),
                        SizedBox(height: 4),
                        Expanded(
                          child: Container(
                            margin: EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            height: height,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(item['day'], style: TextStyle(fontSize: 10)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color),
              SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
