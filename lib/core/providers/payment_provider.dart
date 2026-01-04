// lib/core/providers/payment_provider.dart
import 'package:flutter/material.dart';

class PaymentProvider with ChangeNotifier {
  String? _selectedMethod;

  String? get selectedMethod => _selectedMethod;

  void selectPaymentMethod(String method) {
    _selectedMethod = method;
    notifyListeners();
  }

  Future<bool> processPayment({
    required double amount,
    required String paymentMethod,
  }) async {
    // Simulate API call for payment processing
    await Future.delayed(Duration(seconds: 2));

    // For demo purposes, assume all payments succeed
    // In real app, integrate with actual payment gateways like Stripe, PayPal, etc.
    return true;
  }

  void reset() {
    _selectedMethod = null;
    notifyListeners();
  }
}
