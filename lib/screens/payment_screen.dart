import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/store_model.dart';
import '../providers/rental_provider.dart';
import '../providers/auth_provider.dart';
import 'payment_success_screen.dart';

class PaymentScreen extends StatefulWidget {
  final double totalAmount;
  final Store product;
  final DateTime startDate;
  final DateTime endDate;

  const PaymentScreen({
    super.key,
    required this.totalAmount,
    required this.product,
    required this.startDate,
    required this.endDate,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedMethod = 'BCEL One';
  bool _isProcessing = false;
  static const Color dustyPink = Color(0xFFD291BC);

  final List<Map<String, dynamic>> _paymentMethods = [
    {'name': 'BCEL One', 'icon': Icons.account_balance_wallet},
    {'name': 'Visa / Mastercard', 'icon': Icons.credit_card},
    {'name': 'Union Pay', 'icon': Icons.payment},
    {'name': 'Cash on Delivery', 'icon': Icons.money},
  ];

  void _processPayment() async {
    setState(() => _isProcessing = true);
    
    final rentalProvider = context.read<RentalProvider>();
    final authProvider = context.read<AuthProvider>();
    
    if (authProvider.user == null) {
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please login to continue')));
      return;
    }

    try {
      final bookingData = {
        'userId': authProvider.user!.uid,
        'productId': widget.product.id,
        'productName': widget.product.name,
        'productPrice': widget.totalAmount,
        'productImage': widget.product.imageUrl,
        'startDate': widget.startDate,
        'endDate': widget.endDate,
        'paymentMethod': _selectedMethod,
      };

      await rentalProvider.addBooking(bookingData);
      
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentSuccessScreen(
              productName: widget.product.name,
              totalAmount: widget.totalAmount,
              date: widget.startDate,
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Payment failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Selection', style: TextStyle(color: Colors.white)),
        backgroundColor: dustyPink,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isProcessing
          ? const Center(child: CircularProgressIndicator(color: dustyPink))
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Payment Method', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _paymentMethods.length,
                      itemBuilder: (context, index) {
                        final method = _paymentMethods[index];
                        final isSelected = _selectedMethod == method['name'];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          decoration: BoxDecoration(
                            border: Border.all(color: isSelected ? dustyPink : Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(15),
                            color: isSelected ? dustyPink.withOpacity(0.05) : Colors.white,
                          ),
                          child: ListTile(
                            leading: Icon(method['icon'], color: isSelected ? dustyPink : Colors.grey[600]),
                            title: Text(method['name'], style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                            trailing: isSelected ? const Icon(Icons.check_circle, color: dustyPink) : null,
                            onTap: () => setState(() => _selectedMethod = method['name']),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total to Pay', style: TextStyle(fontSize: 16)),
                        Text('${widget.totalAmount}K', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: dustyPink)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _processPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: dustyPink,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: const Text('Pay Now', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
