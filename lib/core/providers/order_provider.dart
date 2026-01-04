import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'cart_provider.dart';

class Order {
  final String id;
  final String userId;
  final List<CartItem> items;
  final double totalAmount;
  final DateTime orderDate;
  final String status;
  final String? cancellationReason;
  final DateTime? cancelledAt;
  final String refundStatus;
  final String? returnReason;
  final String? returnDescription;
  final DateTime? refundRequestedAt;
  final DateTime? refundProcessedAt;
  final String paymentMethod; // Add payment method

  Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.orderDate,
    this.status = 'pending',
    this.cancellationReason,
    this.cancelledAt,
    this.refundStatus = 'none',
    this.returnReason,
    this.returnDescription,
    this.refundRequestedAt,
    this.refundProcessedAt,
    this.paymentMethod = 'cod', // Default to COD
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'items': items
          .map(
            (item) => {
              'productId': item.productId,
              'name': item.name,
              'price': item.price,
              'quantity': item.quantity,
              'imageUrl': item.imageUrl,
            },
          )
          .toList(),
      'totalAmount': totalAmount,
      'orderDate': Timestamp.fromDate(orderDate),
      'status': status,
      'cancellationReason': cancellationReason,
      'cancelledAt': cancelledAt != null
          ? Timestamp.fromDate(cancelledAt!)
          : null,
      'refundStatus': refundStatus,
      'returnReason': returnReason,
      'returnDescription': returnDescription,
      'refundRequestedAt': refundRequestedAt != null
          ? Timestamp.fromDate(refundRequestedAt!)
          : null,
      'refundProcessedAt': refundProcessedAt != null
          ? Timestamp.fromDate(refundProcessedAt!)
          : null,
      'paymentMethod': paymentMethod, // Add to Firestore
      'createdAt': Timestamp.fromDate(orderDate),
      'updatedAt': Timestamp.now(),
    };
  }

  factory Order.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Order(
      id: doc.id,
      userId: data['userId'] ?? '',
      items: List<CartItem>.from(
        (data['items'] as List).map(
          (item) => CartItem(
            productId: item['productId'] ?? '',
            name: item['name'] ?? '',
            price: (item['price'] ?? 0.0).toDouble(),
            quantity: item['quantity'] ?? 1,
            imageUrl: item['imageUrl'],
          ),
        ),
      ),
      totalAmount: (data['totalAmount'] ?? 0.0).toDouble(),
      orderDate: (data['orderDate'] as Timestamp).toDate(),
      status: data['status'] ?? 'pending',
      cancellationReason: data['cancellationReason'],
      cancelledAt: data['cancelledAt'] != null
          ? (data['cancelledAt'] as Timestamp).toDate()
          : null,
      refundStatus: data['refundStatus'] ?? 'none',
      returnReason: data['returnReason'],
      returnDescription: data['returnDescription'],
      refundRequestedAt: data['refundRequestedAt'] != null
          ? (data['refundRequestedAt'] as Timestamp).toDate()
          : null,
      refundProcessedAt: data['refundProcessedAt'] != null
          ? (data['refundProcessedAt'] as Timestamp).toDate()
          : null,
      paymentMethod: data['paymentMethod'] ?? 'cod', // Read from Firestore
    );
  }

  // Helper method to get payment method display name
  String get paymentMethodDisplayName {
    switch (paymentMethod.toLowerCase()) {
      case 'paypal':
        return 'PayPal';
      case 'card':
      case 'credit_card':
      case 'debit_card':
        return 'Card';
      case 'cod':
      case 'cash_on_delivery':
        return 'Cash on Delivery';
      case 'google_pay':
        return 'Google Pay';
      case 'apple_pay':
        return 'Apple Pay';
      default:
        return paymentMethod;
    }
  }

  // Helper method to get payment icon
  IconData get paymentIcon {
    switch (paymentMethod.toLowerCase()) {
      case 'paypal':
        return Icons.payments;
      case 'card':
      case 'credit_card':
      case 'debit_card':
        return Icons.credit_card;
      case 'cod':
      case 'cash_on_delivery':
        return Icons.local_shipping;
      case 'google_pay':
        return Icons.phone_android;
      case 'apple_pay':
        return Icons.phone_iphone;
      default:
        return Icons.payment;
    }
  }

  // Helper method to get payment color
  Color get paymentColor {
    switch (paymentMethod.toLowerCase()) {
      case 'paypal':
        return Colors.blue;
      case 'card':
      case 'credit_card':
      case 'debit_card':
        return Colors.green;
      case 'cod':
      case 'cash_on_delivery':
        return Colors.orange;
      case 'google_pay':
        return Colors.purple;
      case 'apple_pay':
        return Colors.black;
      default:
        return Colors.grey;
    }
  }
}

class OrderProvider with ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;
  String _error = '';

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String get error => _error;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> placeOrder(
    List<CartItem> items,
    double totalAmount, {
    String paymentMethod = 'cod',
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final orderId = _firestore.collection('orders').doc().id;

      final order = Order(
        id: orderId,
        userId: user.uid,
        items: List.from(items),
        totalAmount: totalAmount,
        orderDate: DateTime.now(),
        paymentMethod: paymentMethod,
      );

      // Save to Firestore
      await _firestore.collection('orders').doc(orderId).set(order.toMap());

      _orders.insert(0, order);
      notifyListeners();
    } catch (e) {
      _error = 'Error placing order: $e';
      rethrow;
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> loadOrders() async {
    final user = _auth.currentUser;
    if (user == null) return;

    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: user.uid)
          .orderBy('orderDate', descending: true)
          .get();

      _orders = snapshot.docs.map((doc) => Order.fromFirestore(doc)).toList();
      notifyListeners();
    } catch (e) {
      _error = 'Error loading orders: $e';
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> cancelOrder(String orderId, String reason) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': 'cancelled',
        'cancellationReason': reason,
        'cancelledAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });

      // Update local state
      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index != -1) {
        final oldOrder = _orders[index];
        _orders[index] = Order(
          id: oldOrder.id,
          userId: oldOrder.userId,
          items: oldOrder.items,
          totalAmount: oldOrder.totalAmount,
          orderDate: oldOrder.orderDate,
          status: 'cancelled',
          cancellationReason: reason,
          cancelledAt: DateTime.now(),
          refundStatus: oldOrder.refundStatus,
          returnReason: oldOrder.returnReason,
          returnDescription: oldOrder.returnDescription,
          refundRequestedAt: oldOrder.refundRequestedAt,
          refundProcessedAt: oldOrder.refundProcessedAt,
          paymentMethod: oldOrder.paymentMethod,
        );
        notifyListeners();
      }
    } catch (e) {
      _error = 'Error cancelling order: $e';
      rethrow;
    }
  }

  Future<void> requestReturn(
    String orderId,
    String reason,
    String description,
  ) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'refundStatus': 'requested',
        'returnReason': reason,
        'returnDescription': description,
        'refundRequestedAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });

      // Update local state
      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index != -1) {
        final oldOrder = _orders[index];
        _orders[index] = Order(
          id: oldOrder.id,
          userId: oldOrder.userId,
          items: oldOrder.items,
          totalAmount: oldOrder.totalAmount,
          orderDate: oldOrder.orderDate,
          status: oldOrder.status,
          cancellationReason: oldOrder.cancellationReason,
          cancelledAt: oldOrder.cancelledAt,
          refundStatus: 'requested',
          returnReason: reason,
          returnDescription: description,
          refundRequestedAt: DateTime.now(),
          refundProcessedAt: oldOrder.refundProcessedAt,
          paymentMethod: oldOrder.paymentMethod,
        );
        notifyListeners();
      }
    } catch (e) {
      _error = 'Error requesting return: $e';
      rethrow;
    }
  }

  // Get order by ID
  Order? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  // Get orders by status
  List<Order> getOrdersByStatus(String status) {
    return _orders.where((order) => order.status == status).toList();
  }

  // Get orders by payment method
  List<Order> getOrdersByPaymentMethod(String paymentMethod) {
    return _orders
        .where((order) => order.paymentMethod == paymentMethod)
        .toList();
  }

  // Get payment statistics
  Map<String, dynamic> getPaymentStatistics() {
    final paidOrders = _orders
        .where((order) => order.paymentMethod != 'cod')
        .toList();
    final codOrders = _orders
        .where((order) => order.paymentMethod == 'cod')
        .toList();

    double totalPaid = paidOrders.fold(
      0,
      (sum, order) => sum + order.totalAmount,
    );
    double totalCOD = codOrders.fold(
      0,
      (sum, order) => sum + order.totalAmount,
    );

    return {
      'totalOrders': _orders.length,
      'paidOrders': paidOrders.length,
      'codOrders': codOrders.length,
      'totalPaidAmount': totalPaid,
      'totalCODAmount': totalCOD,
    };
  }

  // Admin method to update order status
  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': status,
        'updatedAt': Timestamp.now(),
        if (status == 'delivered') 'deliveredAt': Timestamp.now(),
      });
    } catch (e) {
      _error = 'Error updating order status: $e';
      rethrow;
    }
  }

  // Admin method to update refund status
  Future<void> updateRefundStatus(String orderId, String refundStatus) async {
    try {
      final updateData = {
        'refundStatus': refundStatus,
        'updatedAt': Timestamp.now(),
      };

      if (refundStatus == 'processed') {
        updateData['refundProcessedAt'] = Timestamp.now();
      }

      await _firestore.collection('orders').doc(orderId).update(updateData);
    } catch (e) {
      _error = 'Error updating refund status: $e';
      rethrow;
    }
  }

  // Stream for real-time order updates
  Stream<List<Order>> get ordersStream {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: user.uid)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Order.fromFirestore(doc)).toList(),
        );
  }

  // Admin stream for all orders
  Stream<List<Order>> get allOrdersStream {
    return _firestore
        .collection('orders')
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Order.fromFirestore(doc)).toList(),
        );
  }

  // Stream for orders by payment method (admin)
  Stream<List<Order>> getOrdersByPaymentMethodStream(String paymentMethod) {
    return _firestore
        .collection('orders')
        .where('paymentMethod', isEqualTo: paymentMethod)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Order.fromFirestore(doc)).toList(),
        );
  }

  void setState(void Function() fn) {
    fn();
    notifyListeners();
  }
}
