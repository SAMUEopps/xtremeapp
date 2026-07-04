// lib/services/admin_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/order.dart';
import '../models/user_model.dart';

class AdminService {
  static const String baseUrl = 'https://www.xtremeluxurycollection.co.ke/api';
  
  static Map<String, String> _getHeaders({String? cookieHeader}) {
    final headers = {'Content-Type': 'application/json'};
    if (cookieHeader != null) {
      headers['Cookie'] = cookieHeader;
    }
    return headers;
  }

  // ==================== PRODUCT MANAGEMENT ====================
  
  // Get all products (admin view)
  static Future<List<Product>> getProducts({
    int page = 1,
    int limit = 10,
    String? search,
    String? status,
    String? category,
    String? cookieHeader,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
        if (search != null && search.isNotEmpty) 'search': search,
        if (status != null && status.isNotEmpty) 'status': status,
        if (category != null && category.isNotEmpty) 'category': category,
      };
      
      final uri = Uri.parse('$baseUrl/admin/products').replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: _getHeaders(cookieHeader: cookieHeader));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['success'] == true) {
          final List<dynamic> products = data['data'] ?? [];
          return products.map((p) => Product.fromJson(p)).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching admin products: $e');
      return [];
    }
  }

  // Get single product by ID
  static Future<Product?> getProductById(String productId, {String? cookieHeader}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/products/$productId'),
        headers: _getHeaders(cookieHeader: cookieHeader),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['success'] == true && data['product'] != null) {
          return Product.fromJson(data['product']);
        }
      }
      return null;
    } catch (e) {
      print('Error fetching product: $e');
      return null;
    }
  }

  // Create product
  static Future<Product?> createProduct(Map<String, dynamic> productData, {String? cookieHeader}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/admin/products'),
        headers: _getHeaders(cookieHeader: cookieHeader),
        body: json.encode(productData),
      );

      final Map<String, dynamic> data = json.decode(response.body);
      if (response.statusCode == 201 && data['success'] == true) {
        return Product.fromJson(data['product']);
      } else {
        throw Exception(data['error'] ?? 'Failed to create product');
      }
    } catch (e) {
      throw Exception('Error creating product: $e');
    }
  }

  // Update product
  static Future<Product?> updateProduct(String productId, Map<String, dynamic> updates, {String? cookieHeader}) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/admin/products/$productId'),
        headers: _getHeaders(cookieHeader: cookieHeader),
        body: json.encode(updates),
      );

      final Map<String, dynamic> data = json.decode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return Product.fromJson(data['product']);
      } else {
        throw Exception(data['error'] ?? 'Failed to update product');
      }
    } catch (e) {
      throw Exception('Error updating product: $e');
    }
  }

  // Delete product
  static Future<bool> deleteProduct(String productId, {String? cookieHeader}) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/admin/products/$productId'),
        headers: _getHeaders(cookieHeader: cookieHeader),
      );

      final Map<String, dynamic> data = json.decode(response.body);
      return response.statusCode == 200 && data['success'] == true;
    } catch (e) {
      print('Error deleting product: $e');
      return false;
    }
  }

  // ==================== ORDER MANAGEMENT ====================
  
  // Get all orders (admin view)
  static Future<List<Order>> getAllOrders({String? cookieHeader}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/orders'),
        headers: _getHeaders(cookieHeader: cookieHeader),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['success'] == true) {
          final List<dynamic> orders = data['data'] ?? [];
          return orders.map((o) => Order.fromJson(o)).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching admin orders: $e');
      return [];
    }
  }

  // Get single order by ID (admin)
  static Future<Order?> getOrderById(String orderId, {String? cookieHeader}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/orders/$orderId'),
        headers: _getHeaders(cookieHeader: cookieHeader),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return Order.fromJson(data['data']);
        }
      }
      return null;
    } catch (e) {
      print('Error fetching order: $e');
      return null;
    }
  }

  // Update order status (admin)
  static Future<Order?> updateOrderStatus(
    String orderId, {
    required String orderStatus,
    String? paymentStatus,
    String? trackingNumber,
    String? notes,
    String? cookieHeader,
  }) async {
    try {
      final updates = <String, dynamic>{
        'orderStatus': orderStatus,
        if (paymentStatus != null) 'paymentStatus': paymentStatus,
        if (trackingNumber != null) 'trackingNumber': trackingNumber,
        if (notes != null) 'notes': notes,
      };

      final response = await http.patch(
        Uri.parse('$baseUrl/admin/orders/$orderId'),
        headers: _getHeaders(cookieHeader: cookieHeader),
        body: json.encode(updates),
      );

      final Map<String, dynamic> data = json.decode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return Order.fromJson(data['data']);
      } else {
        throw Exception(data['error'] ?? 'Failed to update order');
      }
    } catch (e) {
      throw Exception('Error updating order: $e');
    }
  }

  // Cancel order (admin)
  static Future<bool> cancelOrder(String orderId, {String? cookieHeader}) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/admin/orders/$orderId'),
        headers: _getHeaders(cookieHeader: cookieHeader),
      );

      final Map<String, dynamic> data = json.decode(response.body);
      return response.statusCode == 200 && data['success'] == true;
    } catch (e) {
      print('Error cancelling order: $e');
      return false;
    }
  }

  // ==================== USER MANAGEMENT ====================
  
  // Get all users (admin)
  static Future<List<User>> getAllUsers({
    int page = 1,
    int limit = 10,
    String? search,
    String? cookieHeader,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
        if (search != null && search.isNotEmpty) 'search': search,
      };
      
      final uri = Uri.parse('$baseUrl/admin/users').replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: _getHeaders(cookieHeader: cookieHeader));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['success'] == true) {
          final List<dynamic> users = data['data'] ?? [];
          return users.map((u) => User.fromJson(u)).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error fetching users: $e');
      return [];
    }
  }

  // Update user role (admin)
  static Future<User?> updateUserRole(String userId, String role, {String? cookieHeader}) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/admin/users/$userId'),
        headers: _getHeaders(cookieHeader: cookieHeader),
        body: json.encode({'role': role}),
      );

      final Map<String, dynamic> data = json.decode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return User.fromJson(data['user']);
      } else {
        throw Exception(data['error'] ?? 'Failed to update user role');
      }
    } catch (e) {
      throw Exception('Error updating user role: $e');
    }
  }

  // Delete user (admin)
  static Future<bool> deleteUser(String userId, {String? cookieHeader}) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/admin/users/$userId'),
        headers: _getHeaders(cookieHeader: cookieHeader),
      );

      final Map<String, dynamic> data = json.decode(response.body);
      return response.statusCode == 200 && data['success'] == true;
    } catch (e) {
      print('Error deleting user: $e');
      return false;
    }
  }

  // ==================== DASHBOARD STATS ====================
  
  // Get dashboard statistics
  static Future<Map<String, dynamic>> getDashboardStats({String? cookieHeader}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/admin/stats'),
        headers: _getHeaders(cookieHeader: cookieHeader),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['success'] == true) {
          return data['data'] ?? {};
        }
      }
      return {};
    } catch (e) {
      print('Error fetching stats: $e');
      return {};
    }
  }
}