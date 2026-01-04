import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReturnRequestDialog extends StatefulWidget {
  final String orderId;
  final String? userId; // Add user ID to identify who's making the request

  const ReturnRequestDialog({Key? key, required this.orderId, this.userId})
    : super(key: key);

  @override
  _ReturnRequestDialogState createState() => _ReturnRequestDialogState();
}

class _ReturnRequestDialogState extends State<ReturnRequestDialog> {
  String? _selectedReason;
  final TextEditingController _descriptionController = TextEditingController();
  final List<String> _returnReasons = [
    'Item defective or not working',
    'Item damaged',
    'Wrong item received',
    'Item not as described',
    'Changed my mind',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.reply, color: Color(0xFFfd6f3e)),
          SizedBox(width: 8),
          Text('Request Return'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Please select a reason for return:',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            SizedBox(height: 16),
            ..._returnReasons
                .map(
                  (reason) => Card(
                    margin: EdgeInsets.only(bottom: 8),
                    child: RadioListTile<String>(
                      title: Text(reason),
                      value: reason,
                      groupValue: _selectedReason,
                      onChanged: (value) {
                        setState(() {
                          _selectedReason = value;
                        });
                      },
                      activeColor: Color(0xFFfd6f3e),
                    ),
                  ),
                )
                .toList(),
            SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Additional details (optional)',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Go Back'),
        ),
        ElevatedButton(
          onPressed: _selectedReason != null ? _submitReturnRequest : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFFfd6f3e),
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: Text('Submit Request'),
        ),
      ],
    );
  }

  Future<void> _submitReturnRequest() async {
    try {
      final timestamp = DateTime.now();

      // 1. Update the order document with refund status
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(widget.orderId)
          .update({
            'refundStatus': 'requested', // ← This goes to orders collection
            'refundRequestedAt': timestamp,
            'returnReason': _selectedReason,
            'returnDescription': _descriptionController.text,
            'updatedAt': timestamp,
          });

      // 2. ALSO create a support message for admin to see
      // MAKE SURE the category is exactly 'Return/Refund'
      await FirebaseFirestore.instance.collection('support_messages').add({
        'type': 'return_request',
        'orderId': widget.orderId,
        'userId': widget.userId ?? 'unknown', // Provide default if null
        'name': 'Return Request',
        'email': 'customer@example.com', // You should get actual email
        'category': 'Return/Refund', // ← MUST BE THIS EXACT STRING
        'message':
            'Return Request for Order #${widget.orderId.substring(0, 8)}\n'
            'Reason: $_selectedReason\n'
            'Details: ${_descriptionController.text}',
        'status': 'new', // ← MUST START WITH 'new'
        'createdAt': timestamp,
        'updatedAt': timestamp,
      });

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Return request submitted successfully!',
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
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Error submitting return request: $e',
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }
}
