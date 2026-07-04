// lib/services/cart_service.dart
/*import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cart.dart';
import 'auth_service.dart';

class CartService {
  static const String baseUrl = 'https://www.xtremeluxurycollection.co.ke/api';
  
  static Map<String, String> _getHeaders() {
    return {
      'Content-Type': 'application/json',
    };
  }

  // Get user's cart
  static Future<Cart?> getCart() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/cart'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['success'] == true && data['cart'] != null) {
          return Cart.fromJson(data['cart']);
        }
      }
      return null;
    } catch (e) {
      print('Error fetching cart: $e');
      return null;
    }
  }

  // Add item to cart
  static Future<Cart?> addToCart({
    required String productId,
    int quantity = 1,
    String? size,
    String? color,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/cart'),
        headers: _getHeaders(),
        body: json.encode({
          'productId': productId,
          'quantity': quantity,
          'size': size,
          'color': color,
        }),
      );

      final Map<String, dynamic> data = json.decode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return Cart.fromJson(data['cart']);
      } else {
        throw Exception(data['error'] ?? 'Failed to add to cart');
      }
    } catch (e) {
      throw Exception('Error adding to cart: $e');
    }
  }

  // Update cart item quantity
  static Future<Cart?> updateCartItem({
    required String itemId,
    required int quantity,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/cart/items/$itemId'),
        headers: _getHeaders(),
        body: json.encode({'quantity': quantity}),
      );

      final Map<String, dynamic> data = json.decode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return Cart.fromJson(data['cart']);
      } else {
        throw Exception(data['error'] ?? 'Failed to update cart');
      }
    } catch (e) {
      throw Exception('Error updating cart: $e');
    }
  }

  // Remove item from cart
  static Future<Cart?> removeCartItem({required String itemId}) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/cart/items/$itemId'),
        headers: _getHeaders(),
      );

      final Map<String, dynamic> data = json.decode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return Cart.fromJson(data['cart']);
      } else {
        throw Exception(data['error'] ?? 'Failed to remove item');
      }
    } catch (e) {
      throw Exception('Error removing item: $e');
    }
  }

  // Clear cart
  static Future<bool> clearCart() async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/cart'),
        headers: _getHeaders(),
      );

      final Map<String, dynamic> data = json.decode(response.body);
      return response.statusCode == 200 && data['success'] == true;
    } catch (e) {
      print('Error clearing cart: $e');
      return false;
    }
  }

  // Get cart item count
  static Future<int> getCartCount() async {
    final cart = await getCart();
    if (cart == null) return 0;

    return cart.items.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );
  }
}*/

// lib/services/cart_service.dart (UPDATED with auth)
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cart.dart';
import 'auth_service.dart';

class CartService {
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
    
    print('📡 CartService Headers: $headers'); // Debug log
    
    return headers;
  }

  // Get user's cart
  static Future<Cart?> getCart() async {
    try {
      print('📡 GET Cart - Auth cookie present: ${authService.cookieHeader != null}');
      
      final response = await http.get(
        Uri.parse('$baseUrl/cart'),
        headers: _getHeaders(),
      );

      print('📥 Cart Response Status: ${response.statusCode}');
      print('📥 Cart Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['success'] == true && data['cart'] != null) {
          return Cart.fromJson(data['cart']);
        }
      } else if (response.statusCode == 401) {
        print('❌ Unauthorized - User not logged in');
        return null;
      }
      return null;
    } catch (e) {
      print('Error fetching cart: $e');
      return null;
    }
  }

  // Add item to cart
  static Future<Cart?> addToCart({
    required String productId,
    int quantity = 1,
    String? size,
    String? color,
  }) async {
    try {
      final body = {
        'productId': productId,
        'quantity': quantity,
      };
      if (size != null && size.isNotEmpty) body['size'] = size;
      if (color != null && color.isNotEmpty) body['color'] = color;
      
      print('📡 POST Cart - Adding product: $productId');
      print('📡 Request Body: $body');
      print('📡 Auth cookie present: ${authService.cookieHeader != null}');
      
      final response = await http.post(
        Uri.parse('$baseUrl/cart'),
        headers: _getHeaders(),
        body: json.encode(body),
      );

      print('📥 Add to Cart Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      final Map<String, dynamic> data = json.decode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        return Cart.fromJson(data['cart']);
      } else if (response.statusCode == 401) {
        throw Exception('Please login to add items to cart');
      } else {
        throw Exception(data['error'] ?? 'Failed to add to cart');
      }
    } catch (e) {
      print('Error adding to cart: $e');
      throw Exception('Error adding to cart: $e');
    }
  }

  // Update cart item quantity
  static Future<Cart?> updateCartItem({
    required String itemId,
    required int quantity,
  }) async {
    try {
      print('📡 PUT Cart Item - ID: $itemId, Quantity: $quantity');
      
      final response = await http.put(
        Uri.parse('$baseUrl/cart/items/$itemId'),
        headers: _getHeaders(),
        body: json.encode({'quantity': quantity}),
      );

      print('📥 Update Response Status: ${response.statusCode}');

      final Map<String, dynamic> data = json.decode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return Cart.fromJson(data['cart']);
      } else {
        throw Exception(data['error'] ?? 'Failed to update cart');
      }
    } catch (e) {
      print('Error updating cart: $e');
      throw Exception('Error updating cart: $e');
    }
  }

  // Remove item from cart
  static Future<Cart?> removeCartItem({required String itemId}) async {
    try {
      print('📡 DELETE Cart Item - ID: $itemId');
      
      final response = await http.delete(
        Uri.parse('$baseUrl/cart/items/$itemId'),
        headers: _getHeaders(),
      );

      print('📥 Delete Response Status: ${response.statusCode}');

      final Map<String, dynamic> data = json.decode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return Cart.fromJson(data['cart']);
      } else {
        throw Exception(data['error'] ?? 'Failed to remove item');
      }
    } catch (e) {
      print('Error removing item: $e');
      throw Exception('Error removing item: $e');
    }
  }

  // Clear cart
  static Future<bool> clearCart() async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/cart'),
        headers: _getHeaders(),
      );

      final Map<String, dynamic> data = json.decode(response.body);
      return response.statusCode == 200 && data['success'] == true;
    } catch (e) {
      print('Error clearing cart: $e');
      return false;
    }
  }

// Get cart item count
static Future<int> getCartCount() async {
  final cart = await getCart();
  if (cart == null) return 0;

  return cart.items.fold<int>(
    0,
    (sum, item) => sum + item.quantity,
  );
}
}