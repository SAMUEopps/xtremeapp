// // lib/screens/checkout_screen.dart
// import 'package:flutter/material.dart';
// import '../models/cart.dart';
// import '../services/order_service.dart';
// import '../services/auth_service.dart';
// import '../models/order.dart';
// import 'order_success_screen.dart';
// import 'login_screen.dart';

// class CheckoutScreen extends StatefulWidget {
//   final Cart cart;
  
//   const CheckoutScreen({super.key, required this.cart});

//   @override
//   State<CheckoutScreen> createState() => _CheckoutScreenState();
// }

// class _CheckoutScreenState extends State<CheckoutScreen> {
//   final _formKey = GlobalKey<FormState>();
  
//   // Shipping Address Controllers
//   final _streetController = TextEditingController();
//   final _cityController = TextEditingController();
//   final _stateController = TextEditingController();
//   final _zipCodeController = TextEditingController();
//   final _countryController = TextEditingController(text: 'Kenya');
  
//   // Contact Info Controllers
//   final _emailController = TextEditingController();
//   final _phoneController = TextEditingController();
  
//   String _paymentMethod = 'mpesa';
//   String? _mpesaTransactionCode;
//   String? _notes;
  
//   bool _isLoading = false;
//   bool _isLoggedIn = false;

//   @override
//   void initState() {
//     super.initState();
//     _checkLoginStatus();
//   }

//   void _checkLoginStatus() {
//     setState(() {
//       _isLoggedIn = authService.isLoggedIn;
//     });
    
//     if (authService.currentUser != null) {
//       _emailController.text = authService.currentUser!.email;
//     }
//   }

//   double get _subtotal => widget.cart.totalAmount;
//   double get _shipping => _subtotal > 5000 ? 0 : 500;
//   double get _tax => _subtotal * 0.1;
//   double get _total => _subtotal + _shipping + _tax;

//   Future<void> _placeOrder() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       // Prepare order items
//       final orderItems = widget.cart.items.map((item) {
//         return {
//           'product': item.product.id,
//           'name': item.product.name,
//           'quantity': item.quantity,
//           'size': item.size,
//           'color': item.color,
//           'price': item.price,
//         };
//       }).toList();

//       // Prepare shipping address
//       final shippingAddress = {
//         'street': _streetController.text.trim(),
//         'city': _cityController.text.trim(),
//         'state': _stateController.text.trim(),
//         'zipCode': _zipCodeController.text.trim(),
//         'country': _countryController.text.trim(),
//       };

//       // Create order
//       final order = await OrderService.createOrder(
//         items: orderItems,
//         totalAmount: _total,
//         shippingAddress: shippingAddress,
//         email: _emailController.text.trim(),
//         phone: _phoneController.text.trim(),
//         paymentMethod: _paymentMethod,
//         mpesaTransactionCode: _mpesaTransactionCode,
//         notes: _notes,
//       );

//       if (order != null && mounted) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (context) => OrderSuccessScreen(order: order),
//           ),
//         );
//       } else {
//         throw Exception('Failed to create order');
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: const Text('Checkout', style: TextStyle(color: Color(0xFF15120b))),
//         backgroundColor: Colors.white,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Color(0xFF15120b)),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: Stack(
//         children: [
//           SingleChildScrollView(
//             padding: const EdgeInsets.all(24),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Login/Register Prompt
//                   if (!_isLoggedIn) _buildLoginPrompt(),
                  
//                   // Contact Information
//                   _buildSectionTitle('Contact Information'),
//                   const SizedBox(height: 16),
//                   _buildTextField(_emailController, 'Email', Icons.email_outlined,
//                       validator: (value) {
//                         if (value == null || value.isEmpty) return 'Email required';
//                         if (!value.contains('@')) return 'Invalid email';
//                         return null;
//                       }),
//                   const SizedBox(height: 12),
//                   _buildTextField(_phoneController, 'Phone Number', Icons.phone_outlined,
//                       keyboardType: TextInputType.phone,
//                       validator: (value) {
//                         if (value == null || value.isEmpty) return 'Phone number required';
//                         return null;
//                       }),
                  
//                   const SizedBox(height: 24),
                  
//                   // Shipping Address
//                   _buildSectionTitle('Shipping Address'),
//                   const SizedBox(height: 16),
//                   _buildTextField(_streetController, 'Street Address', Icons.home_outlined,
//                       validator: (value) => value?.isEmpty == true ? 'Street required' : null),
//                   const SizedBox(height: 12),
//                   _buildTextField(_cityController, 'City', Icons.location_city_outlined,
//                       validator: (value) => value?.isEmpty == true ? 'City required' : null),
//                   const SizedBox(height: 12),
//                   _buildTextField(_stateController, 'State/County', Icons.map_outlined,
//                       validator: (value) => value?.isEmpty == true ? 'State required' : null),
//                   const SizedBox(height: 12),
//                   _buildTextField(_zipCodeController, 'Zip Code', Icons.pin_drop_outlined,
//                       validator: (value) => value?.isEmpty == true ? 'Zip code required' : null),
//                   const SizedBox(height: 12),
//                   _buildTextField(_countryController, 'Country', Icons.public_outlined,
//                       validator: (value) => value?.isEmpty == true ? 'Country required' : null),
                  
//                   const SizedBox(height: 24),
                  
//                   // Payment Method
//                   _buildSectionTitle('Payment Method'),
//                   const SizedBox(height: 8),
//                   _buildPaymentMethodTile(
//                     value: 'mpesa',
//                     title: 'M-Pesa',
//                     icon: Icons.phone_android,
//                     subtitle: 'Pay with M-Pesa',
//                   ),
//                   _buildPaymentMethodTile(
//                     value: 'cash',
//                     title: 'Cash on Delivery',
//                     icon: Icons.money,
//                     subtitle: 'Pay when you receive',
//                   ),
                  
//                   // M-Pesa Transaction Code (only if M-Pesa selected)
//                   if (_paymentMethod == 'mpesa') ...[
//                     const SizedBox(height: 16),
//                     _buildTextField(
//                       _mpesaTransactionCode != null 
//                           ? TextEditingController(text: _mpesaTransactionCode)
//                           : TextEditingController(),
//                       'M-Pesa Transaction Code (optional)', 
//                       Icons.receipt_outlined,
//                       onChanged: (val) => _mpesaTransactionCode = val,
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'Enter transaction code after completing M-Pesa payment',
//                       style: TextStyle(color: Colors.grey[500], fontSize: 12),
//                     ),
//                   ],
                  
//                   const SizedBox(height: 24),
                  
//                   // Order Notes
//                   _buildSectionTitle('Order Notes (Optional)'),
//                   const SizedBox(height: 8),
//                   TextFormField(
//                     maxLines: 3,
//                     decoration: InputDecoration(
//                       hintText: 'Special instructions, delivery notes, etc.',
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(color: Colors.grey[300]!),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(color: Colors.grey[300]!),
//                       ),
//                       contentPadding: const EdgeInsets.all(16),
//                     ),
//                     onChanged: (val) => _notes = val,
//                   ),
                  
//                   const SizedBox(height: 32),
                  
//                   // Order Summary
//                   _buildSectionTitle('Order Summary'),
//                   const SizedBox(height: 16),
//                   Container(
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFd6d6d6).withOpacity(0.15),
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     child: Column(
//                       children: [
//                         _buildOrderSummaryRow('Subtotal', 'KSh ${_subtotal.toStringAsFixed(0)}'),
//                         const SizedBox(height: 8),
//                         _buildOrderSummaryRow('Shipping', _shipping == 0 ? 'Free' : 'KSh ${_shipping.toStringAsFixed(0)}'),
//                         const SizedBox(height: 8),
//                         _buildOrderSummaryRow('Tax', 'KSh ${_tax.toStringAsFixed(0)}'),
//                         const Divider(height: 16),
//                         _buildOrderSummaryRow('Total', 'KSh ${_total.toStringAsFixed(0)}', isTotal: true),
//                       ],
//                     ),
//                   ),
                  
//                   const SizedBox(height: 32),
//                 ],
//               ),
//             ),
//           ),
          
//           // Place Order Button
//           Positioned(
//             bottom: 0,
//             left: 0,
//             right: 0,
//             child: Container(
//               padding: const EdgeInsets.all(24),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.1),
//                     blurRadius: 10,
//                     offset: const Offset(0, -5),
//                   ),
//                 ],
//               ),
//               child: SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _isLoading ? null : _placeOrder,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFFfcbd04),
//                     foregroundColor: const Color(0xFF15120b),
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//                   ),
//                   child: _isLoading
//                       ? const SizedBox(
//                           height: 20,
//                           width: 20,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF15120b)),
//                           ),
//                         )
//                       : const Text('Place Order', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildLoginPrompt() {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 24),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: const Color(0xFFfcbd04).withOpacity(0.1),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: const Color(0xFFfcbd04).withOpacity(0.3)),
//       ),
//       child: Row(
//         children: [
//           const Icon(Icons.person_outline, color: Color(0xFFfcbd04)),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'Sign in for faster checkout',
//                   style: TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 Text(
//                   'Save your address and track orders',
//                   style: TextStyle(color: Colors.grey[600], fontSize: 12),
//                 ),
//               ],
//             ),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (context) => const LoginScreen()),
//               ).then((_) {
//                 _checkLoginStatus();
//                 setState(() {});
//               });
//             },
//             child: const Text('Sign In', style: TextStyle(color: Color(0xFFfcbd04))),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSectionTitle(String title) {
//     return Text(
//       title,
//       style: const TextStyle(
//         color: Color(0xFF15120b),
//         fontSize: 18,
//         fontWeight: FontWeight.bold,
//       ),
//     );
//   }

//   Widget _buildTextField(
//     TextEditingController controller,
//     String label,
//     IconData icon, {
//     TextInputType keyboardType = TextInputType.text,
//     String? Function(String?)? validator,
//     Function(String)? onChanged,
//   }) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: keyboardType,
//       decoration: InputDecoration(
//         labelText: label,
//         prefixIcon: Icon(icon, color: const Color(0xFFfcbd04)),
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: Colors.grey[300]!),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: Color(0xFFfcbd04)),
//         ),
//       ),
//       validator: validator,
//       onChanged: onChanged,
//     );
//   }

//   Widget _buildPaymentMethodTile({
//     required String value,
//     required String title,
//     required IconData icon,
//     required String subtitle,
//   }) {
//     return RadioListTile<String>(
//       value: value,
//       groupValue: _paymentMethod,
//       onChanged: (val) {
//         setState(() {
//           _paymentMethod = val!;
//         });
//       },
//       title: Text(title),
//       subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
//       secondary: Icon(icon, color: const Color(0xFFfcbd04)),
//       activeColor: const Color(0xFFfcbd04),
//       contentPadding: EdgeInsets.zero,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//     );
//   }

//   Widget _buildOrderSummaryRow(String label, String value, {bool isTotal = false}) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             color: isTotal ? const Color(0xFF15120b) : Colors.grey[600],
//             fontSize: isTotal ? 16 : 14,
//             fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
//           ),
//         ),
//         Text(
//           value,
//           style: TextStyle(
//             color: isTotal ? const Color(0xFFfcbd04) : const Color(0xFF15120b),
//             fontSize: isTotal ? 18 : 14,
//             fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
//           ),
//         ),
//       ],
//     );
//   }
// }

// lib/screens/checkout_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../services/order_service.dart';
import '../services/auth_service.dart';
import '../models/order.dart';
import 'order_success_screen.dart';
import 'login_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final Cart cart;
  
  const CheckoutScreen({super.key, required this.cart});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Shipping Address Controllers
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipCodeController = TextEditingController();
  final _countryController = TextEditingController(text: 'Kenya');
  
  // Contact Info Controllers
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _fullNameController = TextEditingController();
  
  String _paymentMethod = 'mpesa';
  String? _notes;
  
  bool _isLoading = false;
  bool _isLoggedIn = false;
  bool _isProcessingPayment = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  void _checkLoginStatus() {
    setState(() {
      _isLoggedIn = authService.isLoggedIn;
    });
    
    if (authService.currentUser != null) {
      _emailController.text = authService.currentUser!.email;
      _fullNameController.text = authService.currentUser!.name;
    }
  }

  double get _subtotal => widget.cart.totalAmount;
  double get _shipping => _subtotal > 5000 ? 0 : 500;
  double get _tax => _subtotal * 0.1;
  double get _total => _subtotal + _shipping + _tax;

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Prepare order items
      final orderItems = widget.cart.items.map((item) {
        return {
          'product': item.product.id,
          'name': item.product.name,
          'quantity': item.quantity,
          'size': item.size,
          'color': item.color,
          'price': item.price,
        };
      }).toList();

      // Prepare shipping address
      final shippingAddress = {
        'street': _streetController.text.trim(),
        'city': _cityController.text.trim(),
        'state': _stateController.text.trim(),
        'zipCode': _zipCodeController.text.trim(),
        'country': _countryController.text.trim(),
        'fullName': _fullNameController.text.trim(),
      };

      // Create order
      final result = await OrderService.createOrder(
        items: orderItems,
        totalAmount: _total,
        shippingAddress: shippingAddress,
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        paymentMethod: _paymentMethod,
        notes: _notes,
        isGuest: !_isLoggedIn,
      );

      if (result['success'] && mounted) {
        final orderJson = result['order'];
        final order = Order.fromJson(orderJson);
        
        // Check if M-Pesa payment is required
        if (result['requiresPayment'] == true && _paymentMethod == 'mpesa') {
          // Initiate STK push
          await _initiateMpesaPayment(order.id);
        } else {
          // Navigate to success screen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => OrderSuccessScreen(order: order),
            ),
          );
        }
      } else {
        throw Exception(result['error'] ?? 'Failed to create order');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _initiateMpesaPayment(String orderId) async {
    setState(() {
      _isProcessingPayment = true;
    });

    try {
      // Show dialog while processing
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Processing Payment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFfcbd04)),
              ),
              const SizedBox(height: 16),
              Text(
                'Please check your phone for the M-Pesa prompt',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );

      // Initiate STK push
      final result = await OrderService.initiateMpesaPayment(
        orderId: orderId,
        phoneNumber: _phoneController.text.trim(),
      );

      // Close loading dialog
      Navigator.pop(context);

      if (result['success']) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('STK push sent! Please check your phone.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );

        // Poll for order status update
        await _pollOrderStatus(orderId);
      } else {
        throw Exception(result['error'] ?? 'Failed to initiate payment');
      }
    } catch (e) {
      // Close loading dialog if open
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingPayment = false;
        });
      }
    }
  }

  Future<void> _pollOrderStatus(String orderId) async {
    // Poll for status update
    int attempts = 0;
    const maxAttempts = 30; // 30 seconds

    while (attempts < maxAttempts) {
      await Future.delayed(const Duration(seconds: 1));
      attempts++;

      try {
        final order = await OrderService.getOrderStatus(orderId);
        if (order != null && mounted) {
          if (order.paymentStatus == 'paid') {
            // Payment successful
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => OrderSuccessScreen(order: order),
              ),
            );
            return;
          } else if (order.paymentStatus == 'failed') {
            // Payment failed
            throw Exception('Payment failed. Please try again.');
          }
        }
      } catch (e) {
        print('Error polling order status: $e');
      }
    }

    // Timeout - redirect to order detail
    if (mounted) {
      final order = await OrderService.getOrderStatus(orderId);
      if (order != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => OrderSuccessScreen(order: order),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Checkout', style: TextStyle(color: Color(0xFF15120b))),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF15120b)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Login/Register Prompt
                  if (!_isLoggedIn) _buildLoginPrompt(),
                  
                  // Contact Information
                  _buildSectionTitle('Contact Information'),
                  const SizedBox(height: 16),
                  _buildTextField(
                    _fullNameController, 
                    'Full Name', 
                    Icons.person_outline,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Full name required';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    _emailController, 
                    'Email', 
                    Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Email required';
                      if (!value.contains('@')) return 'Invalid email';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    _phoneController, 
                    'Phone Number', 
                    Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Phone number required';
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Shipping Address
                  _buildSectionTitle('Shipping Address'),
                  const SizedBox(height: 16),
                  _buildTextField(
                    _streetController, 
                    'Street Address', 
                    Icons.home_outlined,
                    validator: (value) => value?.isEmpty == true ? 'Street required' : null,
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    _cityController, 
                    'City', 
                    Icons.location_city_outlined,
                    validator: (value) => value?.isEmpty == true ? 'City required' : null,
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    _stateController, 
                    'State/County', 
                    Icons.map_outlined,
                    validator: (value) => value?.isEmpty == true ? 'State required' : null,
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    _zipCodeController, 
                    'Zip Code', 
                    Icons.pin_drop_outlined,
                    validator: (value) => value?.isEmpty == true ? 'Zip code required' : null,
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    _countryController, 
                    'Country', 
                    Icons.public_outlined,
                    validator: (value) => value?.isEmpty == true ? 'Country required' : null,
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Payment Method
                  _buildSectionTitle('Payment Method'),
                  const SizedBox(height: 8),
                  _buildPaymentMethodTile(
                    value: 'mpesa',
                    title: 'M-Pesa',
                    icon: Icons.phone_android,
                    subtitle: 'Pay with M-Pesa',
                  ),
                  _buildPaymentMethodTile(
                    value: 'cash',
                    title: 'Cash on Delivery',
                    icon: Icons.money,
                    subtitle: 'Pay when you receive',
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Order Notes
                  _buildSectionTitle('Order Notes (Optional)'),
                  const SizedBox(height: 8),
                  TextFormField(
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Special instructions, delivery notes, etc.',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                    onChanged: (val) => _notes = val,
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Order Summary
                  _buildSectionTitle('Order Summary'),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFd6d6d6).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        _buildOrderSummaryRow('Subtotal', 'KSh ${_subtotal.toStringAsFixed(0)}'),
                        const SizedBox(height: 8),
                        _buildOrderSummaryRow('Shipping', _shipping == 0 ? 'Free' : 'KSh ${_shipping.toStringAsFixed(0)}'),
                        const SizedBox(height: 8),
                        _buildOrderSummaryRow('Tax', 'KSh ${_tax.toStringAsFixed(0)}'),
                        const Divider(height: 16),
                        _buildOrderSummaryRow('Total', 'KSh ${_total.toStringAsFixed(0)}', isTotal: true),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 100), // Space for bottom button
                ],
              ),
            ),
          ),
          
          // Place Order Button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (_isLoading || _isProcessingPayment) ? null : _placeOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFfcbd04),
                    foregroundColor: const Color(0xFF15120b),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isLoading || _isProcessingPayment
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF15120b)),
                          ),
                        )
                      : const Text('Place Order', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginPrompt() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFfcbd04).withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFfcbd04).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.person_outline, color: Color(0xFFfcbd04)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sign in for faster checkout',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Save your address and track orders',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              ).then((_) {
                _checkLoginStatus();
                setState(() {});
              });
            },
            child: const Text('Sign In', style: TextStyle(color: Color(0xFFfcbd04))),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF15120b),
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFFfcbd04)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFfcbd04)),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildPaymentMethodTile({
    required String value,
    required String title,
    required IconData icon,
    required String subtitle,
  }) {
    return RadioListTile<String>(
      value: value,
      groupValue: _paymentMethod,
      onChanged: (val) {
        setState(() {
          _paymentMethod = val!;
        });
      },
      title: Text(title),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      secondary: Icon(icon, color: const Color(0xFFfcbd04)),
      activeColor: const Color(0xFFfcbd04),
      contentPadding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _buildOrderSummaryRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? const Color(0xFF15120b) : Colors.grey[600],
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isTotal ? const Color(0xFFfcbd04) : const Color(0xFF15120b),
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipCodeController.dispose();
    _countryController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _fullNameController.dispose();
    super.dispose();
  }
}