import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/providers/order_provider.dart';
import '../../shared/models/cart_model.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  final bool showActions;
  final Function(String)? onCancelPressed;
  final Function(String)? onReturnPressed;

  const OrderCard({
    super.key,
    required this.order,
    this.showActions = true,
    this.onCancelPressed,
    this.onReturnPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                        'dd MMM yyyy',
                      ).format(order.orderDate), // Example: "15 Dec 2023"
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                _buildOrderStatusChip(order.status),
              ],
            ),

            SizedBox(height: 12),

            // Payment method
            Row(
              children: [
                Icon(Icons.payment, size: 16, color: Colors.grey),
                SizedBox(width: 6),
                Text(
                  'Paid with:',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                SizedBox(width: 6),
                _buildPaymentMethodIcon(order.paymentMethod),
              ],
            ),

            SizedBox(height: 16),

            // Order items summary
            Text(
              'Items (${order.items.length})',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            SizedBox(height: 8),

            ...order.items
                .take(2)
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                            image: item.imageUrl != null
                                ? DecorationImage(
                                    image: NetworkImage(item.imageUrl!),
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: TextStyle(fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),

            SizedBox(height: 16),

            Divider(),

            // Total and actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Amount',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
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

                // Action buttons
                if (showActions) _buildActionButtons(context),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    if (order.status == 'delivered') {
      // Check if order was delivered within last 30 days
      final canReturn = order.orderDate.isAfter(
        DateTime.now().subtract(Duration(days: 30)),
      );

      // Also check if refund is not already requested
      final canRequestReturn =
          canReturn &&
          (order.refundStatus == null || order.refundStatus!.isEmpty);

      if (canRequestReturn) {
        return OutlinedButton(
          onPressed: () => onReturnPressed?.call(order.id),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: Color(0xFFfd6f3e)),
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          ),
          child: Row(
            children: [
              Icon(Icons.reply, size: 16, color: Color(0xFFfd6f3e)),
              SizedBox(width: 4),
              Text(
                'Request Return',
                style: TextStyle(color: Color(0xFFfd6f3e)),
              ),
            ],
          ),
        );
      }
    } else if (order.status == 'pending' || order.status == 'processing') {
      return OutlinedButton(
        onPressed: () => onCancelPressed?.call(order.id),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.red),
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        ),
        child: Row(
          children: [
            Icon(Icons.cancel, size: 16, color: Colors.red),
            SizedBox(width: 4),
            Text('Cancel', style: TextStyle(color: Colors.red)),
          ],
        ),
      );
    }

    return SizedBox.shrink();
  }

  Widget _buildOrderStatusChip(String status) {
    Color statusColor;
    Color textColor;
    String statusText;

    switch (status.toLowerCase()) {
      case 'pending':
        statusColor = Colors.orange[50]!;
        textColor = Colors.orange[800]!;
        statusText = 'Pending';
        break;
      case 'processing':
        statusColor = Colors.blue[50]!;
        textColor = Colors.blue[800]!;
        statusText = 'Processing';
        break;
      case 'shipped':
        statusColor = Colors.purple[50]!;
        textColor = Colors.purple[800]!;
        statusText = 'Shipped';
        break;
      case 'delivered':
        statusColor = Colors.green[50]!;
        textColor = Colors.green[800]!;
        statusText = 'Delivered';
        break;
      case 'cancelled':
        statusColor = Colors.red[50]!;
        textColor = Colors.red[800]!;
        statusText = 'Cancelled';
        break;
      default:
        statusColor = Colors.grey[100]!;
        textColor = Colors.grey[800]!;
        statusText = status;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor,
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

  Widget _buildPaymentMethodIcon(String paymentMethod) {
    switch (paymentMethod.toLowerCase()) {
      case 'paypal':
        return Container(
          padding: EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.payments, size: 16, color: Colors.blue),
              SizedBox(width: 4),
              Text(
                'PayPal',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
        );
      case 'card':
      case 'credit_card':
      case 'debit_card':
        return Container(
          padding: EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.credit_card, size: 16, color: Colors.green),
              SizedBox(width: 4),
              Text(
                'Card',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        );
      case 'cod':
      case 'cash_on_delivery':
        return Container(
          padding: EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.orange[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.local_shipping, size: 16, color: Colors.orange),
              SizedBox(width: 4),
              Text(
                'COD',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
        );
      case 'google_pay':
        return Container(
          padding: EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.purple[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.phone_android, size: 16, color: Colors.purple),
              SizedBox(width: 4),
              Text(
                'Google Pay',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.purple,
                ),
              ),
            ],
          ),
        );
      case 'apple_pay':
        return Container(
          padding: EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.phone_iphone, size: 16, color: Colors.white),
              SizedBox(width: 4),
              Text(
                'Apple Pay',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        );
      default:
        return Container(
          padding: EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.payment, size: 16, color: Colors.grey),
              SizedBox(width: 4),
              Text(
                paymentMethod,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        );
    }
  }
}
