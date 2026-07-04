// // lib/services/order_service.dart
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import '../models/order.dart';

// class OrderService {
//   static const String baseUrl = 'https://www.xtremeluxurycollection.co.ke/api';
  
//   static Map<String, String> _getHeaders() {
//     return {
//       'Content-Type': 'application/json',
//     };
//   }

//   // Get user's orders
//   static Future<List<Order>> getMyOrders() async {
//     try {
//       final response = await http.get(
//         Uri.parse('$baseUrl/orders'),
//         headers: _getHeaders(),
//       );

//       if (response.statusCode == 200) {
//         final Map<String, dynamic> data = json.decode(response.body);
//         if (data['success'] == true) {
//           final List<dynamic> orders = data['orders'] ?? [];
//           return orders.map((o) => Order.fromJson(o)).toList();
//         }
//       }
//       return [];
//     } catch (e) {
//       print('Error fetching orders: $e');
//       return [];
//     }
//   }

//   // Get single order by ID
//   static Future<Order?> getOrderById(String orderId) async {
//     try {
//       final response = await http.get(
//         Uri.parse('$baseUrl/orders/$orderId'),
//         headers: _getHeaders(),
//       );

//       if (response.statusCode == 200) {
//         final Map<String, dynamic> data = json.decode(response.body);
//         if (data['success'] == true && data['order'] != null) {
//           return Order.fromJson(data['order']);
//         }
//       }
//       return null;
//     } catch (e) {
//       print('Error fetching order: $e');
//       return null;
//     }
//   }

//   // Create new order
//   static Future<Order?> createOrder({
//     required List<Map<String, dynamic>> items,
//     required double totalAmount,
//     required Map<String, String> shippingAddress,
//     required String email,
//     required String phone,
//     required String paymentMethod,
//     String? mpesaTransactionCode,
//     String? notes,
//   }) async {
//     try {
//       final response = await http.post(
//         Uri.parse('$baseUrl/orders'),
//         headers: _getHeaders(),
//         body: json.encode({
//           'items': items,
//           'totalAmount': totalAmount,
//           'shippingAddress': shippingAddress,
//           'email': email,
//           'phone': phone,
//           'paymentMethod': paymentMethod,
//           'mpesaTransactionCode': mpesaTransactionCode,
//           'notes': notes,
//         }),
//       );

//       final Map<String, dynamic> data = json.decode(response.body);
//       if (response.statusCode == 201 && data['success'] == true) {
//         return Order.fromJson(data['order']);
//       } else {
//         throw Exception(data['error'] ?? 'Failed to create order');
//       }
//     } catch (e) {
//       throw Exception('Error creating order: $e');
//     }
//   }

//   // Cancel order
//   static Future<bool> cancelOrder(String orderId) async {
//     try {
//       final response = await http.delete(
//         Uri.parse('$baseUrl/orders?id=$orderId'),
//         headers: _getHeaders(),
//       );

//       final Map<String, dynamic> data = json.decode(response.body);
//       return response.statusCode == 200 && data['success'] == true;
//     } catch (e) {
//       print('Error cancelling order: $e');
//       return false;
//     }
//   }
// }

// lib/services/order_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/order.dart';
import 'auth_service.dart';

class OrderService {
  static const String baseUrl = 'https://www.xtremeluxurycollection.co.ke/api';
  
  static Map<String, String> _getHeaders() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    // Add auth cookie if available
    final cookieHeader = authService.cookieHeader;
    if (cookieHeader != null) {
      headers['Cookie'] = cookieHeader;
    }
    
    return headers;
  }

  // Get user's orders
  static Future<List<Order>> getMyOrders() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/orders'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['success'] == true) {
          final List<dynamic> orders = data['orders'] ?? [];
          return orders.map((o) => Order.fromJson(o)).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching orders: $e');
      return [];
    }
  }

  // Get single order by ID
  static Future<Order?> getOrderById(String orderId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/orders/$orderId'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['success'] == true && data['order'] != null) {
          return Order.fromJson(data['order']);
        }
      }
      return null;
    } catch (e) {
      print('Error fetching order: $e');
      return null;
    }
  }

  // Create new order
  static Future<Map<String, dynamic>> createOrder({
    required List<Map<String, dynamic>> items,
    required double totalAmount,
    required Map<String, String> shippingAddress,
    required String email,
    required String phone,
    required String paymentMethod,
    String? mpesaTransactionCode,
    String? notes,
    bool isGuest = false,
  }) async {
    try {
      final body = {
        'items': items,
        'totalAmount': totalAmount,
        'shippingAddress': shippingAddress,
        'email': email,
        'phone': phone,
        'paymentMethod': paymentMethod,
        'mpesaTransactionCode': mpesaTransactionCode,
        'notes': notes,
        'isGuest': isGuest,
      };

      print('📡 Creating order with body: $body');

      final response = await http.post(
        Uri.parse('$baseUrl/orders'),
        headers: _getHeaders(),
        body: json.encode(body),
      );

      print('📥 Order Response Status: ${response.statusCode}');
      print('📥 Order Response Body: ${response.body}');

      final Map<String, dynamic> data = json.decode(response.body);
      
      if (response.statusCode == 201 && data['success'] == true) {
        return {
          'success': true,
          'order': data['order'],
          'stkResponse': data['stkResponse'],
          'requiresPayment': data['requiresPayment'] ?? false,
        };
      } else {
        throw Exception(data['error'] ?? 'Failed to create order');
      }
    } catch (e) {
      throw Exception('Error creating order: $e');
    }
  }

  // Initiate M-Pesa STK Push
  static Future<Map<String, dynamic>> initiateMpesaPayment({
    required String orderId,
    required String phoneNumber,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/mpesa/stk'),
        headers: _getHeaders(),
        body: json.encode({
          'orderId': orderId,
          'phoneNumber': phoneNumber,
        }),
      );

      final Map<String, dynamic> data = json.decode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'data': data['data'],
          'orderId': data['orderId'],
        };
      } else {
        throw Exception(data['error'] ?? 'Failed to initiate payment');
      }
    } catch (e) {
      throw Exception('Error initiating payment: $e');
    }
  }

  // Check order status
  static Future<Order?> getOrderStatus(String orderId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/orders/$orderId'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['success'] == true && data['order'] != null) {
          return Order.fromJson(data['order']);
        }
      }
      return null;
    } catch (e) {
      print('Error checking order status: $e');
      return null;
    }
  }

  // Cancel order
  static Future<bool> cancelOrder(String orderId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/orders?id=$orderId'),
        headers: _getHeaders(),
      );

      final Map<String, dynamic> data = json.decode(response.body);
      return response.statusCode == 200 && data['success'] == true;
    } catch (e) {
      print('Error cancelling order: $e');
      return false;
    }
  }
}