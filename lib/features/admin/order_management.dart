import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../../core/providers/order_provider.dart';
import '../../core/widgets/support_widget.dart';

class OrderManagement extends StatefulWidget {
  @override
  _OrderManagementState createState() => _OrderManagementState();
}

class _OrderManagementState extends State<OrderManagement> {
  String _filterStatus = 'all';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBar(title: Text('Order Management')),
          // Filter Header
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Row(
              children: [
                Text(
                  'Orders',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Spacer(),
                DropdownButton<String>(
                  value: _filterStatus,
                  items: [
                    DropdownMenuItem(value: 'all', child: Text('All Orders')),
                    DropdownMenuItem(value: 'pending', child: Text('Pending')),
                    DropdownMenuItem(
                      value: 'processing',
                      child: Text('Processing'),
                    ),
                    DropdownMenuItem(value: 'shipped', child: Text('Shipped')),
                    DropdownMenuItem(
                      value: 'delivered',
                      child: Text('Delivered'),
                    ),
                    DropdownMenuItem(
                      value: 'cancelled',
                      child: Text('Cancelled'),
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

          // Orders List using Stream from OrderProvider
          Expanded(
            child: StreamBuilder<List<Order>>(
              stream: Provider.of<OrderProvider>(
                context,
                listen: false,
              ).allOrdersStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_bag, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No orders found'),
                      ],
                    ),
                  );
                }

                List<Order> orders = snapshot.data!;

                // Apply filter
                if (_filterStatus != 'all') {
                  orders = orders
                      .where((order) => order.status == _filterStatus)
                      .toList();
                }

                return ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return _OrderCard(
                      order: order,
                      onStatusUpdate: (newStatus) {
                        Provider.of<OrderProvider>(
                          context,
                          listen: false,
                        ).updateOrderStatus(order.id, newStatus);
                      },
                      onRefundUpdate: (refundStatus) {
                        Provider.of<OrderProvider>(
                          context,
                          listen: false,
                        ).updateRefundStatus(order.id, refundStatus);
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
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final Function(String) onStatusUpdate;
  final Function(String) onRefundUpdate;

  const _OrderCard({
    required this.order,
    required this.onStatusUpdate,
    required this.onRefundUpdate,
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
                Text(
                  'Order #${order.id.substring(0, 8)}',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(order.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    order.status.toUpperCase(),
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),

            SizedBox(height: 8),
            Text('Items: ${order.items.length}'),
            Text('Total: \$${order.totalAmount.toStringAsFixed(2)}'),
            Text('Date: ${_formatDate(order.orderDate)}'),

            if (order.userId != null)
              Text('User ID: ${order.userId.substring(0, 8)}...'),

            if (order.cancellationReason != null) ...[
              SizedBox(height: 8),
              Text(
                'Cancellation Reason: ${order.cancellationReason}',
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ],

            if (order.refundStatus != 'none') ...[
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getRefundStatusColor(order.refundStatus),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'REFUND: ${order.refundStatus.toUpperCase()}',
                  style: TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
            ],

            SizedBox(height: 12),
            Divider(),
            SizedBox(height: 8),

            // Status Update Buttons
            Text(
              'Update Status:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _StatusButton(
                  status: 'processing',
                  currentStatus: order.status,
                  onTap: () => onStatusUpdate('processing'),
                ),
                _StatusButton(
                  status: 'shipped',
                  currentStatus: order.status,
                  onTap: () => onStatusUpdate('shipped'),
                ),
                _StatusButton(
                  status: 'delivered',
                  currentStatus: order.status,
                  onTap: () => onStatusUpdate('delivered'),
                ),
                _StatusButton(
                  status: 'cancelled',
                  currentStatus: order.status,
                  onTap: () => onStatusUpdate('cancelled'),
                ),
              ],
            ),

            // Refund Status Buttons (if applicable)
            if (order.refundStatus == 'requested') ...[
              SizedBox(height: 12),
              Text(
                'Refund Status:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _RefundButton(
                    status: 'approved',
                    currentStatus: order.refundStatus,
                    onTap: () => onRefundUpdate('approved'),
                  ),
                  _RefundButton(
                    status: 'processed',
                    currentStatus: order.refundStatus,
                    onTap: () => onRefundUpdate('processed'),
                  ),
                  _RefundButton(
                    status: 'rejected',
                    currentStatus: order.refundStatus,
                    onTap: () => onRefundUpdate('rejected'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'shipped':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _getRefundStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'requested':
        return Colors.orange;
      case 'approved':
        return Colors.blue;
      case 'processed':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _StatusButton extends StatelessWidget {
  final String status;
  final String currentStatus;
  final VoidCallback onTap;

  const _StatusButton({
    required this.status,
    required this.currentStatus,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrent = status == currentStatus;

    return OutlinedButton(
      onPressed: isCurrent ? null : onTap,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: _getStatusColor(status)),
        backgroundColor: isCurrent
            ? _getStatusColor(status).withOpacity(0.1)
            : null,
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: isCurrent ? _getStatusColor(status) : Colors.grey,
          fontSize: 12,
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'shipped':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class _RefundButton extends StatelessWidget {
  final String status;
  final String currentStatus;
  final VoidCallback onTap;

  const _RefundButton({
    required this.status,
    required this.currentStatus,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrent = status == currentStatus;

    return OutlinedButton(
      onPressed: isCurrent ? null : onTap,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: _getRefundStatusColor(status)),
        backgroundColor: isCurrent
            ? _getRefundStatusColor(status).withOpacity(0.1)
            : null,
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: isCurrent ? _getRefundStatusColor(status) : Colors.grey,
          fontSize: 12,
        ),
      ),
    );
  }

  Color _getRefundStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'requested':
        return Colors.orange;
      case 'approved':
        return Colors.blue;
      case 'processed':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
