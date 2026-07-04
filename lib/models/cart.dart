// lib/models/cart.dart
import 'product.dart';

class Cart {
  final String id;
  final String userId;
  final List<CartItem> items;
  final double totalAmount;
  final DateTime createdAt;
  final DateTime updatedAt;

  Cart({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Cart.fromJson(Map<String, dynamic> json) {
    return Cart(
      id: json['_id'] ?? '',
      userId: json['user']?.toString() ?? '',
      items: (json['items'] as List?)
          ?.map((item) => CartItem.fromJson(item))
          .toList() ?? [],
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class CartItem {
  final String? id;
  final Product product;
  final int quantity;
  final String? size;
  final String? color;
  final double price;

  CartItem({
    this.id,
    required this.product,
    required this.quantity,
    this.size,
    this.color,
    required this.price,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['_id']?.toString(),
      product: Product.fromJson(json['product'] ?? {}),
      quantity: json['quantity'] ?? 1,
      size: json['size'],
      color: json['color'],
      price: (json['price'] ?? 0).toDouble(),
    );
  }

  double get totalPrice => price * quantity;
}