/*import 'dart:convert';
import 'package:extreme_app/services/auth_service.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/category.dart';

class ApiService {
  static const String baseUrl = 'https://www.xtremeluxurycollection.co.ke/api';
  
  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration readTimeout = Duration(seconds: 30);

  // Headers
  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // GET all products
  static Future<List<Product>> getProducts() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/products'),
            headers: _headers,
          )
          .timeout(connectionTimeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['success'] == true) {
          final List<dynamic> productsJson = data['data'] ?? [];
          return productsJson.map((json) => Product.fromJson(json)).toList();
        } else {
          throw Exception(data['error'] ?? 'Failed to load products');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<dynamic> get(String endpoint) async {
  final token = await authService.getToken();
  final response = await http.get(
    Uri.parse('$baseUrl$endpoint'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );
  
  if (response.statusCode == 200) {
    return json.decode(response.body);
  } else {
    throw Exception('Failed to load data');
  }
}

  // GET single product by ID
 /* static Future<Product> getProductById(String productId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/products/$productId'),
            headers: _headers,
          )
          .timeout(connectionTimeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['success'] == true) {
          return Product.fromJson(data['data']);
        } else {
          throw Exception(data['error'] ?? 'Product not found');
        }
      } else if (response.statusCode == 404) {
        throw Exception('Product not found');
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load product: $e');
    }
  }*/

  // GET single product by ID
static Future<Product> getProductById(String productId) async {
  try {
    final url = '$baseUrl/products/$productId';

    print('📡 REQUEST → GET $url');
    print('📡 HEADERS → $_headers');

    final response = await http
        .get(
          Uri.parse(url),
          headers: _headers,
        )
        .timeout(connectionTimeout);

    print('📥 RESPONSE STATUS → ${response.statusCode}');
    print('📥 RAW BODY → ${response.body}');

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);

      print('📦 DECODED JSON → $data');
      print('📦 SUCCESS FLAG → ${data['success']}');
      print('📦 PRODUCT DATA → ${data['data']}');

      if (data['success'] == true) {
        final product = Product.fromJson(data['data']);

        print('✅ PARSED PRODUCT → $product');

        return product;
      } else {
        print('❌ API ERROR → ${data['error']}');
        throw Exception(data['error'] ?? 'Product not found');
      }
    } else if (response.statusCode == 404) {
      print('❌ ERROR → Product not found (404)');
      throw Exception('Product not found');
    } else {
      print('❌ SERVER ERROR → ${response.statusCode}');
      throw Exception('Server error: ${response.statusCode}');
    }
  } catch (e, stackTrace) {
    print('🔥 EXCEPTION → $e');
    print('📍 STACKTRACE → $stackTrace');
    throw Exception('Failed to load product: $e');
  }
}

  // GET all categories
  static Future<List<Category>> getCategories() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/categories'),
            headers: _headers,
          )
          .timeout(connectionTimeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['success'] == true) {
          final List<dynamic> categoriesJson = data['data'] ?? [];
          return categoriesJson.map((json) => Category.fromJson(json)).toList();
        } else {
          throw Exception(data['error'] ?? 'Failed to load categories');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // GET products by category
  static Future<List<Product>> getProductsByCategory(String categoryId) async {
    try {
      final products = await getProducts();
      return products.where((p) => p.category == categoryId).toList();
    } catch (e) {
      throw Exception('Failed to load category products: $e');
    }
  }

  // GET featured products
  static Future<List<Product>> getFeaturedProducts() async {
    try {
      final products = await getProducts();
      return products.where((p) => p.isFeatured && p.isActive).toList();
    } catch (e) {
      throw Exception('Failed to load featured products: $e');
    }
  }

  // Search products
  static Future<List<Product>> searchProducts(String query) async {
    try {
      final products = await getProducts();
      return products.where((p) =>
        p.name.toLowerCase().contains(query.toLowerCase()) ||
        p.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase())) ||
        (p.brand?.toLowerCase().contains(query.toLowerCase()) ?? false)
      ).toList();
    } catch (e) {
      throw Exception('Failed to search products: $e');
    }
  }
}*/


/*CACHED 
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/category.dart';

class ApiService {
  static const String baseUrl = 'https://www.xtremeluxurycollection.co.ke/api';
  
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration readTimeout = Duration(seconds: 30);
  
  // Simple cache
  static Map<String, dynamic> _cache = {};
  static const Duration cacheDuration = Duration(minutes: 5);
  static Map<String, DateTime> _cacheTimestamps = {};

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static bool _isCacheValid(String key) {
    if (!_cache.containsKey(key)) return false;
    final timestamp = _cacheTimestamps[key];
    if (timestamp == null) return false;
    return DateTime.now().difference(timestamp) < cacheDuration;
  }

  static void _setCache(String key, dynamic data) {
    _cache[key] = data;
    _cacheTimestamps[key] = DateTime.now();
  }

  static Future<List<Product>> getProducts() async {
    const cacheKey = 'all_products';
    
    if (_isCacheValid(cacheKey)) {
      print('📦 Using cached products');
      return _cache[cacheKey];
    }
    
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/products'),
            headers: _headers,
          )
          .timeout(connectionTimeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['success'] == true) {
          final List<dynamic> productsJson = data['data'] ?? [];
          final products = productsJson.map((json) => Product.fromJson(json)).toList();
          _setCache(cacheKey, products);
          return products;
        } else {
          throw Exception(data['error'] ?? 'Failed to load products');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching products: $e');
      throw Exception('Network error: $e');
    }
  }

  static Future<Product> getProductById(String productId) async {
    final cacheKey = 'product_$productId';
    
    if (_isCacheValid(cacheKey)) {
      print('📦 Using cached product: $productId');
      return _cache[cacheKey];
    }
    
    try {
      print('📡 FETCHING product: $productId');
      final response = await http
          .get(
            Uri.parse('$baseUrl/products/$productId'),
            headers: _headers,
          )
          .timeout(connectionTimeout);

      print('📡 RESPONSE STATUS: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['success'] == true) {
          final product = Product.fromJson(data['data']);
          _setCache(cacheKey, product);
          return product;
        } else {
          throw Exception(data['error'] ?? 'Product not found');
        }
      } else if (response.statusCode == 404) {
        throw Exception('Product not found');
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching product: $e');
      throw Exception('Failed to load product: $e');
    }
  }

  static Future<List<Category>> getCategories() async {
    const cacheKey = 'all_categories';
    
    if (_isCacheValid(cacheKey)) {
      return _cache[cacheKey];
    }
    
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/categories'),
            headers: _headers,
          )
          .timeout(connectionTimeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['success'] == true) {
          final List<dynamic> categoriesJson = data['data'] ?? [];
          final categories = categoriesJson.map((json) => Category.fromJson(json)).toList();
          _setCache(cacheKey, categories);
          return categories;
        } else {
          throw Exception(data['error'] ?? 'Failed to load categories');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<List<Product>> searchProducts(String query) async {
    // Don't cache search results
    try {
      final products = await getProducts();
      return products.where((p) =>
        p.name.toLowerCase().contains(query.toLowerCase()) ||
        p.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase())) ||
        (p.brand?.toLowerCase().contains(query.toLowerCase()) ?? false)
      ).toList();
    } catch (e) {
      throw Exception('Failed to search products: $e');
    }
  }

  static void clearCache() {
    _cache.clear();
    _cacheTimestamps.clear();
    print('🗑️ Cache cleared');
  }
}
*/



import 'dart:convert';
import 'package:extreme_app/services/auth_service.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/category.dart';

class ApiService {
  static const String baseUrl = 'https://www.xtremeluxurycollection.co.ke/api';
  
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration readTimeout = Duration(seconds: 30);

  // Helper to get headers with cookie
  static Future<Map<String, String>> _getHeaders() async {
    final token = await authService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Cookie': 'auth-token=$token',
    };
  }

  // GET with cookie authentication
  static Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final headers = await _getHeaders();
      
      print('📡 API GET: $baseUrl$endpoint');
      print('📡 Cookie present: ${headers.containsKey('Cookie')}');
      
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      ).timeout(connectionTimeout);
      
      print('📥 Response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        return decoded;
      } else if (response.statusCode == 401) {
        print('🔴 Unauthorized! Need to login again');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('🔴 API GET error: $e');
      throw Exception('Failed to load data: $e');
    }
  }

  // POST with cookie authentication
  static Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) async {
    try {
      final headers = await _getHeaders();
      
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: json.encode(data),
      ).timeout(connectionTimeout);
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to post data: $e');
    }
  }

  // GET all products (no auth needed)
  static Future<List<Product>> getProducts() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/products'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(connectionTimeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['success'] == true) {
          final List<dynamic> productsJson = data['data'] ?? [];
          return productsJson.map((json) => Product.fromJson(json)).toList();
        } else {
          throw Exception(data['error'] ?? 'Failed to load products');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // GET single product by ID
  static Future<Product> getProductById(String productId) async {
    try {
      final url = '$baseUrl/products/$productId';
      print('📡 REQUEST → GET $url');
      
      final response = await http
          .get(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(connectionTimeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['success'] == true) {
          return Product.fromJson(data['data']);
        } else {
          throw Exception(data['error'] ?? 'Product not found');
        }
      } else if (response.statusCode == 404) {
        throw Exception('Product not found');
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      print('🔥 EXCEPTION → $e');
      throw Exception('Failed to load product: $e');
    }
  }

  // GET all categories
  static Future<List<Category>> getCategories() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/categories'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(connectionTimeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        if (data['success'] == true) {
          final List<dynamic> categoriesJson = data['data'] ?? [];
          return categoriesJson.map((json) => Category.fromJson(json)).toList();
        } else {
          throw Exception(data['error'] ?? 'Failed to load categories');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // GET products by category
  static Future<List<Product>> getProductsByCategory(String categoryId) async {
    try {
      final products = await getProducts();
      return products.where((p) => p.category == categoryId).toList();
    } catch (e) {
      throw Exception('Failed to load category products: $e');
    }
  }

  // GET featured products
  static Future<List<Product>> getFeaturedProducts() async {
    try {
      final products = await getProducts();
      return products.where((p) => p.isFeatured && p.isActive).toList();
    } catch (e) {
      throw Exception('Failed to load featured products: $e');
    }
  }

  // Search products
  static Future<List<Product>> searchProducts(String query) async {
    try {
      final products = await getProducts();
      return products.where((p) =>
        p.name.toLowerCase().contains(query.toLowerCase()) ||
        p.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase())) ||
        (p.brand?.toLowerCase().contains(query.toLowerCase()) ?? false)
      ).toList();
    } catch (e) {
      throw Exception('Failed to search products: $e');
    }
  }
}