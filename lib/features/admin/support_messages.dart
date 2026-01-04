import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../core/widgets/support_widget.dart';

class SupportMessagesScreen extends StatefulWidget {
  @override
  _SupportMessagesScreenState createState() => _SupportMessagesScreenState();
}

class _SupportMessagesScreenState extends State<SupportMessagesScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _filterStatus = 'all';

  Stream<QuerySnapshot> _getCombinedStream() {
    if (_filterStatus == 'all') {
      return _firestore.collection('support_messages').snapshots();
    } else {
      return _firestore
          .collection('support_messages')
          .where('status', isEqualTo: _filterStatus)
          .snapshots();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Support Messages'),
        backgroundColor: Color(0xfff2f2f2),
      ),
      body: Column(
        children: [
          // Filter Header
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Row(
              children: [
                Text(
                  'Customer Support',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Spacer(),
                DropdownButton<String>(
                  value: _filterStatus,
                  items: [
                    DropdownMenuItem(value: 'all', child: Text('All Messages')),
                    DropdownMenuItem(value: 'new', child: Text('New')),
                    DropdownMenuItem(
                      value: 'in_progress',
                      child: Text('In Progress'),
                    ),
                    DropdownMenuItem(
                      value: 'resolved',
                      child: Text('Resolved'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _filterStatus = value!;
                    });
                  },
                ),
              ],
            ),
          ),

          // Messages List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              // stream: _filterStatus == 'all'
              //     ? _firestore
              //           .collection('support_messages')
              //           .orderBy('createdAt', descending: true)
              //           .snapshots()
              //     : _firestore
              //           .collection('support_messages')
              //           .where('status', isEqualTo: _filterStatus)
              //           .orderBy('createdAt', descending: true)
              //           .snapshots(),
              stream: _getCombinedStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.support_agent, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No support messages found'),
                        if (_filterStatus != 'all')
                          Text('Try changing the filter'),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: snapshot.data!.docs.length,
                  // itemBuilder: (context, index) {
                  //   final message = snapshot.data!.docs[index];
                  //   final data = message.data() as Map<String, dynamic>;

                  //   return _SupportMessageCard(
                  //     messageId: message.id,
                  //     name: data['name'] ?? 'Unknown',
                  //     email: data['email'] ?? 'No email',
                  //     category: data['category'] ?? 'General',
                  //     message: data['message'] ?? '',
                  //     status: data['status'] ?? 'new',
                  //     createdAt: (data['createdAt'] as Timestamp).toDate(),
                  //     onStatusUpdate: (newStatus) {
                  //       _updateMessageStatus(message.id, newStatus);
                  //     },
                  //   );
                  // },
                  // In the ListView.builder, add this at the beginning:
                  itemBuilder: (context, index) {
                    final message = snapshot.data!.docs[index];
                    final data = message.data() as Map<String, dynamic>;

                    // ADD THESE DEBUG PRINTS:
                    print('=== Message ${index + 1} ===');
                    print('ID: ${message.id}');
                    print('Category: ${data['category']}');
                    print('Status: ${data['status']}');
                    print('Type: ${data['type']}');
                    print('==================');

                    return _SupportMessageCard(
                      messageId: message.id,
                      name: data['name'] ?? 'Unknown',
                      email: data['email'] ?? 'No email',
                      category: data['category'] ?? 'General',
                      message: data['message'] ?? '',
                      status: data['status'] ?? 'new',
                      createdAt: (data['createdAt'] as Timestamp).toDate(),
                      onStatusUpdate: (newStatus) {
                        _updateMessageStatus(message.id, newStatus);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateMessageStatus(String messageId, String newStatus) async {
    try {
      await _firestore.collection('support_messages').doc(messageId).update({
        'status': newStatus,
        'updatedAt': Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Message status updated to $newStatus')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error updating status: $e')));
    }
  }
}

class _SupportMessageCard extends StatelessWidget {
  final String messageId;
  final String name;
  final String email;
  final String category;
  final String message;
  final String status;
  final DateTime createdAt;
  final Function(String) onStatusUpdate;

  const _SupportMessageCard({
    required this.messageId,
    required this.name,
    required this.email,
    required this.category,
    required this.message,
    required this.status,
    required this.createdAt,
    required this.onStatusUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        email,
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status.toUpperCase().replaceAll('_', ' '),
                    style: TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
              ],
            ),

            SizedBox(height: 8),

            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: Text(
                    category,
                    style: TextStyle(color: Colors.blue, fontSize: 12),
                  ),
                ),
                Spacer(),
                Text(
                  DateFormat('MMM dd, yyyy - HH:mm').format(createdAt),
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),

            SizedBox(height: 12),
            Divider(),
            SizedBox(height: 8),

            Text('Message:', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text(message, style: TextStyle(fontSize: 14, height: 1.4)),

            SizedBox(height: 12),

            // Status Update Buttons
            if (status != 'resolved')
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Update Status:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (status != 'in_progress')
                        _StatusButton(
                          status: 'in_progress',
                          currentStatus: status,
                          label: 'Mark as In Progress',
                          onTap: () => onStatusUpdate('in_progress'),
                        ),
                      _StatusButton(
                        status: 'resolved',
                        currentStatus: status,
                        label: 'Mark as Resolved',
                        onTap: () => onStatusUpdate('resolved'),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'new':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'resolved':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}

class _StatusButton extends StatelessWidget {
  final String status;
  final String currentStatus;
  final String label;
  final VoidCallback onTap;

  const _StatusButton({
    required this.status,
    required this.currentStatus,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: _getStatusColor(status)),
      ),
      child: Text(
        label,
        style: TextStyle(color: _getStatusColor(status), fontSize: 12),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'in_progress':
        return Colors.blue;
      case 'resolved':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
