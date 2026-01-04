import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/core/providers/order_provider.dart';

class CancelOrderDialog extends StatefulWidget {
  final String orderId;

  const CancelOrderDialog({Key? key, required this.orderId}) : super(key: key);

  @override
  _CancelOrderDialogState createState() => _CancelOrderDialogState();
}

class _CancelOrderDialogState extends State<CancelOrderDialog> {
  String? _selectedReason;
  final TextEditingController _otherController = TextEditingController();
  final List<String> _cancellationReasons = [
    'Changed my mind',
    'Found better price',
    'Ordered by mistake',
    'Shipping takes too long',
    'Item no longer needed',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Cancel Order'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Please select a reason for cancellation:'),
          SizedBox(height: 16),
          ..._cancellationReasons
              .map(
                (reason) => RadioListTile<String>(
                  title: Text(reason),
                  value: reason,
                  groupValue: _selectedReason,
                  onChanged: (value) {
                    setState(() {
                      _selectedReason = value;
                    });
                  },
                ),
              )
              .toList(),
          if (_selectedReason == 'Other')
            TextField(
              controller: _otherController,
              decoration: InputDecoration(
                labelText: 'Please specify',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _selectedReason != null ? _confirmCancellation : null,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: Text('Confirm Cancellation'),
        ),
      ],
    );
  }

  Future<void> _confirmCancellation() async {
    try {
      final reason = _selectedReason == 'Other'
          ? _otherController.text
          : _selectedReason;

      await Provider.of<OrderProvider>(
        context,
        listen: false,
      ).cancelOrder(widget.orderId, reason!);

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Order cancelled successfully!',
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Error cancelling order: $e',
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
    _otherController.dispose();
    super.dispose();
  }
}
