// lib/models/order.dart
import 'package:flutter/material.dart';

import 'product.dart';

class Order {
  final String id;
  final String orderNumber;
  final String? userId;
  final List<OrderItem> items;
  final double totalAmount;
  final ShippingAddress shippingAddress;
  final ContactInfo contactInfo;
  final String paymentMethod;
  final String paymentStatus;
  final MpesaDetails? mpesaDetails;
  final String orderStatus;
  final String? trackingNumber;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool requiresPayment;
  final Map<String, dynamic>? paymentMetadata;

  Order({
    required this.id,
    required this.orderNumber,
    this.userId,
    required this.items,
    required this.totalAmount,
    required this.shippingAddress,
    required this.contactInfo,
    required this.paymentMethod,
    required this.paymentStatus,
    this.mpesaDetails,
    required this.orderStatus,
    this.trackingNumber,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.requiresPayment = false,
    this.paymentMetadata,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['_id'] ?? '',
      orderNumber: json['orderNumber'] ?? '',
      userId: json['user']?.toString(),
      items: (json['items'] as List?)
          ?.map((item) => OrderItem.fromJson(item))
          .toList() ?? [],
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      shippingAddress: ShippingAddress.fromJson(json['shippingAddress'] ?? {}),
      contactInfo: ContactInfo.fromJson(json['contactInfo'] ?? {}),
      paymentMethod: json['paymentMethod'] ?? '',
      paymentStatus: json['paymentStatus'] ?? 'pending',
      mpesaDetails: json['mpesaDetails'] != null 
          ? MpesaDetails.fromJson(json['mpesaDetails']) 
          : null,
      orderStatus: json['orderStatus'] ?? 'pending',
      trackingNumber: json['trackingNumber'],
      notes: json['notes'],
      requiresPayment: json['requiresPayment'] ?? false,
      paymentMetadata: json['paymentMetadata'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  bool get isPending => orderStatus == 'pending';
  bool get isProcessing => orderStatus == 'processing';
  bool get isShipped => orderStatus == 'shipped';
  bool get isDelivered => orderStatus == 'delivered';
  bool get isCancelled => orderStatus == 'cancelled';
  
  bool get isPaid => paymentStatus == 'paid';
  bool get isPaymentPending => paymentStatus == 'pending';
  
  String get statusText {
    switch (orderStatus) {
      case 'pending': return 'Pending';
      case 'processing': return 'Processing';
      case 'shipped': return 'Shipped';
      case 'delivered': return 'Delivered';
      case 'cancelled': return 'Cancelled';
      default: return orderStatus;
    }
  }
  
  Color get statusColor {
    switch (orderStatus) {
      case 'pending': return Colors.orange;
      case 'processing': return Colors.blue;
      case 'shipped': return Colors.purple;
      case 'delivered': return Colors.green;
      case 'cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }
}

class OrderItem {
  final String productId;
  final String name;
  final int quantity;
  final String? size;
  final String? color;
  final double price;
  final Product? product;

  OrderItem({
    required this.productId,
    required this.name,
    required this.quantity,
    this.size,
    this.color,
    required this.price,
    this.product,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['product']?.toString() ?? '',
      name: json['name'] ?? '',
      quantity: json['quantity'] ?? 1,
      size: json['size'],
      color: json['color'],
      price: (json['price'] ?? 0).toDouble(),
      product: json['product'] != null && json['product'] is Map
          ? Product.fromJson(json['product'])
          : null,
    );
  }

  double get totalPrice => price * quantity;
}

class ShippingAddress {
  final String street;
  final String city;
  final String state;
  final String zipCode;
  final String country;

  ShippingAddress({
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.country,
  });

  factory ShippingAddress.fromJson(Map<String, dynamic> json) {
    return ShippingAddress(
      street: json['street'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      zipCode: json['zipCode'] ?? '',
      country: json['country'] ?? 'Kenya',
    );
  }

  Map<String, String> toJson() {
    return {
      'street': street,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'country': country,
    };
  }
  
  String get formattedAddress {
    return '$street, $city, $state, $zipCode, $country';
  }
}

class ContactInfo {
  final String email;
  final String phone;
  final String? fullName;

  ContactInfo({
    required this.email,
    required this.phone,
    this.fullName,
  });

  factory ContactInfo.fromJson(Map<String, dynamic> json) {
    return ContactInfo(
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      fullName: json['fullName'],
    );
  }
}

class MpesaDetails {
  final String phoneNumber;
  final String? transactionCode;
  final double amount;
  final DateTime? paidAt;

  MpesaDetails({
    required this.phoneNumber,
    this.transactionCode,
    required this.amount,
    this.paidAt,
  });

  factory MpesaDetails.fromJson(Map<String, dynamic> json) {
    return MpesaDetails(
      phoneNumber: json['phoneNumber'] ?? '',
      transactionCode: json['transactionCode'],
      amount: (json['amount'] ?? 0).toDouble(),
      paidAt: json['paidAt'] != null 
          ? DateTime.tryParse(json['paidAt']) 
          : null,
    );
  }
}