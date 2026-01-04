import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shopping_app/features/orders/dialogs/return_request_dialog.dart';
import '../../core/providers/order_provider.dart';

class OrderHistory extends StatefulWidget {
  @override
  _OrderHistoryState createState() => _OrderHistoryState();
}

class _OrderHistoryState extends State<OrderHistory> {
  bool _isInitialized = false;
  String _selectedFilter = 'all'; // 'all', 'delivered', 'cancelled', 'refund'

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      orderProvider.loadOrders();
      _isInitialized = true;
    }
  }

  void _showReturnConfirmation(BuildContext context, String orderId) {
    final user = FirebaseAuth.instance.currentUser;
    showDialog(
      context: context,
      builder: (context) => ReturnRequestDialog(
        orderId: orderId,
        userId: user?.uid ?? 'unknown_user',
      ),
    );
  }

  // Check if order can be returned
  bool _canReturn(Order order) {
    if (order.status != 'delivered') return false;

    // Check if delivered within last 30 days
    final canReturnWithinTime = order.orderDate.isAfter(
      DateTime.now().subtract(Duration(days: 30)),
    );

    // Check refund status - can request if none or rejected
    final canRequestReturn =
        canReturnWithinTime && (order.refundStatus == 'none');

    return canRequestReturn;
  }

  // Check if refund was rejected
  bool _isRefundRejected(Order order) {
    return order.refundStatus == 'rejected';
  }

  // Check if refund is approved/processed
  bool _isRefundApproved(Order order) {
    return order.refundStatus == 'approved' ||
        order.refundStatus == 'processed';
  }

  // Filter orders based on selected filter
  List<Order> _getFilteredOrders(List<Order> orders) {
    switch (_selectedFilter) {
      case 'delivered':
        return orders.where((order) => order.status == 'delivered').toList();
      case 'cancelled':
        return orders.where((order) => order.status == 'cancelled').toList();
      case 'refund':
        return orders.where((order) => order.refundStatus != 'none').toList();
      default:
        return orders;
    }
  }

  // Get refund status chip
  Widget _buildRefundStatusChip(String refundStatus) {
    Color backgroundColor;
    Color textColor;
    String statusText;
    IconData icon;

    switch (refundStatus.toLowerCase()) {
      case 'requested':
        backgroundColor = Colors.orange[50]!;
        textColor = Colors.orange[800]!;
        statusText = 'Refund Requested';
        icon = Icons.pending;
        break;
      case 'approved':
        backgroundColor = Colors.blue[50]!;
        textColor = Colors.blue[800]!;
        statusText = 'Refund Approved';
        icon = Icons.check_circle_outline;
        break;
      case 'processed':
        backgroundColor = Colors.green[50]!;
        textColor = Colors.green[800]!;
        statusText = 'Refund Processed';
        icon = Icons.done_all;
        break;
      case 'rejected':
        backgroundColor = Colors.red[50]!;
        textColor = Colors.red[800]!;
        statusText = 'Refund Rejected';
        icon = Icons.cancel;
        break;
      default:
        return SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          SizedBox(width: 4),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  // Get order status chip
  Widget _buildOrderStatusChip(String status) {
    Color backgroundColor;
    Color textColor;
    String statusText;

    switch (status.toLowerCase()) {
      case 'pending':
        backgroundColor = Colors.orange[50]!;
        textColor = Colors.orange[800]!;
        statusText = 'Pending';
        break;
      case 'processing':
        backgroundColor = Colors.blue[50]!;
        textColor = Colors.blue[800]!;
        statusText = 'Processing';
        break;
      case 'shipped':
        backgroundColor = Colors.purple[50]!;
        textColor = Colors.purple[800]!;
        statusText = 'Shipped';
        break;
      case 'delivered':
        backgroundColor = Colors.green[50]!;
        textColor = Colors.green[800]!;
        statusText = 'Delivered';
        break;
      case 'cancelled':
        backgroundColor = Colors.red[50]!;
        textColor = Colors.red[800]!;
        statusText = 'Cancelled';
        break;
      default:
        backgroundColor = Colors.grey[100]!;
        textColor = Colors.grey[800]!;
        statusText = status;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  // Build the appropriate action button based on refund status
  Widget _buildActionButton(BuildContext context, Order order) {
    final canReturn = _canReturn(order);
    final isRejected = _isRefundRejected(order);
    final isApproved = _isRefundApproved(order);
    final hasRefund = order.refundStatus != 'none';

    if (canReturn) {
      // Show Request Return button
      return OutlinedButton(
        onPressed: () => _showReturnConfirmation(context, order.id),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Color(0xFFfd6f3e)),
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        ),
        child: Row(
          children: [
            Icon(Icons.reply, size: 16, color: Color(0xFFfd6f3e)),
            SizedBox(width: 4),
            Text('Request Return', style: TextStyle(color: Color(0xFFfd6f3e))),
          ],
        ),
      );
    } else if (isRejected) {
      // Show View Details button with red color for rejected
      return OutlinedButton(
        onPressed: () => _showRefundDetails(context, order),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.red),
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        ),
        child: Row(
          children: [
            Icon(Icons.info, size: 16, color: Colors.red),
            SizedBox(width: 4),
            Text('View Details', style: TextStyle(color: Colors.red)),
          ],
        ),
      );
    } else if (isApproved || (hasRefund && !canReturn)) {
      // Show View Details button with blue color for approved/processed
      return OutlinedButton(
        onPressed: () => _showRefundDetails(context, order),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.blue),
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        ),
        child: Row(
          children: [
            Icon(Icons.info, size: 16, color: Colors.blue),
            SizedBox(width: 4),
            Text('View Details', style: TextStyle(color: Colors.blue)),
          ],
        ),
      );
    }

    return SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    final historicalOrders = orderProvider.orders
        .where(
          (order) => order.status == 'delivered' || order.status == 'cancelled',
        )
        .toList();

    final filteredOrders = _getFilteredOrders(historicalOrders);

    return Column(
      children: [
        // Filter chips
        Container(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          color: Colors.grey[50],
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  isSelected: _selectedFilter == 'all',
                  onTap: () => setState(() => _selectedFilter = 'all'),
                ),
                SizedBox(width: 8),
                _FilterChip(
                  label: 'Delivered',
                  isSelected: _selectedFilter == 'delivered',
                  onTap: () => setState(() => _selectedFilter = 'delivered'),
                ),
                SizedBox(width: 8),
                _FilterChip(
                  label: 'Cancelled',
                  isSelected: _selectedFilter == 'cancelled',
                  onTap: () => setState(() => _selectedFilter = 'cancelled'),
                ),
                SizedBox(width: 8),
                _FilterChip(
                  label: 'Refund',
                  isSelected: _selectedFilter == 'refund',
                  onTap: () => setState(() => _selectedFilter = 'refund'),
                ),
              ],
            ),
          ),
        ),

        Expanded(
          child: filteredOrders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'No ${_selectedFilter != 'all' ? _selectedFilter : ''} orders',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'You don\'t have any $_selectedFilter orders yet',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    await orderProvider.loadOrders();
                  },
                  color: Color(0xFFfd6f3e),
                  child: ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = filteredOrders[index];
                      final hasRefund = order.refundStatus != 'none';

                      return Card(
                        margin: EdgeInsets.only(bottom: 16),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Order header
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Order #${order.id.substring(0, 8)}',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        DateFormat(
                                          'dd MMM yyyy, hh:mm a',
                                        ).format(order.orderDate),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                  _buildOrderStatusChip(order.status),
                                ],
                              ),

                              SizedBox(height: 12),

                              // Refund status if applicable
                              if (hasRefund)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildRefundStatusChip(order.refundStatus),

                                    // Show refund details summary
                                    if (order.returnReason != null)
                                      Padding(
                                        padding: EdgeInsets.only(top: 8),
                                        child: Text(
                                          'Reason: ${order.returnReason}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                      ),

                                    if (order.returnDescription != null &&
                                        order.returnDescription!.isNotEmpty)
                                      Padding(
                                        padding: EdgeInsets.only(top: 4),
                                        child: Text(
                                          '${order.returnDescription}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey,
                                            fontStyle: FontStyle.italic,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),

                                    // Show refund timestamps
                                    if (order.refundRequestedAt != null)
                                      Padding(
                                        padding: EdgeInsets.only(top: 4),
                                        child: Text(
                                          'Requested: ${DateFormat('dd MMM yyyy').format(order.refundRequestedAt!)}',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),

                                    if (order.refundProcessedAt != null)
                                      Padding(
                                        padding: EdgeInsets.only(top: 2),
                                        child: Text(
                                          'Processed: ${DateFormat('dd MMM yyyy').format(order.refundProcessedAt!)}',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),

                                    SizedBox(height: 12),
                                  ],
                                ),

                              // Cancellation reason if cancelled
                              if (order.status == 'cancelled' &&
                                  order.cancellationReason != null)
                                Padding(
                                  padding: EdgeInsets.only(bottom: 12),
                                  child: Text(
                                    'Cancelled: ${order.cancellationReason}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.red[700],
                                    ),
                                  ),
                                ),

                              // Order items summary
                              Text(
                                'Items (${order.items.length})',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 8),

                              ...order.items
                                  .take(2)
                                  .map(
                                    (item) => Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 8.0,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: Colors.grey[100],
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              image: item.imageUrl != null
                                                  ? DecorationImage(
                                                      image: NetworkImage(
                                                        item.imageUrl!,
                                                      ),
                                                      fit: BoxFit.cover,
                                                    )
                                                  : null,
                                            ),
                                            child: item.imageUrl == null
                                                ? Icon(
                                                    Icons.shopping_bag,
                                                    size: 20,
                                                    color: Colors.grey,
                                                  )
                                                : null,
                                          ),
                                          SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.name,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                Text(
                                                  'Qty: ${item.quantity} × \$${item.price.toStringAsFixed(2)}',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),

                              if (order.items.length > 2)
                                Text(
                                  '+ ${order.items.length - 2} more items',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),

                              SizedBox(height: 16),
                              Divider(),

                              // Total and actions
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Total Amount',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      Text(
                                        '\$${order.totalAmount.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFfd6f3e),
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Action button (Request Return or View Details)
                                  _buildActionButton(context, order),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  void _showRefundDetails(BuildContext context, Order order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.receipt, color: Color(0xFFfd6f3e)),
            SizedBox(width: 8),
            Text('Refund Details'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Order #${order.id.substring(0, 8)}',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 16),

              // Status indicator
              Center(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: _getRefundDialogColor(order.refundStatus),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getRefundDialogIcon(order.refundStatus),
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        order.refundStatus.toUpperCase(),
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 20),

              // Refund Information
              _buildDetailRow(
                icon: Icons.payment,
                title: 'Refund Amount',
                value: '\$${order.totalAmount.toStringAsFixed(2)}',
                color: Color(0xFFfd6f3e),
              ),

              _buildDetailRow(
                icon: Icons.calendar_today,
                title: 'Order Date',
                value: DateFormat('dd MMM yyyy').format(order.orderDate),
              ),

              if (order.returnReason != null)
                _buildDetailRow(
                  icon: Icons.help_outline,
                  title: 'Reason for Return',
                  value: order.returnReason!,
                  isMultiline: true,
                ),

              if (order.returnDescription != null &&
                  order.returnDescription!.isNotEmpty)
                _buildDetailRow(
                  icon: Icons.description,
                  title: 'Additional Details',
                  value: order.returnDescription!,
                  isMultiline: true,
                ),

              if (order.refundRequestedAt != null)
                _buildDetailRow(
                  icon: Icons.schedule,
                  title: 'Request Submitted',
                  value: DateFormat(
                    'dd MMM yyyy, hh:mm a',
                  ).format(order.refundRequestedAt!),
                ),

              if (order.refundProcessedAt != null)
                _buildDetailRow(
                  icon: Icons.done_all,
                  title: 'Refund Processed',
                  value: DateFormat(
                    'dd MMM yyyy, hh:mm a',
                  ).format(order.refundProcessedAt!),
                ),

              SizedBox(height: 16),

              // Special message for rejected refunds
              if (order.refundStatus == 'rejected')
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red[100]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: Colors.red[800]),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Your refund request was rejected. You can contact support for more information.',
                          style: TextStyle(
                            color: Colors.red[800],
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              if (order.refundStatus == 'approved')
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[100]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue[800]),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Your refund has been approved and will be processed shortly.',
                          style: TextStyle(
                            color: Colors.blue[800],
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              if (order.refundStatus == 'processed')
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green[100]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green[800]),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Your refund has been successfully processed. It may take 3-5 business days to appear in your account.',
                          style: TextStyle(
                            color: Colors.green[800],
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          // if (order.refundStatus == 'rejected')
          //   TextButton(
          //     onPressed: () {
          //       Navigator.pop(context);
          //       // Optionally open support or contact page
          //     },
          //     child: Text(
          //       'Contact Support',
          //       style: TextStyle(color: Colors.red),
          //     ),
          //   ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String title,
    required String value,
    Color? color,
    bool isMultiline = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: isMultiline
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: color ?? Colors.grey[700]),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: color ?? Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: isMultiline ? 3 : 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getRefundDialogColor(String status) {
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

  IconData _getRefundDialogIcon(String status) {
    switch (status.toLowerCase()) {
      case 'requested':
        return Icons.pending;
      case 'approved':
        return Icons.check_circle;
      case 'processed':
        return Icons.done_all;
      case 'rejected':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }
}

// Filter Chip Widget
class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFFfd6f3e) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Color(0xFFfd6f3e) : Colors.grey[300]!,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Color(0xFFfd6f3e).withOpacity(0.3),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
