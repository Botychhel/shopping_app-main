// features/admin/user_management.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../shared/constants/app_constants.dart';

class UserManagement extends StatefulWidget {
  @override
  _UserManagementState createState() => _UserManagementState();
}

class _UserManagementState extends State<UserManagement> {
  String _searchQuery = '';
  int _usersPerPage = 20;
  DocumentSnapshot? _lastDocument;
  bool _isLoadingMore = false;
  List<DocumentSnapshot> _allUsers = [];
  bool _hasMoreUsers = true;

  @override
  void initState() {
    super.initState();
    _loadInitialUsers();
  }

  Future<void> _loadInitialUsers() async {
    try {
      final query = FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .orderBy('createdAt', descending: true)
          .limit(_usersPerPage);

      final snapshot = await query.get();

      setState(() {
        _allUsers = snapshot.docs;
        _lastDocument = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
        _hasMoreUsers = snapshot.docs.length == _usersPerPage;
      });
    } catch (e) {
      print('Error loading users: $e');
    }
  }

  Future<void> _loadMoreUsers() async {
    if (_isLoadingMore || !_hasMoreUsers) return;

    setState(() => _isLoadingMore = true);

    try {
      final query = FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .orderBy('createdAt', descending: true)
          .startAfterDocument(_lastDocument!)
          .limit(_usersPerPage);

      final snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        setState(() {
          _allUsers.addAll(snapshot.docs);
          _lastDocument = snapshot.docs.last;
          _hasMoreUsers = snapshot.docs.length == _usersPerPage;
        });
      } else {
        setState(() => _hasMoreUsers = false);
      }
    } catch (e) {
      print('Error loading more users: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoadingMore = false);
      }
    }
  }

  Future<void> _refreshUsers() async {
    setState(() {
      _allUsers = [];
      _lastDocument = null;
      _hasMoreUsers = true;
    });
    await _loadInitialUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('User Management'),
      ),
      body: Column(
        children: [
          // Header with Search
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'User Lists',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    IconButton(
                      icon: Icon(Icons.refresh),
                      onPressed: _refreshUsers,
                    ),
                  ],
                ),
                SizedBox(height: 12),
                // Search Bar
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.toLowerCase();
                      });
                    },
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                      hintText: 'Search by name, email, or phone...',
                      hintStyle: TextStyle(color: Colors.grey[500]),
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.search, color: Colors.grey[500]),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, size: 20),
                              onPressed: () {
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // User Stats
          _buildUserStats(),

          // Users List
          Expanded(
            child: _allUsers.isEmpty
                ? Center(child: CircularProgressIndicator())
                : _buildUsersList(),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersList() {
    // Filter users based on search query
    List<DocumentSnapshot> filteredUsers = _allUsers.where((userDoc) {
      final data = userDoc.data() as Map<String, dynamic>;
      final name = data['name']?.toString().toLowerCase() ?? '';
      final email = data['email']?.toString().toLowerCase() ?? '';
      final phone = data['phone']?.toString().toLowerCase() ?? '';
      final displayName = data['displayName']?.toString().toLowerCase() ?? '';

      return _searchQuery.isEmpty ||
          name.contains(_searchQuery) ||
          email.contains(_searchQuery) ||
          phone.contains(_searchQuery) ||
          displayName.contains(_searchQuery);
    }).toList();

    if (filteredUsers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No users found for "$_searchQuery"'),
          ],
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent &&
            !_isLoadingMore &&
            _hasMoreUsers &&
            _searchQuery.isEmpty) {
          _loadMoreUsers();
        }
        return false;
      },
      child: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: filteredUsers.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == filteredUsers.length) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final user = filteredUsers[index];
          final data = user.data() as Map<String, dynamic>;

          return _UserCard(
            userId: user.id,
            data: data,
            onUpdate: _refreshUsers,
          );
        },
      ),
    );
  }

  Widget _buildUserStats() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Container(
            padding: EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard(
                  count: 0,
                  label: 'Total Users',
                  color: Colors.blue,
                  icon: Icons.people,
                  isLoading: true,
                ),
                _buildStatCard(
                  count: 0,
                  label: 'Admins',
                  color: Colors.red,
                  icon: Icons.admin_panel_settings,
                  isLoading: true,
                ),
                _buildStatCard(
                  count: 0,
                  label: 'Customers',
                  color: Colors.green,
                  icon: Icons.person,
                  isLoading: true,
                ),
              ],
            ),
          );
        }

        final users = snapshot.data!.docs;
        final totalUsers = users.length;
        final adminUsers = users.where((user) {
          final data = user.data() as Map<String, dynamic>;
          return data['role'] == 'admin';
        }).length;
        final customerUsers = totalUsers - adminUsers;

        return Container(
          padding: EdgeInsets.all(16),
          color: Colors.white,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatCard(
                count: totalUsers,
                label: 'Total Users',
                color: Colors.blue,
                icon: Icons.people,
              ),
              _buildStatCard(
                count: adminUsers,
                label: 'Admins',
                color: Colors.red,
                icon: Icons.admin_panel_settings,
              ),
              _buildStatCard(
                count: customerUsers,
                label: 'Customers',
                color: Colors.green,
                icon: Icons.person,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard({
    required int count,
    required String label,
    required Color color,
    required IconData icon,
    bool isLoading = false,
  }) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: isLoading
              ? SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: color,
                  ),
                )
              : Icon(icon, color: color, size: 24),
        ),
        SizedBox(height: 8),
        isLoading
            ? Container(
                width: 30,
                height: 18,
                child: LinearProgressIndicator(
                  color: color,
                  backgroundColor: color.withOpacity(0.1),
                ),
              )
            : Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
        SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class _UserCard extends StatefulWidget {
  final String userId;
  final Map<String, dynamic> data;
  final VoidCallback onUpdate;

  const _UserCard({
    required this.userId,
    required this.data,
    required this.onUpdate,
  });

  @override
  __UserCardState createState() => __UserCardState();
}

class __UserCardState extends State<_UserCard> {
  bool _isDeleting = false;

  Future<void> _deleteUser() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${widget.data['name']}?'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('This action cannot be undone and will permanently:'),
              SizedBox(height: 8),
              Padding(
                padding: EdgeInsets.only(left: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• Delete user account'),
                    Text('• Remove all user data'),
                    Text('• Cannot be recovered'),
                  ],
                ),
              ),
              SizedBox(height: 16),
              Text(
                'User details:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text('Name: ${widget.data['name']}'),
              Text('Email: ${widget.data['email']}'),
              Text('Phone: ${widget.data['phone'] ?? 'Not provided'}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete User', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isDeleting = true);

      try {
        // Delete user from Firestore
        await FirebaseFirestore.instance
            .collection(AppConstants.usersCollection)
            .doc(widget.userId)
            .delete();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.data['name']} deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );

        widget.onUpdate();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting user: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        if (mounted) {
          setState(() => _isDeleting = false);
        }
      }
    }
  }

  Future<void> _viewUserDetails() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            _buildProfilePicture(widget.data['imageUrl'], size: 40),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.data['name'] ?? widget.data['displayName'] ?? 'User',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // User Details
              _buildDetailRow('Email:', widget.data['email'] ?? 'No email'),
              if (widget.data['phone'] != null)
                _buildDetailRow('Phone:', widget.data['phone']),
              if (widget.data['address'] != null)
                _buildDetailRow('Address:', widget.data['address']),
              _buildDetailRow(
                'Display Name:',
                widget.data['displayName'] ?? widget.data['name'] ?? 'No name',
              ),
              _buildDetailRow(
                'Joined:',
                widget.data['createdAt'] != null
                    ? DateFormat(
                        'dd MMM yyyy, hh:mm a',
                      ).format((widget.data['createdAt'] as Timestamp).toDate())
                    : 'Unknown',
              ),
              _buildDetailRow(
                'Last Updated:',
                widget.data['updatedAt'] != null
                    ? DateFormat(
                        'dd MMM yyyy, hh:mm a',
                      ).format((widget.data['updatedAt'] as Timestamp).toDate())
                    : 'Never',
              ),
              _buildDetailRow('User ID:', widget.data['uid'] ?? widget.userId),

              SizedBox(height: 16),

              // Status
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _buildStatusChip(
                    'Role: ${widget.data['role']?.toUpperCase() ?? 'CUSTOMER'}',
                    _getRoleColor(widget.data['role']),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 14),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String text, Color color) {
    return Chip(
      label: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color),
    );
  }

  Color _getRoleColor(String? role) {
    switch (role?.toLowerCase()) {
      case 'admin':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.data['name'] ?? widget.data['displayName'] ?? 'No Name';
    final email = widget.data['email'] ?? 'No Email';
    final phone = widget.data['phone'] ?? '';
    final imageUrl = widget.data['imageUrl'];
    final createdAt = widget.data['createdAt'] != null
        ? (widget.data['createdAt'] as Timestamp).toDate()
        : DateTime.now();
    final role = widget.data['role'] ?? 'customer';
    final address = widget.data['address'];

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: _viewUserDetails,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              // Profile Picture
              _buildProfilePicture(imageUrl),

              SizedBox(width: 16),

              // User Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      email,
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    if (phone.isNotEmpty) ...[
                      SizedBox(height: 2),
                      Text(
                        phone,
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                    SizedBox(height: 4),
                    Text(
                      'Joined ${DateFormat('MMM dd, yyyy').format(createdAt)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),

              // Role & Actions
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Role Badge
                  if (role.toLowerCase() == 'admin')
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      margin: EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red),
                      ),
                      child: Text(
                        'ADMIN',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else if (role.toLowerCase() == 'customer')
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      margin: EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue),
                      ),
                      child: Text(
                        'CUSTOMER',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else
                    SizedBox(height: 8),

                  // Delete Button
                  if (_isDeleting)
                    Padding(
                      padding: EdgeInsets.all(4),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else
                    IconButton(
                      icon: Icon(Icons.delete, color: Colors.red, size: 20),
                      onPressed: _deleteUser,
                      tooltip: 'Delete User',
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfilePicture(String? imageUrl, {double size = 48}) {
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey[300]!, width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size / 2),
          child: Image.network(
            imageUrl,
            width: size,
            height: size,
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
              return _buildDefaultAvatar(size: size);
            },
          ),
        ),
      );
    }

    return _buildDefaultAvatar(size: size);
  }

  Widget _buildDefaultAvatar({double size = 48}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey[300]!, width: 2),
      ),
      child: Icon(Icons.person, color: Colors.grey[600], size: size * 0.6),
    );
  }
}
