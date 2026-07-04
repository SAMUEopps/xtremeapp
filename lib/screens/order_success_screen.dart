// lib/screens/order_success_screen.dart
import 'package:flutter/material.dart';
import '../models/order.dart';
import 'orders_screen.dart';

class OrderSuccessScreen extends StatelessWidget {
  final Order order;
  
  const OrderSuccessScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              
              // Success Icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 60,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Success Message
              const Text(
                'Order Placed Successfully!',
                style: TextStyle(
                  color: Color(0xFF15120b),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                'Order #${order.orderNumber}',
                style: const TextStyle(
                  color: Color(0xFFfcbd04),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              
              const SizedBox(height: 16),
              
              Text(
                'We\'ve sent a confirmation to ${order.contactInfo.email}',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
              
              const SizedBox(height: 32),
              
              // Order Summary Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFd6d6d6).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _buildInfoRow('Payment Method', order.paymentMethod.toUpperCase()),
                    const Divider(height: 16),
                    _buildInfoRow('Payment Status', order.paymentStatus),
                    const Divider(height: 16),
                    _buildInfoRow('Order Status', order.statusText),
                    const Divider(height: 16),
                    _buildInfoRow('Total Amount', 'KSh ${order.totalAmount.toStringAsFixed(0)}'),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const OrdersScreen()),
                          (route) => false,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFfcbd04),
                        side: const BorderSide(color: Color(0xFFfcbd04)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Track Order'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFfcbd04),
                        foregroundColor: const Color(0xFF15120b),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Continue Shopping'),
                    ),
                  ),
                ],
              ),
              
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF15120b),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}