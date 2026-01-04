import 'package:flutter/material.dart';
import 'package:shopping_app/features/orders/order_screen.dart';

class ReturnRefundScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Return & Refund Policy'),
        backgroundColor: Color(0xfff2f2f2),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Return Policy
            _PolicySection(
              title: '30-Day Return Policy',
              items: [
                'Items can be returned within 30 days of delivery date',
                'Products must be in original condition with tags attached',
                'Items must be unused and in original packaging',
                'Return shipping costs are the responsibility of the customer',
                'Refunds will be processed within 5-7 business days after we receive the returned item',
              ],
            ),

            // Non-Returnable Items
            _PolicySection(
              title: 'Non-Returnable Items',
              items: [
                'Personalized or custom-made products',
                'Perishable goods (food, flowers, etc.)',
                'Intimate apparel and swimwear (for hygiene reasons)',
                'Digital products and software',
                'Gift cards and vouchers',
              ],
            ),

            // Refund Process
            _PolicySection(
              title: 'Refund Process',
              items: [
                'Initiate return request through "My Orders" section',
                'Print return label and shipping instructions',
                'Package item securely and attach return label',
                'Drop off at designated shipping location',
                'Refund processed upon receipt and inspection of returned item',
                'Refund issued to original payment method',
              ],
            ),

            // Exchange Policy
            _PolicySection(
              title: 'Exchange Policy',
              items: [
                'Exchanges are available for size/color variations',
                'Exchange requests must be made within 30 days of delivery',
                'Item must be in original condition with tags',
                'Customer responsible for exchange shipping costs',
                'If exchange item is unavailable, refund will be issued',
              ],
            ),

            // Damaged or Defective Items
            _PolicySection(
              title: 'Damaged or Defective Items',
              items: [
                'Contact us within 48 hours of delivery for damaged items',
                'Provide photos of damaged product and packaging',
                'We will arrange free return shipping for defective items',
                'Full refund or replacement offered for defective products',
                'Manufacturer warranty applies where applicable',
              ],
            ),

            // How to Initiate Return
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How to Initiate a Return',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    _StepItem(
                      number: 1,
                      title: 'Go to "My Orders"',
                      description: 'Navigate to your order history in the app',
                    ),
                    _StepItem(
                      number: 2,
                      title: 'Select Order',
                      description:
                          'Choose the order containing the item you want to return',
                    ),
                    _StepItem(
                      number: 3,
                      title: 'Initiate Return',
                      description: 'Click "Return Item" and select your reason',
                    ),
                    _StepItem(
                      number: 4,
                      title: 'Print Label',
                      description:
                          'Download and print the return shipping label',
                    ),
                    _StepItem(
                      number: 5,
                      title: 'Ship Item',
                      description:
                          'Package the item and drop off at shipping location',
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        // Navigate to orders screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => OrderScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFfd6f3e),
                      ),
                      child: Text(
                        'Go to My Orders',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Contact Information
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Need Help with Returns?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text('Email: returns@shoppingapp.com'),
                    Text('Phone: +1 (555) 123-RETURN'),
                    SizedBox(height: 8),
                    Text(
                      'Our support team is available Monday-Friday, 9AM-6PM EST to assist with any return-related questions.',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final List<String> items;

  const _PolicySection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            ...items
                .map(
                  (item) => Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '• ',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Expanded(child: Text(item)),
                      ],
                    ),
                  ),
                )
                .toList(),
          ],
        ),
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final int number;
  final String title;
  final String description;

  const _StepItem({
    required this.number,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Color(0xFFfd6f3e),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number.toString(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
