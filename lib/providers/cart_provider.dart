// lib/providers/cart_provider.dart
/*import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../models/cart.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  Cart? _cart;
  bool _isLoading = false;
  String? _errorMessage;

  Cart? get cart => _cart;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  int get itemCount {
    if (_cart == null) return 0;
    return _cart!.items.fold(0, (sum, item) => sum + item.quantity);
  }
  
  double get totalAmount => _cart?.totalAmount ?? 0;

  // Load cart from API
  Future<void> loadCart() async {
    setLoading(true);
    try {
      final cart = await CartService.getCart();
      _cart = cart;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      setLoading(false);
    }
  }

  // Add item to cart
  Future<bool> addToCart({
    required String productId,
    int quantity = 1,
    String? size,
    String? color,
    double? price,
  }) async {
    setLoading(true);
    try {
      final updatedCart = await CartService.addToCart(
        productId: productId,
        quantity: quantity,
        size: size,
        color: color,
      );
      _cart = updatedCart;
      _errorMessage = null;
      setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      setLoading(false);
      return false;
    }
  }

  // Update cart item quantity
  Future<bool> updateQuantity(String itemId, int quantity) async {
    setLoading(true);
    try {
      final updatedCart = await CartService.updateCartItem(
        itemId: itemId,
        quantity: quantity,
      );
      _cart = updatedCart;
      _errorMessage = null;
      setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      setLoading(false);
      return false;
    }
  }

  // Remove item from cart
  Future<bool> removeItem(String itemId) async {
    setLoading(true);
    try {
      final updatedCart = await CartService.removeCartItem(itemId: itemId);
      _cart = updatedCart;
      _errorMessage = null;
      setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      setLoading(false);
      return false;
    }
  }

  // Clear cart
  Future<void> clearCart() async {
    setLoading(true);
    try {
      await CartService.clearCart();
      _cart = null;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      setLoading(false);
    }
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}*/

// lib/providers/cart_provider.dart (UPDATED)
import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../models/cart.dart';
import '../models/product.dart';
import '../services/auth_service.dart';

class CartProvider extends ChangeNotifier {
  Cart? _cart;
  bool _isLoading = false;
  String? _errorMessage;

  Cart? get cart => _cart;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  int get itemCount {
    if (_cart == null) return 0;
    return _cart!.items.fold(0, (sum, item) => sum + item.quantity);
  }
  
  double get totalAmount => _cart?.totalAmount ?? 0;

  // Load cart from API - will return null if not logged in
  Future<void> loadCart() async {
    // Don't try to load cart if not logged in
    if (!authService.isLoggedIn) {
      print('⚠️ Not logged in, skipping cart load');
      _cart = null;
      notifyListeners();
      return;
    }
    
    setLoading(true);
    try {
      final cart = await CartService.getCart();
      _cart = cart;
      _errorMessage = null;
      print('✅ Cart loaded: ${_cart?.items.length ?? 0} items');
    } catch (e) {
      _errorMessage = e.toString();
      print('❌ Error loading cart: $e');
    } finally {
      setLoading(false);
    }
  }

  // Add item to cart
  Future<bool> addToCart({
    required String productId,
    int quantity = 1,
    String? size,
    String? color,
    double? price,
  }) async {
    // Check if user is logged in
    if (!authService.isLoggedIn) {
      _errorMessage = 'Please login to add items to cart';
      notifyListeners();
      return false;
    }
    
    setLoading(true);
    try {
      final updatedCart = await CartService.addToCart(
        productId: productId,
        quantity: quantity,
        size: size,
        color: color,
      );
      _cart = updatedCart;
      _errorMessage = null;
      setLoading(false);
      print('✅ Item added to cart, total items: ${_cart?.items.length ?? 0}');
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      setLoading(false);
      print('❌ Error adding to cart: $e');
      return false;
    }
  }

  // Update cart item quantity
  Future<bool> updateQuantity(String itemId, int quantity) async {
    setLoading(true);
    try {
      final updatedCart = await CartService.updateCartItem(
        itemId: itemId,
        quantity: quantity,
      );
      _cart = updatedCart;
      _errorMessage = null;
      setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      setLoading(false);
      return false;
    }
  }

  // Remove item from cart
  Future<bool> removeItem(String itemId) async {
    setLoading(true);
    try {
      final updatedCart = await CartService.removeCartItem(itemId: itemId);
      _cart = updatedCart;
      _errorMessage = null;
      setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      setLoading(false);
      return false;
    }
  }

  // Clear cart
  Future<void> clearCart() async {
    setLoading(true);
    try {
      await CartService.clearCart();
      _cart = null;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      setLoading(false);
    }
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}