import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpSupportScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Help & Support'),
        backgroundColor: Color(0xfff2f2f2),
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          // Contact Methods
          _ContactCard(
            icon: Icons.email,
            title: 'Email Support',
            subtitle: 'Get help via email',
            contactInfo: 'support@shoppingapp.com',
            onTap: () => _launchEmail('support@shoppingapp.com'),
          ),
          _ContactCard(
            icon: Icons.phone,
            title: 'Phone Support',
            subtitle: 'Call us directly',
            contactInfo: '+1 (555) 123-4567',
            onTap: () => _launchPhone('+15551234567'),
          ),
          _ContactCard(
            icon: Icons.chat,
            title: 'Live Chat',
            subtitle: '24/7 live chat support',
            contactInfo: 'Available Now',
            onTap: () => _startLiveChat(context),
          ),

          SizedBox(height: 24),

          // FAQ Section
          Text(
            'Frequently Asked Questions',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          _FAQItem(
            question: 'How do I track my order?',
            answer: 'You can track your order from the "My Orders" section in your profile. We\'ll provide real-time updates on your order status.',
          ),
          _FAQItem(
            question: 'What is your return policy?',
            answer: 'We offer a 30-day return policy for most items. Products must be in original condition with tags attached.',
          ),
          _FAQItem(
            question: 'How long does shipping take?',
            answer: 'Standard shipping takes 3-5 business days. Express shipping is available for 1-2 business days.',
          ),
          _FAQItem(
            question: 'Do you ship internationally?',
            answer: 'Yes, we ship to over 50 countries worldwide. International shipping times vary by location.',
          ),

          SizedBox(height: 24),

          // Support Form
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Send us a Message',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Can\'t find what you\'re looking for? Send us a message and we\'ll get back to you within 24 hours.',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _openSupportForm(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFfd6f3e),
                    ),
                    child: Text('Contact Support Form', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchEmail(String email) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {'subject': 'Shopping App Support'},
    );

    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      // _showError(context, 'Could not launch email app');
    }
  }

  Future<void> _launchPhone(String phone) async {
    final Uri phoneLaunchUri = Uri(scheme: 'tel', path: phone);

    if (await canLaunchUrl(phoneLaunchUri)) {
      await launchUrl(phoneLaunchUri);
    } else {
      // _showError(context, 'Could not launch phone app');
    }
  }

  void _startLiveChat(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Live Chat'),
        content: Text('Our live chat feature will be available soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _openSupportForm(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => SupportFormDialog(),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String contactInfo;
  final VoidCallback onTap;

  const _ContactCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.contactInfo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Color(0xFFfd6f3e), size: 30),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle),
            SizedBox(height: 4),
            Text(
              contactInfo,
              style: TextStyle(
                color: Color(0xFFfd6f3e),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

class _FAQItem extends StatelessWidget {
  final String question;
  final String answer;

  const _FAQItem({
    required this.question,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(
          question,
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(answer),
          ),
        ],
      ),
    );
  }
}

class SupportFormDialog extends StatefulWidget {
  @override
  _SupportFormDialogState createState() => _SupportFormDialogState();
}

class _SupportFormDialogState extends State<SupportFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedCategory = 'General';
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Contact Support'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'Your Name'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your name';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(labelText: 'Email'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your email';
                }
                if (!value.contains('@')) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              items: [
                'General',
                'Order Issue',
                'Return/Refund',
                'Technical Issue',
                'Payment Issue',
                'Other'
              ].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value!;
                });
              },
              decoration: InputDecoration(labelText: 'Category'),
            ),
            TextFormField(
              controller: _messageController,
              decoration: InputDecoration(labelText: 'Message'),
              maxLines: 4,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your message';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submitForm,
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFFfd6f3e),
          ),
          child: _isSubmitting 
              ? SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Text('Send Message'),
        ),
      ],
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
      });

      try {
        final user = FirebaseAuth.instance.currentUser;
        await FirebaseFirestore.instance.collection('support_messages').add({
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'category': _selectedCategory,
          'message': _messageController.text.trim(),
          'userId': user?.uid,
          'status': 'new', // new, in_progress, resolved
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Message sent successfully! We will get back to you soon.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending message: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }
}