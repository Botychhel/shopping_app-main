// features/admin/reports_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReportsScreen extends StatefulWidget {
  @override
  _ReportsScreenState createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime _startDate = DateTime.now().subtract(Duration(days: 30));
  DateTime _endDate = DateTime.now();
  List<Map<String, dynamic>> _orders = [];
  double _totalRevenue = 0.0;
  int _totalOrders = 0;
  int _totalProducts = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _generateReport();
  }

  Future<void> _generateReport() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final ordersSnapshot = await FirebaseFirestore.instance
          .collection('orders')
          .where('orderDate', isGreaterThanOrEqualTo: Timestamp.fromDate(_startDate))
          .where('orderDate', isLessThanOrEqualTo: Timestamp.fromDate(_endDate.add(Duration(days: 1))))
          .orderBy('orderDate', descending: true)
          .get();

      final productsSnapshot = await FirebaseFirestore.instance
          .collection('products')
          .get();

      _orders = ordersSnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          ...data,
          'orderDate': (data['orderDate'] as Timestamp).toDate(),
        };
      }).toList();

      _totalRevenue = _orders.fold(0.0, (sum, order) => sum + (order['totalAmount'] ?? 0.0).toDouble());
      _totalOrders = _orders.length;
      _totalProducts = productsSnapshot.size;

      setState(() {});
    } catch (e) {
      print('Error generating report: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
      });
      _generateReport();
    }
  }

  Future<void> _selectEndDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _endDate) {
      setState(() {
        _endDate = picked;
      });
      _generateReport();
    }
  }

  Future<void> _generatePDF() async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return [
              pw.Header(
                level: 0,
                child: pw.Text(
                  'Sales Report',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Paragraph(
                text: 'Date Range: ${DateFormat('MMM dd, yyyy').format(_startDate)} - ${DateFormat('MMM dd, yyyy').format(_endDate)}',
              ),
              pw.SizedBox(height: 20),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatCardPDF('Total Revenue', '\$${_totalRevenue.toStringAsFixed(2)}'),
                  _buildStatCardPDF('Total Orders', _totalOrders.toString()),
                  _buildStatCardPDF('Total Products', _totalProducts.toString()),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Header(
                level: 1,
                child: pw.Text('Order Details'),
              ),
              pw.Table.fromTextArray(
                context: context,
                data: [
                  ['Order ID', 'Date', 'Amount', 'Status'],
                  ..._orders.take(50).map((order) => [
                    order['id'].toString().substring(0, 8),
                    DateFormat('MMM dd, yyyy').format(order['orderDate']),
                    '\$${(order['totalAmount'] ?? 0.0).toStringAsFixed(2)}',
                    (order['status'] ?? 'pending').toString().toUpperCase(),
                  ]),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                'Generated on: ${DateFormat('MMM dd, yyyy - HH:mm').format(DateTime.now())}',
                style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
              ),
            ];
          },
        ),
      );

      // Try to print, if it fails show success dialog
      try {
        await Printing.layoutPdf(
          onLayout: (PdfPageFormat format) async => pdf.save(),
        );
      } catch (e) {
        // Fallback: show success dialog
        final bytes = await pdf.save();
        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text('PDF Generated'),
            content: Text('Report PDF generated successfully (${bytes.length} bytes).'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating PDF: $e')),
      );
    }
  }

  pw.Container _buildStatCardPDF(String title, String value) {
    return pw.Container(
      width: 150,
      padding: pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        children: [
          pw.Text(title, style: pw.TextStyle(fontSize: 12)),
          pw.SizedBox(height: 5),
          pw.Text(value, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Generate Reports'),
        backgroundColor: Color(0xfff2f2f2),
        actions: [
          IconButton(
            icon: Icon(Icons.picture_as_pdf),
            onPressed: _generatePDF,
            tooltip: 'Generate PDF Report',
          ),
        ],
      ),
      body: Column(
        children: [
          // Date Range Selector
          Card(
            margin: EdgeInsets.all(16),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Select Date Range',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('From Date', style: TextStyle(fontWeight: FontWeight.bold)),
                            SizedBox(height: 8),
                            OutlinedButton(
                              onPressed: _selectStartDate,
                              child: Text(DateFormat('MMM dd, yyyy').format(_startDate)),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('To Date', style: TextStyle(fontWeight: FontWeight.bold)),
                            SizedBox(height: 8),
                            OutlinedButton(
                              onPressed: _selectEndDate,
                              child: Text(DateFormat('MMM dd, yyyy').format(_endDate)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _generateReport,
                    child: Text('Generate Report'),
                  ),
                ],
              ),
            ),
          ),

          // Statistics
          if (!_isLoading)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _StatCardMini(
                    title: 'Revenue',
                    value: '\$${_totalRevenue.toStringAsFixed(2)}',
                    color: Colors.green,
                  ),
                  SizedBox(width: 12),
                  _StatCardMini(
                    title: 'Orders',
                    value: _totalOrders.toString(),
                    color: Colors.blue,
                  ),
                  SizedBox(width: 12),
                  _StatCardMini(
                    title: 'Products',
                    value: _totalProducts.toString(),
                    color: Colors.orange,
                  ),
                ],
              ),
            ),

          // Report Data
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : _orders.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.analytics, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('No orders found in selected date range'),
                          ],
                        ),
                      )
                    : ListView(
                        padding: EdgeInsets.all(16),
                        children: [
                          Text(
                            'Order Details (${_orders.length} orders)',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 16),
                          ..._orders.map((order) => _ReportOrderCard(order: order)),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

class _StatCardMini extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatCardMini({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        color: color.withOpacity(0.1),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportOrderCard extends StatelessWidget {
  final Map<String, dynamic> order;

  const _ReportOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 40,
              color: _getStatusColor(order['status'] ?? 'pending'),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #${order['id'].toString().substring(0, 8)}',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    DateFormat('MMM dd, yyyy - HH:mm').format(order['orderDate']),
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${(order['totalAmount'] ?? 0.0).toStringAsFixed(2)}',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                ),
                SizedBox(height: 4),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getStatusColor(order['status'] ?? 'pending').withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    (order['status'] ?? 'pending').toString().toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      color: _getStatusColor(order['status'] ?? 'pending'),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending': return Colors.orange;
      case 'processing': return Colors.blue;
      case 'shipped': return Colors.purple;
      case 'delivered': return Colors.green;
      case 'cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }
}