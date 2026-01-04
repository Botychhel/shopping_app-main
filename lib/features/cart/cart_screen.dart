import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopping_app/features/home/home_screen.dart';
import 'package:shopping_app/features/orders/order_screen.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/providers/order_provider.dart';
import '../../core/providers/payment_provider.dart'; // You'll need to create this
import '../../core/widgets/support_widget.dart';
import 'cart_item_card.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Shopping Cart'),
        backgroundColor: Color(0xfff2f2f2),
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.itemCount == 0) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Your cart is empty'),
                  SizedBox(height: 8),
                  Text('Add some products to get started!'),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: cart.itemCount,
                  itemBuilder: (context, index) {
                    final item = cart.items[index];
                    return CartItemCard(item: item);
                  },
                ),
              ),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.grey.shade300)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total:',
                          style: AppWidget.semiboldTextFeildStyle(),
                        ),
                        Text(
                          '\$${cart.totalAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFfd6f3e),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          _navigateToPayment(context, cart);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFfd6f3e),
                          padding: EdgeInsets.all(16),
                        ),
                        child: Text(
                          'Proceed to Payment',
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _navigateToPayment(BuildContext context, CartProvider cart) {
    if (cart.itemCount == 0) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PaymentMethodScreen(cart: cart)),
    );
  }
}

class PaymentMethodScreen extends StatelessWidget {
  final CartProvider cart;

  const PaymentMethodScreen({super.key, required this.cart});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Select Payment Method'),
        backgroundColor: Color(0xfff2f2f2),
      ),
      body: Consumer<PaymentProvider>(
        builder: (context, paymentProvider, child) {
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.all(16),
                  children: [
                    _buildPaymentOption(
                      context: context,
                      title: 'Credit/Debit Card',
                      icon: Icons.credit_card,
                      description: 'Pay with Visa, MasterCard, etc.',
                      isSelected: paymentProvider.selectedMethod == 'card',
                      onTap: () => paymentProvider.selectPaymentMethod('card'),
                    ),
                    SizedBox(height: 12),
                    _buildPaymentOption(
                      context: context,
                      title: 'PayPal',
                      icon: Icons.payments,
                      description: 'Pay securely with PayPal',
                      isSelected: paymentProvider.selectedMethod == 'paypal',
                      onTap: () =>
                          paymentProvider.selectPaymentMethod('paypal'),
                    ),
                    SizedBox(height: 12),
                    _buildPaymentOption(
                      context: context,
                      title: 'Cash on Delivery',
                      icon: Icons.local_shipping,
                      description: 'Pay when you receive your order',
                      isSelected: paymentProvider.selectedMethod == 'cod',
                      onTap: () => paymentProvider.selectPaymentMethod('cod'),
                    ),
                    SizedBox(height: 12),
                    _buildPaymentOption(
                      context: context,
                      title: 'Google Pay',
                      icon: Icons.phone_android,
                      description: 'Fast payment with Google Pay',
                      isSelected:
                          paymentProvider.selectedMethod == 'google_pay',
                      onTap: () =>
                          paymentProvider.selectPaymentMethod('google_pay'),
                    ),
                    SizedBox(height: 12),
                    _buildPaymentOption(
                      context: context,
                      title: 'Apple Pay',
                      icon: Icons.phone_iphone,
                      description: 'Secure payment with Apple Pay',
                      isSelected: paymentProvider.selectedMethod == 'apple_pay',
                      onTap: () =>
                          paymentProvider.selectPaymentMethod('apple_pay'),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.grey.shade300)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Order Total:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '\$${cart.totalAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFfd6f3e),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          _processPayment(context, cart, paymentProvider);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFfd6f3e),
                          padding: EdgeInsets.all(16),
                          disabledBackgroundColor: Colors.grey.shade300,
                        ),
                        child: Text(
                          'Pay Now',
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPaymentOption({
    required BuildContext context,
    required String title,
    required IconData icon,
    required String description,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? Color(0xFFfd6f3e) : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isSelected
                      ? Color(0xFFfd6f3e).withOpacity(0.1)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isSelected ? Color(0xFFfd6f3e) : Colors.grey.shade600,
                  size: 28,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Radio(
                value: true,
                groupValue: isSelected,
                onChanged: (value) => onTap(),
                activeColor: Color(0xFFfd6f3e),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _processPayment(
    BuildContext context,
    CartProvider cart,
    PaymentProvider paymentProvider,
  ) async {
    if (paymentProvider.selectedMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a payment method'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          Center(child: CircularProgressIndicator(color: Color(0xFFfd6f3e))),
    );

    try {
      // Process payment based on selected method
      bool paymentSuccess = await paymentProvider.processPayment(
        amount: cart.totalAmount,
        paymentMethod: paymentProvider.selectedMethod!,
      );

      // Close loading dialog
      Navigator.pop(context);

      if (paymentSuccess) {
        // If payment successful, place the order
        _placeOrder(context, cart);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment failed. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error processing payment: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _placeOrder(BuildContext context, CartProvider cart) async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final paymentProvider = Provider.of<PaymentProvider>(
      context,
      listen: false,
    );

    try {
      await orderProvider.placeOrder(
        cart.items,
        cart.totalAmount,
        paymentMethod: paymentProvider.selectedMethod!,
      );
      cart.clearCart();

      // Navigate to order confirmation
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => OrderConfirmationScreen()),
        (route) => route.isFirst,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error placing order: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_circle, color: Colors.green, size: 60),
              ),
              SizedBox(height: 24),
              Text(
                'Order Confirmed!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text(
                'Thank you for your purchase',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                'Your order has been placed successfully',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HomeScreen(),
                      ), // Replace with your home screen
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFfd6f3e),
                    padding: EdgeInsets.all(16),
                  ),
                  child: Text(
                    'Continue Shopping',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
              SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => OrderScreen()),
                  );
                },
                child: Text(
                  'View My Orders',
                  style: TextStyle(color: Color(0xFFfd6f3e)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
