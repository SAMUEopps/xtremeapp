/*class Product {
  final String id;
  final String name;
  final String slug;
  final String? shortDescription;
  final String? description;
  final double price;
  final double? comparePrice;
  final List<ProductImage> images;
  final int stock;
  final String sku;
  final String category;
  final String? subcategory;
  final String? brand;
  final String gender;
  final List<ProductSize> sizes;
  final List<ProductColor> colors;
  final bool isFeatured;
  final bool isActive;
  final List<String> tags;
  final double? weight;
  final String? material;
  final String? styleCode;
  final DateTime? releaseDate;
  final String condition;
  final int totalStock;

  Product({
    required this.id,
    required this.name,
    required this.slug,
    this.shortDescription,
    this.description,
    required this.price,
    this.comparePrice,
    required this.images,
    required this.stock,
    required this.sku,
    required this.category,
    this.subcategory,
    this.brand,
    required this.gender,
    required this.sizes,
    required this.colors,
    required this.isFeatured,
    required this.isActive,
    required this.tags,
    this.weight,
    this.material,
    this.styleCode,
    this.releaseDate,
    required this.condition,
    required this.totalStock,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'],
      name: json['name'],
      slug: json['slug'],
      shortDescription: json['shortDescription'],
      description: json['description'],
      price: json['price'].toDouble(),
      comparePrice: json['comparePrice']?.toDouble(),
      images: (json['images'] as List?)
          ?.map((img) => ProductImage.fromJson(img))
          .toList() ?? [],
      stock: json['stock'],
      sku: json['sku'],
      category: json['category'],
      subcategory: json['subcategory'],
      brand: json['brand'],
      gender: json['gender'],
      sizes: (json['sizes'] as List?)
          ?.map((size) => ProductSize.fromJson(size))
          .toList() ?? [],
      colors: (json['colors'] as List?)
          ?.map((color) => ProductColor.fromJson(color))
          .toList() ?? [],
      isFeatured: json['isFeatured'] ?? false,
      isActive: json['isActive'] ?? true,
      tags: (json['tags'] as List?)?.map((t) => t.toString()).toList() ?? [],
      weight: json['weight']?.toDouble(),
      material: json['material'],
      styleCode: json['styleCode'],
      releaseDate: json['releaseDate'] != null ? DateTime.parse(json['releaseDate']) : null,
      condition: json['condition'] ?? 'new',
      totalStock: json['totalStock'],
    );
  }

  double get discountPercentage {
    if (comparePrice == null || comparePrice == 0) return 0;
    return ((comparePrice! - price) / comparePrice! * 100).roundToDouble();
  }

  bool get hasDiscount => discountPercentage > 0;

  String get formattedPrice => '\Ksh ${price.toStringAsFixed(0)}';
  String get formattedComparePrice => comparePrice != null ? '\Ksh ${comparePrice!.toStringAsFixed(0)}' : '';
}

class ProductImage {
  final String url;
  final String? publicId;
  final String? alt;
  final bool isPrimary;
  final int? width;
  final int? height;
  final String? format;

  ProductImage({
    required this.url,
    this.publicId,
    this.alt,
    this.isPrimary = false,
    this.width,
    this.height,
    this.format,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      url: json['url'],
      publicId: json['publicId'],
      alt: json['alt'],
      isPrimary: json['isPrimary'] ?? false,
      width: json['width'],
      height: json['height'],
      format: json['format'],
    );
  }
}

class ProductSize {
  final String size;
  final String system;
  final int stock;

  ProductSize({
    required this.size,
    required this.system,
    required this.stock,
  });

  factory ProductSize.fromJson(Map<String, dynamic> json) {
    return ProductSize(
      size: json['size'],
      system: json['system'],
      stock: json['stock'],
    );
  }
}

class ProductColor {
  final String name;
  final String hex;
  final List<String>? images;

  ProductColor({
    required this.name,
    required this.hex,
    this.images,
  });

  factory ProductColor.fromJson(Map<String, dynamic> json) {
    return ProductColor(
      name: json['name'],
      hex: json['hex'],
      images: (json['images'] as List?)?.map((i) => i.toString()).toList(),
    );
  }
}*/

import 'package:flutter/material.dart';

class Product {
  final String id;
  final String name;
  final String slug;
  final String? shortDescription;
  final String? description;
  final double price;
  final double? comparePrice;
  final List<ProductImage> images;
  final int stock;
  final String sku;
  final CategoryRef category;  // Changed from String to CategoryRef
  final String? subcategory;
  final String? brand;
  final String gender;
  final List<ProductSize> sizes;
  final List<ProductColor> colors;
  final bool isFeatured;
  final bool isActive;
  final List<String> tags;
  final double? weight;
  final String? material;
  final String? styleCode;
  final DateTime? releaseDate;
  final String condition;
  final int totalStock;

  Product({
    required this.id,
    required this.name,
    required this.slug,
    this.shortDescription,
    this.description,
    required this.price,
    this.comparePrice,
    required this.images,
    required this.stock,
    required this.sku,
    required this.category,
    this.subcategory,
    this.brand,
    required this.gender,
    required this.sizes,
    required this.colors,
    required this.isFeatured,
    required this.isActive,
    required this.tags,
    this.weight,
    this.material,
    this.styleCode,
    this.releaseDate,
    required this.condition,
    required this.totalStock,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // Handle category - could be String or Object
    CategoryRef categoryRef;
    if (json['category'] is String) {
      categoryRef = CategoryRef(id: json['category'], name: null, slug: null);
    } else if (json['category'] is Map<String, dynamic>) {
      final catMap = json['category'] as Map<String, dynamic>;
      categoryRef = CategoryRef(
        id: catMap['_id'] ?? catMap['id'],
        name: catMap['name'],
        slug: catMap['slug'],
      );
    } else {
      categoryRef = CategoryRef(id: '', name: null, slug: null);
    }

    return Product(
      id: json['_id'] ?? json['id'],
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      shortDescription: json['shortDescription'],
      description: json['description'],
      price: (json['price'] ?? 0).toDouble(),
      comparePrice: json['comparePrice']?.toDouble(),
      images: (json['images'] as List?)
          ?.map((img) => ProductImage.fromJson(img))
          .toList() ?? [],
      stock: json['stock'] ?? 0,
      sku: json['sku'] ?? '',
      category: categoryRef,
      subcategory: json['subcategory'],
      brand: json['brand'],
      gender: json['gender'] ?? 'unisex',
      sizes: (json['sizes'] as List?)
          ?.map((size) => ProductSize.fromJson(size))
          .toList() ?? [],
      colors: (json['colors'] as List?)
          ?.map((color) => ProductColor.fromJson(color))
          .toList() ?? [],
      isFeatured: json['isFeatured'] ?? false,
      isActive: json['isActive'] ?? true,
      tags: (json['tags'] as List?)?.map((t) => t.toString()).toList() ?? [],
      weight: json['weight']?.toDouble(),
      material: json['material'],
      styleCode: json['styleCode'],
      releaseDate: json['releaseDate'] != null 
          ? DateTime.tryParse(json['releaseDate']) 
          : null,
      condition: json['condition'] ?? 'new',
      totalStock: json['totalStock'] ?? json['stock'] ?? 0,
    );
  }

  String get categoryName => category.name ?? 'Category';
  String get categoryId => category.id;
  
  double get discountPercentage {
    if (comparePrice == null || comparePrice == 0) return 0;
    return ((comparePrice! - price) / comparePrice! * 100).roundToDouble();
  }

  bool get hasDiscount => discountPercentage > 0;

  String get formattedPrice => '\Ksh ${price.toStringAsFixed(0)}';
  String get formattedComparePrice => comparePrice != null 
      ? '\Ksh ${comparePrice!.toStringAsFixed(0)}' 
      : '';
}

// Category Reference class for handling both String and Object category
class CategoryRef {
  final String id;
  final String? name;
  final String? slug;

  CategoryRef({
    required this.id,
    this.name,
    this.slug,
  });

  factory CategoryRef.fromJson(Map<String, dynamic> json) {
    return CategoryRef(
      id: json['_id'] ?? json['id'],
      name: json['name'],
      slug: json['slug'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'slug': slug,
    };
  }
}

class ProductImage {
  final String url;
  final String? publicId;
  final String? alt;
  final bool isPrimary;
  final int? width;
  final int? height;
  final String? format;

  ProductImage({
    required this.url,
    this.publicId,
    this.alt,
    this.isPrimary = false,
    this.width,
    this.height,
    this.format,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      url: json['url'] ?? '',
      publicId: json['publicId'],
      alt: json['alt'],
      isPrimary: json['isPrimary'] ?? false,
      width: json['width'],
      height: json['height'],
      format: json['format'],
    );
  }
}

class ProductSize {
  final String size;
  final String system;
  final int stock;

  ProductSize({
    required this.size,
    required this.system,
    required this.stock,
  });

  factory ProductSize.fromJson(Map<String, dynamic> json) {
    return ProductSize(
      size: json['size'] ?? '',
      system: json['system'] ?? 'EU',
      stock: json['stock'] ?? 0,
    );
  }
}

class ProductColor {
  final String name;
  final String hex;
  final List<String> images;

  ProductColor({
    required this.name,
    required this.hex,
    this.images = const [],
  });

  factory ProductColor.fromJson(Map<String, dynamic> json) {
    return ProductColor(
      name: json['name'] ?? '',
      hex: json['hex'] ?? '#000000',
      images: (json['images'] as List?)?.map((i) => i.toString()).toList() ?? [],
    );
  }
  
  Color get color {
    try {
      return Color(int.parse('0xFF${hex.replaceFirst('#', '')}'));
    } catch (e) {
      return const Color(0xFFfcbd04);
    }
  }
}