// lib/screens/admin/admin_order_detail_screen.dart
import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../services/auth_service.dart';
import '../../models/order.dart';

class AdminOrderDetailScreen extends StatefulWidget {
  final Order order;
  
  const AdminOrderDetailScreen({super.key, required this.order});

  @override
  State<AdminOrderDetailScreen> createState() => _AdminOrderDetailScreenState();
}

class _AdminOrderDetailScreenState extends State<AdminOrderDetailScreen> {
  late Order _order;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
  }

  Future<void> _updateOrderStatus(String newStatus) async {
    setState(() {
      _isUpdating = true;
    });

    try {
      final updatedOrder = await AdminService.updateOrderStatus(
        _order.id,
        orderStatus: newStatus,
        cookieHeader: authService.cookieHeader,
      );

      if (updatedOrder != null && mounted) {
        setState(() {
          _order = updatedOrder;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order status updated to ${newStatus.toUpperCase()}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  Future<void> _updatePaymentStatus(String newStatus) async {
    setState(() {
      _isUpdating = true;
    });

    try {
      final updatedOrder = await AdminService.updateOrderStatus(
        _order.id,
        orderStatus: _order.orderStatus,
        paymentStatus: newStatus,
        cookieHeader: authService.cookieHeader,
      );

      if (updatedOrder != null && mounted) {
        setState(() {
          _order = updatedOrder;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment status updated to $newStatus'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Order #${_order.orderNumber}'),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF15120b)),
          onPressed: () => Navigator.pop(context, true),
        ),
      ),
      body: _isUpdating
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFfcbd04)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order Status Section
                  _buildStatusSection(),
                  const SizedBox(height: 24),
                  
                  // Customer Info
                  _buildCustomerInfo(),
                  const SizedBox(height: 24),
                  
                  // Order Items
                  const Text(
                    'Order Items',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF15120b)),
                  ),
                  const SizedBox(height: 12),
                  ..._order.items.map((item) => _buildOrderItem(item)),
                  const SizedBox(height: 24),
                  
                  // Shipping Info
                  _buildShippingInfo(),
                  const SizedBox(height: 24),
                  
                  // Payment Info
                  _buildPaymentInfo(),
                  const SizedBox(height: 24),
                  
                  // Order Summary
                  _buildOrderSummary(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildStatusSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFfcbd04).withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Update Order Status',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF15120b)),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['pending', 'processing', 'shipped', 'delivered', 'cancelled'].map((status) {
              final isSelected = _order.orderStatus == status;
              return ElevatedButton(
                onPressed: () => _updateOrderStatus(status),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isSelected ? const Color(0xFFfcbd04) : Colors.grey[200],
                  foregroundColor: isSelected ? const Color(0xFF15120b) : const Color(0xFF15120b),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: Text(status.toUpperCase()),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFd6d6d6).withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Customer Information',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF15120b)),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 20, color: Color(0xFFfcbd04)),
              const SizedBox(width: 12),
              Text(
                _order.userId ?? 'Guest User',
                style: const TextStyle(color: Color(0xFF15120b)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.email_outlined, size: 20, color: Color(0xFFfcbd04)),
              const SizedBox(width: 12),
              Text(_order.contactInfo.email),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.phone_outlined, size: 20, color: Color(0xFFfcbd04)),
              const SizedBox(width: 12),
              Text(_order.contactInfo.phone),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(OrderItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFfcbd04).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text('${item.quantity}x', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFfcbd04))),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                if (item.size != null) Text('Size: ${item.size}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                if (item.color != null) Text('Color: ${item.color}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              ],
            ),
          ),
          Text('KSh ${item.totalPrice.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFfcbd04))),
        ],
      ),
    );
  }

  Widget _buildShippingInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFd6d6d6).withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Shipping Address',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF15120b)),
          ),
          const SizedBox(height: 12),
          Text(_order.shippingAddress.formattedAddress),
          if (_order.trackingNumber != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.local_shipping, size: 20, color: Color(0xFFfcbd04)),
                const SizedBox(width: 12),
                Text('Tracking: ${_order.trackingNumber}'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFd6d6d6).withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Payment Information',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF15120b)),
              ),
              DropdownButton<String>(
                value: _order.paymentStatus,
                items: ['pending', 'paid', 'failed', 'awaiting_confirmation'].map((status) {
                  return DropdownMenuItem(value: status, child: Text(status.toUpperCase()));
                }).toList(),
                onChanged: (newStatus) {
                  if (newStatus != null && newStatus != _order.paymentStatus) {
                    _updatePaymentStatus(newStatus);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.payment, size: 20, color: Color(0xFFfcbd04)),
              const SizedBox(width: 12),
              Text('Method: ${_order.paymentMethod.toUpperCase()}'),
            ],
          ),
          if (_order.mpesaDetails != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.phone_android, size: 20, color: Color(0xFFfcbd04)),
                const SizedBox(width: 12),
                Text('M-Pesa: ${_order.mpesaDetails!.phoneNumber}'),
              ],
            ),
            if (_order.mpesaDetails!.transactionCode != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.receipt, size: 20, color: Color(0xFFfcbd04)),
                  const SizedBox(width: 12),
                  Text('Code: ${_order.mpesaDetails!.transactionCode}'),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFd6d6d6).withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Summary',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF15120b)),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal'),
              Text('KSh ${_order.totalAmount.toStringAsFixed(0)}'),
            ],
          ),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('KSh ${_order.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFfcbd04))),
            ],
          ),
        ],
      ),
    );
  }
}