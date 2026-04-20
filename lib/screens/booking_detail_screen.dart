import 'package:flutter/material.dart';
import '../models/store_model.dart';
import 'payment_screen.dart';

class BookingDetailScreen extends StatefulWidget {
  final Store product;

  const BookingDetailScreen({super.key, required this.product});

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  DateTime? _startDate;
  DateTime? _returnDate;
  String _pickupOption = 'Shop'; // Default option

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: const Color(0xFFD291BC),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _returnDate = picked;
        }
      });
    }
  }

  int get _rentalDays {
    if (_startDate != null && _returnDate != null) {
      final difference = _returnDate!.difference(_startDate!).inDays;
      return difference > 0 ? difference : 1;
    }
    return 0;
  }

  double get _totalPrice => _rentalDays * widget.product.price;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFFD291BC),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Summary
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(
                    widget.product.imageUrl,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Container(width: 100, height: 100, color: Colors.grey[200], child: const Icon(Icons.image)),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.product.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 5),
                      Text('${widget.product.price}K / Day', style: const TextStyle(color: const Color(0xFFD291BC), fontSize: 16)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            // Date Selection
            const Text('Rental Period', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: _buildDateTile('Start Date', _startDate, () => _selectDate(context, true)),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildDateTile('Return Date', _returnDate, () => _selectDate(context, false)),
                ),
              ],
            ),
            const SizedBox(height: 30),
            // Pickup Option
            const Text('Pickup Option', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: _buildOptionTile(Icons.store, 'Shop', _pickupOption == 'Shop', () {
                    setState(() => _pickupOption = 'Shop');
                  }),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildOptionTile(Icons.delivery_dining, 'Delivery', _pickupOption == 'Delivery', () {
                    setState(() => _pickupOption = 'Delivery');
                  }),
                ),
              ],
            ),
            const SizedBox(height: 40),
            // Price Calculation
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  _buildPriceRow('Rental Days', '$_rentalDays Days'),
                  const Divider(height: 30),
                  _buildPriceRow('Total Price', '${_totalPrice}K', isTotal: true),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          onPressed: _startDate != null && _returnDate != null
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PaymentScreen(
                        totalAmount: _totalPrice,
                        product: widget.product,
                        startDate: _startDate!,
                        endDate: _returnDate!,
                      ),
                    ),
                  );
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD291BC),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: const Text('Rent', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildDateTile(String label, DateTime? date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            const SizedBox(height: 5),
            Text(
              date != null ? date.toString().split(' ')[0] : 'Select Date',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile(IconData icon, String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFD291BC).withOpacity(0.1) : Colors.white,
          border: Border.all(color: isSelected ? const Color(0xFFD291BC) : Colors.grey[300]!),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? const Color(0xFFD291BC) : Colors.grey[600]),
            const SizedBox(height: 5),
            Text(label, style: TextStyle(color: isSelected ? const Color(0xFFD291BC) : Colors.grey[600], fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: isTotal ? 18 : 16, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
        Text(value, style: TextStyle(fontSize: isTotal ? 22 : 16, fontWeight: FontWeight.bold, color: isTotal ? const Color(0xFFD291BC) : Colors.black)),
      ],
    );
  }
}
