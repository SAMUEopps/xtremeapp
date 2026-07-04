/*import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../models/auth_response.dart';

class UserService {
  static const String baseUrl = 'https://www.xtremeluxurycollection.co.ke/api';
  
  // Auth endpoints
  static const String registerEndpoint = '/auth/register';
  static const String loginEndpoint = '/auth/login';
  static const String logoutEndpoint = '/auth/logout';
  static const String profileEndpoint = '/auth/me';

  // Register user
  static Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$registerEndpoint'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      final data = json.decode(response.body);
      
      if (response.statusCode == 201 && data['success'] == true) {
        return AuthResponse(
          success: true,
          user: User.fromJson(data['user']),
        );
      } else {
        return AuthResponse(
          success: false,
          error: data['error'] ?? 'Registration failed',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  // Login user
  static Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$loginEndpoint'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      final data = json.decode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        return AuthResponse(
          success: true,
          user: User.fromJson(data['user']),
        );
      } else {
        return AuthResponse(
          success: false,
          error: data['error'] ?? 'Invalid credentials',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  // Get current user profile
  static Future<AuthResponse> getCurrentUser() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$profileEndpoint'),
      );

      final data = json.decode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        return AuthResponse(
          success: true,
          user: User.fromJson(data['user']),
        );
      } else {
        return AuthResponse(
          success: false,
          error: data['error'] ?? 'Failed to get user',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  // Logout
  static Future<AuthResponse> logout() async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$logoutEndpoint'),
      );

      final data = json.decode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        return AuthResponse(
          success: true,
        );
      } else {
        return AuthResponse(
          success: false,
          error: data['error'] ?? 'Logout failed',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }
}*/

// lib/services/user_service.dart - Update to handle cookies

/*import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../models/auth_response.dart';

class UserService {
  static const String baseUrl = 'https://www.xtremeluxurycollection.co.ke/api';
  
  // Auth endpoints
  static const String registerEndpoint = '/auth/register';
  static const String loginEndpoint = '/auth/login';
  static const String logoutEndpoint = '/auth/logout';
  static const String profileEndpoint = '/auth/me';

  // Register user
  static Future<http.Response> registerRaw({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl$registerEndpoint'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );
    return response;
  }

  static Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await registerRaw(
        name: name,
        email: email,
        password: password,
      );

      final data = json.decode(response.body);
      
      if (response.statusCode == 201 && data['success'] == true) {
        return AuthResponse(
          success: true,
          user: User.fromJson(data['user']),
        );
      } else {
        return AuthResponse(
          success: false,
          error: data['error'] ?? 'Registration failed',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  // Login user
  static Future<http.Response> loginRaw({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl$loginEndpoint'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
        'password': password,
      }),
    );
    return response;
  }

  static Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await loginRaw(email: email, password: password);

      final data = json.decode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        return AuthResponse(
          success: true,
          user: User.fromJson(data['user']),
        );
      } else {
        return AuthResponse(
          success: false,
          error: data['error'] ?? 'Invalid credentials',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  // Get current user profile
  static Future<AuthResponse> getCurrentUser({String? cookieHeader}) async {
    try {
      final headers = <String, String>{};
      if (cookieHeader != null) {
        headers['Cookie'] = cookieHeader;
      }
      
      final response = await http.get(
        Uri.parse('$baseUrl$profileEndpoint'),
        headers: headers,
      );

      final data = json.decode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        return AuthResponse(
          success: true,
          user: User.fromJson(data['user']),
        );
      } else {
        return AuthResponse(
          success: false,
          error: data['error'] ?? 'Failed to get user',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  // Logout
  static Future<http.Response> logoutRaw({String? cookieHeader}) async {
    final headers = <String, String>{};
    if (cookieHeader != null) {
      headers['Cookie'] = cookieHeader;
    }
    
    final response = await http.post(
      Uri.parse('$baseUrl$logoutEndpoint'),
      headers: headers,
    );
    return response;
  }

  static Future<AuthResponse> logout({String? cookieHeader}) async {
    try {
      final response = await logoutRaw(cookieHeader: cookieHeader);

      final data = json.decode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        return AuthResponse(success: true);
      } else {
        return AuthResponse(
          success: false,
          error: data['error'] ?? 'Logout failed',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }
}*/

// lib/services/user_service.dart (UPDATED to return raw response for cookie extraction)
import 'dart:convert';
import 'package:extreme_app/services/auth_service.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../models/auth_response.dart';

class UserService {
  static const String baseUrl = 'https://www.xtremeluxurycollection.co.ke/api';
  
  // Auth endpoints
  static const String registerEndpoint = '/auth/register';
  static const String loginEndpoint = '/auth/login';
  static const String logoutEndpoint = '/auth/logout';
  static const String profileEndpoint = '/auth/me';

  // Register user - returns raw response for cookie extraction
  static Future<http.Response> registerRaw({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl$registerEndpoint'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );
    return response;
  }

  static Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await registerRaw(
        name: name,
        email: email,
        password: password,
      );

      final data = json.decode(response.body);
      
      // Save cookies to auth service
      if (response.statusCode == 201 && data['success'] == true) {
        authService.saveCookiesFromResponse(response);
        
        return AuthResponse(
          success: true,
          user: data['user'] != null ? User.fromJson(data['user']) : null,
        );
      } else {
        return AuthResponse(
          success: false,
          error: data['error'] ?? 'Registration failed',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  // Login user - returns raw response for cookie extraction
  static Future<http.Response> loginRaw({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl$loginEndpoint'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
        'password': password,
      }),
    );
    return response;
  }

  static Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await loginRaw(email: email, password: password);
      
      final data = json.decode(response.body);
      
      print('Login API Response Status: ${response.statusCode}');
      print('Login API Response Body: ${response.body}');
      
      // Save cookies to auth service
      if (response.statusCode == 200 && data['success'] == true) {
        authService.saveCookiesFromResponse(response);
        
        return AuthResponse(
          success: true,
          user: data['user'] != null ? User.fromJson(data['user']) : null,
        );
      } else {
        return AuthResponse(
          success: false,
          error: data['error'] ?? 'Invalid credentials',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  // Get current user profile
  static Future<AuthResponse> getCurrentUser({String? cookieHeader}) async {
    try {
      final headers = <String, String>{};
      if (cookieHeader != null && cookieHeader.isNotEmpty) {
        headers['Cookie'] = cookieHeader;
      }
      
      final response = await http.get(
        Uri.parse('$baseUrl$profileEndpoint'),
        headers: headers,
      );

      final data = json.decode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        return AuthResponse(
          success: true,
          user: data['user'] != null ? User.fromJson(data['user']) : null,
        );
      } else {
        return AuthResponse(
          success: false,
          error: data['error'] ?? 'Failed to get user',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  // Logout
  static Future<http.Response> logoutRaw({String? cookieHeader}) async {
    final headers = <String, String>{};
    if (cookieHeader != null && cookieHeader.isNotEmpty) {
      headers['Cookie'] = cookieHeader;
    }
    
    final response = await http.post(
      Uri.parse('$baseUrl$logoutEndpoint'),
      headers: headers,
    );
    return response;
  }

  static Future<AuthResponse> logout({String? cookieHeader}) async {
    try {
      final response = await logoutRaw(cookieHeader: cookieHeader);

      final data = json.decode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        return AuthResponse(success: true);
      } else {
        return AuthResponse(
          success: false,
          error: data['error'] ?? 'Logout failed',
        );
      }
    } catch (e) {
      return AuthResponse(
        success: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }
}