/*import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import 'user_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  static const String _keyUser = 'user_data';
  static const String _keyIsLoggedIn = 'is_logged_in';

  User? _currentUser;
  bool _isLoggedIn = false;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  // Initialize auth state from secure storage
  Future<void> init() async {
    final isLoggedIn = await _storage.read(key: _keyIsLoggedIn);
    if (isLoggedIn == 'true') {
      final userData = await _storage.read(key: _keyUser);
      if (userData != null) {
        _isLoggedIn = true;
        // You can parse user data here if needed
      }
    }
  }

  // Register
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await UserService.register(
        name: name,
        email: email,
        password: password,
      );

      if (response.success && response.user != null) {
        await _saveUserSession(response.user!);
        return true;
      } else {
        throw Exception(response.error ?? 'Registration failed');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Login
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await UserService.login(
        email: email,
        password: password,
      );

      if (response.success && response.user != null) {
        await _saveUserSession(response.user!);
        return true;
      } else {
        throw Exception(response.error ?? 'Login failed');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Get current user profile
  Future<void> refreshUserProfile() async {
    try {
      final response = await UserService.getCurrentUser();
      if (response.success && response.user != null) {
        await _saveUserSession(response.user!);
      }
    } catch (e) {
      print('Error refreshing user profile: $e');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await UserService.logout();
    } catch (e) {
      print('Error calling logout API: $e');
    } finally {
      await _clearUserSession();
    }
  }

  // Save user session to secure storage
  Future<void> _saveUserSession(User user) async {
    _currentUser = user;
    _isLoggedIn = true;
    
    await _storage.write(key: _keyIsLoggedIn, value: 'true');
    // Store user data as JSON
    await _storage.write(key: _keyUser, value: userToJson(user));
  }

  // Clear user session
  Future<void> _clearUserSession() async {
    _currentUser = null;
    _isLoggedIn = false;
    
    await _storage.delete(key: _keyIsLoggedIn);
    await _storage.delete(key: _keyUser);
  }

  // Helper to convert user to JSON string
  String userToJson(User user) {
    return '{"id":"${user.id}","name":"${user.name}","email":"${user.email}","role":"${user.role}"}';
  }
}

// Global instance
final authService = AuthService();*/

// lib/services/auth_service.dart - Update to handle cookies

/*import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import 'user_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  static const String _keyUser = 'user_data';
  static const String _keyIsLoggedIn = 'is_logged_in';

  User? _currentUser;
  bool _isLoggedIn = false;
  
  // Cookie jar for managing session cookies
  final Map<String, String> _cookieJar = {};

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  // Get cookies as header string
  String? get cookieHeader {
    if (_cookieJar.isEmpty) return null;
    return _cookieJar.entries.map((e) => '${e.key}=${e.value}').join('; ');
  }

  // Initialize auth state from secure storage
  Future<void> init() async {
    final isLoggedIn = await _storage.read(key: _keyIsLoggedIn);
    if (isLoggedIn == 'true') {
      final userData = await _storage.read(key: _keyUser);
      if (userData != null) {
        _isLoggedIn = true;
        _currentUser = User.fromJson(_decodeUserJson(userData));
      }
    }
  }

  // Register
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await UserService.register(
        name: name,
        email: email,
        password: password,
      );

      if (response.success && response.user != null) {
        await _saveUserSession(response.user!);
        // Save cookies from response
        _saveCookiesFromResponse(response);
        return true;
      } else {
        throw Exception(response.error ?? 'Registration failed');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Login
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await UserService.login(
        email: email,
        password: password,
      );

      if (response.success && response.user != null) {
        await _saveUserSession(response.user!);
        // Save cookies from response
        _saveCookiesFromResponse(response);
        return true;
      } else {
        throw Exception(response.error ?? 'Login failed');
      }
    } catch (e) {
      rethrow;
    }
  }

  void _saveCookiesFromResponse(dynamic response) {
    // Extract cookies from response headers
    if (response is http.Response) {
      final cookieHeader = response.headers['set-cookie'];
      if (cookieHeader != null) {
        // Parse and store cookies
        final cookies = cookieHeader.split(',');
        for (var cookie in cookies) {
          final parts = cookie.split(';');
          if (parts.isNotEmpty) {
            const authTokenKey = 'auth-token=';
            final authPart = parts.firstWhere(
              (p) => p.trim().startsWith(authTokenKey),
              orElse: () => '',
            );
            if (authPart.isNotEmpty) {
              final token = authPart.trim().substring(authTokenKey.length);
              _cookieJar['auth-token'] = token;
            }
          }
        }
      }
    }
  }

  // Get current user profile
  Future<void> refreshUserProfile() async {
    try {
      final response = await UserService.getCurrentUser(cookieHeader: cookieHeader);
      if (response.success && response.user != null) {
        await _saveUserSession(response.user!);
      }
    } catch (e) {
      print('Error refreshing user profile: $e');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await UserService.logout(cookieHeader: cookieHeader);
    } catch (e) {
      print('Error calling logout API: $e');
    } finally {
      await _clearUserSession();
      _cookieJar.clear();
    }
  }

  // Save user session to secure storage
  Future<void> _saveUserSession(User user) async {
    _currentUser = user;
    _isLoggedIn = true;
    
    await _storage.write(key: _keyIsLoggedIn, value: 'true');
    await _storage.write(key: _keyUser, value: _encodeUserJson(user));
  }

  // Clear user session
  Future<void> _clearUserSession() async {
    _currentUser = null;
    _isLoggedIn = false;
    
    await _storage.delete(key: _keyIsLoggedIn);
    await _storage.delete(key: _keyUser);
  }

  String _encodeUserJson(User user) {
    return '{"id":"${user.id}","name":"${user.name}","email":"${user.email}","role":"${user.role}"}';
  }

  Map<String, dynamic> _decodeUserJson(String jsonStr) {
    final Map<String, dynamic> map = {};
    // Simple parsing for stored JSON
    final parts = jsonStr.replaceAll('{', '').replaceAll('}', '').split(',');
    for (var part in parts) {
      final kv = part.split(':');
      if (kv.length == 2) {
        map[kv[0].replaceAll('"', '')] = kv[1].replaceAll('"', '');
      }
    }
    return map;
  }
}

// Global instance
final authService = AuthService();*/

// lib/services/auth_service.dart (UPDATED with better cookie handling)
/*import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'user_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  static const String _keyUser = 'user_data';
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyAuthToken = 'auth_token'; // Store token separately

  User? _currentUser;
  bool _isLoggedIn = false;
  
  // Cookie jar for managing session cookies
  final Map<String, String> _cookieJar = {};

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  // Get cookies as header string
  String? get cookieHeader {
    if (_cookieJar.isEmpty) return null;
    // Format: "auth-token=xxxxx"
    return _cookieJar.entries.map((e) => '${e.key}=${e.value}').join('; ');
  }
  
  // Get just the auth token
  String? get authToken => _cookieJar['auth-token'];

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Initialize auth state from secure storage
  Future<void> init() async {
    try {
      // Try to load saved token
      final savedToken = await _storage.read(key: _keyAuthToken);
      if (savedToken != null && savedToken.isNotEmpty) {
        _cookieJar['auth-token'] = savedToken;
        print('✅ Loaded saved auth token');
      }
      
      final isLoggedIn = await _storage.read(key: _keyIsLoggedIn);
      if (isLoggedIn == 'true') {
        final userData = await _storage.read(key: _keyUser);
        if (userData != null) {
          _isLoggedIn = true;
          _currentUser = User.fromJson(_decodeUserJson(userData));
          print('✅ User session restored: ${_currentUser?.email}');
        }
      }
    } catch (e) {
      print('Error initializing auth: $e');
    }
  }

  // Register
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await UserService.register(
        name: name,
        email: email,
        password: password,
      );

      if (response.success && response.user != null) {
        await _saveUserSession(response.user!);
        return true;
      } else {
        throw Exception(response.error ?? 'Registration failed');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Login
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await UserService.login(
        email: email,
        password: password,
      );

      print('Login response success: ${response.success}');
      print('User: ${response.user?.email}');

      if (response.success && response.user != null) {
        await _saveUserSession(response.user!);
        return true;
      } else {
        throw Exception(response.error ?? 'Login failed');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Save cookies from HTTP response
  void saveCookiesFromResponse(http.Response response) {
    final setCookieHeader = response.headers['set-cookie'];
    if (setCookieHeader != null && setCookieHeader.isNotEmpty) {
      print('📡 Setting cookie from response');
      
      // Parse the cookie
      // Format: "auth-token=eyJhbGc...; Path=/; HttpOnly; SameSite=Lax"
      final cookieParts = setCookieHeader.split(';');
      for (var part in cookieParts) {
        part = part.trim();
        if (part.startsWith('auth-token=')) {
          final token = part.substring('auth-token='.length);
          _cookieJar['auth-token'] = token;
          print('✅ Auth token saved to cookie jar');
          
          // Also save to secure storage for persistence
          _storage.write(key: _keyAuthToken, value: token);
          break;
        }
      }
    }
  }

  // Get current user profile
  Future<void> refreshUserProfile() async {
    try {
      final response = await UserService.getCurrentUser(cookieHeader: cookieHeader);
      if (response.success && response.user != null) {
        await _saveUserSession(response.user!);
      }
    } catch (e) {
      print('Error refreshing user profile: $e');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await UserService.logout(cookieHeader: cookieHeader);
    } catch (e) {
      print('Error calling logout API: $e');
    } finally {
      await _clearUserSession();
      _cookieJar.clear();
      await _storage.delete(key: _keyAuthToken);
    }
  }

  // Save user session to secure storage
  Future<void> _saveUserSession(User user) async {
    _currentUser = user;
    _isLoggedIn = true;
    
    await _storage.write(key: _keyIsLoggedIn, value: 'true');
    await _storage.write(key: _keyUser, value: _encodeUserJson(user));
    
    print('✅ User session saved: ${user.email}');
  }

  // Clear user session
  Future<void> _clearUserSession() async {
    _currentUser = null;
    _isLoggedIn = false;
    
    await _storage.delete(key: _keyIsLoggedIn);
    await _storage.delete(key: _keyUser);
    
    print('✅ User session cleared');
  }

  String _encodeUserJson(User user) {
    return '{"id":"${user.id}","name":"${user.name}","email":"${user.email}","role":"${user.role}"}';
  }

  Map<String, dynamic> _decodeUserJson(String jsonStr) {
    final Map<String, dynamic> map = {};
    try {
      // Simple parsing for stored JSON
      final content = jsonStr.replaceAll('{', '').replaceAll('}', '');
      final parts = content.split(',');
      for (var part in parts) {
        final kv = part.split(':');
        if (kv.length == 2) {
          final key = kv[0].replaceAll('"', '').trim();
          final value = kv[1].replaceAll('"', '').trim();
          map[key] = value;
        }
      }
    } catch (e) {
      print('Error decoding user JSON: $e');
    }
    return map;
  }
}

// Global instance
final authService = AuthService();*/

/*import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'user_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  static const String _keyUser = 'user_data';
  static const String _keyIsLoggedIn = 'is_logged_in';
  
  User? _currentUser;
  bool _isLoggedIn = false;
  
  // Store the session cookie
  String? _sessionCookie;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  
  String? get sessionCookie => _sessionCookie;

  Future<String?> getToken() async {
    // This is for compatibility - return the session cookie as token
    if (_sessionCookie != null) return _sessionCookie;
    
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('session_token');
  }

  // Initialize auth state from secure storage
  Future<void> init() async {
    try {
      final isLoggedIn = await _storage.read(key: _keyIsLoggedIn);
      if (isLoggedIn == 'true') {
        final userData = await _storage.read(key: _keyUser);
        if (userData != null) {
          _isLoggedIn = true;
          _currentUser = User.fromJson(_decodeUserJson(userData));
          print('✅ User session restored: ${_currentUser?.email}');
        }
      }
    } catch (e) {
      print('Error initializing auth: $e');
    }
  }

  // Register
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await UserService.register(
        name: name,
        email: email,
        password: password,
      );

      if (response.success && response.user != null) {
        await _saveUserSession(response.user!);
        return true;
      } else {
        throw Exception(response.error ?? 'Registration failed');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Login
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await UserService.login(
        email: email,
        password: password,
      );

      print('Login response success: ${response.success}');
      print('User: ${response.user?.email}');

      if (response.success && response.user != null) {
        await _saveUserSession(response.user!);
        return true;
      } else {
        throw Exception(response.error ?? 'Login failed');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Save cookies from HTTP response
  void saveCookiesFromResponse(http.Response response) {
    final setCookieHeader = response.headers['set-cookie'];
    if (setCookieHeader != null && setCookieHeader.isNotEmpty) {
      print('📡 Setting cookie from response');
      
      // Parse the cookie - extract the auth-token value
      final cookieParts = setCookieHeader.split(';');
      for (var part in cookieParts) {
        part = part.trim();
        if (part.startsWith('auth-token=')) {
          _sessionCookie = part.substring('auth-token='.length);
          print('✅ Auth token saved: ${_sessionCookie?.substring(0, min(20, _sessionCookie?.length ?? 0))}...');
          
          // Also save to SharedPreferences for persistence
          final prefs = SharedPreferences.getInstance();
          prefs.then((pref) {
            pref.setString('session_token', _sessionCookie!);
          });
          break;
        }
      }
    }
  }

  // Get current user profile
  Future<void> refreshUserProfile() async {
    try {
      final response = await UserService.getCurrentUser(cookieHeader: _sessionCookie);
      if (response.success && response.user != null) {
        await _saveUserSession(response.user!);
      }
    } catch (e) {
      print('Error refreshing user profile: $e');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await UserService.logout(cookieHeader: _sessionCookie);
    } catch (e) {
      print('Error calling logout API: $e');
    } finally {
      await _clearUserSession();
      _sessionCookie = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('session_token');
    }
  }

  // Save user session to secure storage
  Future<void> _saveUserSession(User user) async {
    _currentUser = user;
    _isLoggedIn = true;
    
    await _storage.write(key: _keyIsLoggedIn, value: 'true');
    await _storage.write(key: _keyUser, value: _encodeUserJson(user));
    
    print('✅ User session saved: ${user.email}');
  }

  // Clear user session
  Future<void> _clearUserSession() async {
    _currentUser = null;
    _isLoggedIn = false;
    
    await _storage.delete(key: _keyIsLoggedIn);
    await _storage.delete(key: _keyUser);
    
    print('✅ User session cleared');
  }

  String _encodeUserJson(User user) {
    return '{"id":"${user.id}","name":"${user.name}","email":"${user.email}","role":"${user.role}"}';
  }

  Map<String, dynamic> _decodeUserJson(String jsonStr) {
    final Map<String, dynamic> map = {};
    try {
      final content = jsonStr.replaceAll('{', '').replaceAll('}', '');
      final parts = content.split(',');
      for (var part in parts) {
        final kv = part.split(':');
        if (kv.length == 2) {
          final key = kv[0].replaceAll('"', '').trim();
          final value = kv[1].replaceAll('"', '').trim();
          map[key] = value;
        }
      }
    } catch (e) {
      print('Error decoding user JSON: $e');
    }
    return map;
  }
}

// Helper function
int min(int a, int b) => a < b ? a : b;

// Global instance
final authService = AuthService();*/

import 'package:extreme_app/services/notification_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'user_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  static const String _keyUser = 'user_data';
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyAuthToken = 'auth_token';
  
  User? _currentUser;
  bool _isLoggedIn = false;
  
  // Cookie jar for managing session cookies
  final Map<String, String> _cookieJar = {};

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  // Get cookies as header string
  String? get cookieHeader {
    if (_cookieJar.isEmpty) return null;
    // Format: "auth-token=xxxxx"
    return _cookieJar.entries.map((e) => '${e.key}=${e.value}').join('; ');
  }
  
  // Get just the auth token
  String? get authToken => _cookieJar['auth-token'];

  Future<String?> getToken() async {
    // First check memory
    if (_cookieJar['auth-token'] != null) {
      return _cookieJar['auth-token'];
    }
    
    // Then check secure storage
    final savedToken = await _storage.read(key: _keyAuthToken);
    if (savedToken != null && savedToken.isNotEmpty) {
      _cookieJar['auth-token'] = savedToken;
      return savedToken;
    }
    
    // Finally check SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token != null) {
      await _storage.write(key: _keyAuthToken, value: token);
      _cookieJar['auth-token'] = token;
      return token;
    }
    
    return null;
  }

  // Initialize auth state from secure storage
  Future<void> init() async {
    try {
      // Try to load saved token
      final savedToken = await _storage.read(key: _keyAuthToken);
      if (savedToken != null && savedToken.isNotEmpty) {
        _cookieJar['auth-token'] = savedToken;
        print('✅ Loaded saved auth token');
      }
      
      final isLoggedIn = await _storage.read(key: _keyIsLoggedIn);
      if (isLoggedIn == 'true') {
        final userData = await _storage.read(key: _keyUser);
        if (userData != null) {
          _isLoggedIn = true;
          _currentUser = User.fromJson(_decodeUserJson(userData));
          print('✅ User session restored: ${_currentUser?.email}');
        }
      }
    } catch (e) {
      print('Error initializing auth: $e');
    }
  }

  // Register
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await UserService.register(
        name: name,
        email: email,
        password: password,
      );

      if (response.success && response.user != null) {
        await _saveUserSession(response.user!);
        return true;
      } else {
        throw Exception(response.error ?? 'Registration failed');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Login
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await UserService.login(
        email: email,
        password: password,
      );

      print('Login response success: ${response.success}');
      print('User: ${response.user?.email}');

      if (response.success && response.user != null) {
        await _saveUserSession(response.user!);
        return true;
      } else {
        throw Exception(response.error ?? 'Login failed');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Save cookies from HTTP response
  void saveCookiesFromResponse(http.Response response) {
    final setCookieHeader = response.headers['set-cookie'];
    if (setCookieHeader != null && setCookieHeader.isNotEmpty) {
      print('📡 Setting cookie from response');
      
      // Parse the cookie
      // Format: "auth-token=eyJhbGc...; Path=/; HttpOnly; SameSite=Lax"
      final cookieParts = setCookieHeader.split(';');
      for (var part in cookieParts) {
        part = part.trim();
        if (part.startsWith('auth-token=')) {
          final token = part.substring('auth-token='.length);
          _cookieJar['auth-token'] = token;
          print('✅ Auth token saved to cookie jar');
          
          // Also save to secure storage for persistence
          _storage.write(key: _keyAuthToken, value: token);
          
          // Save to SharedPreferences as well
          SharedPreferences.getInstance().then((prefs) {
            prefs.setString('token', token);
          });
          break;
        }
      }
    }
  }

  // Get current user profile
  Future<void> refreshUserProfile() async {
    try {
      final response = await UserService.getCurrentUser(cookieHeader: cookieHeader);
      if (response.success && response.user != null) {
        await _saveUserSession(response.user!);
      }
    } catch (e) {
      print('Error refreshing user profile: $e');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await UserService.logout(cookieHeader: cookieHeader);
    } catch (e) {
      print('Error calling logout API: $e');
    } finally {
      await _clearUserSession();
      _cookieJar.clear();
      await _storage.delete(key: _keyAuthToken);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
    }
  }

  // Save user session to secure storage
  /*Future<void> _saveUserSession(User user) async {
    _currentUser = user;
    _isLoggedIn = true;
    
    await _storage.write(key: _keyIsLoggedIn, value: 'true');
    await _storage.write(key: _keyUser, value: _encodeUserJson(user));
    
    print('✅ User session saved: ${user.email}');
  }*/

  Future<void> _saveUserSession(User user) async {
    _currentUser = user;
    _isLoggedIn = true;
    
    await _storage.write(key: _keyIsLoggedIn, value: 'true');
    await _storage.write(key: _keyUser, value: _encodeUserJson(user));
    
    // Send FCM token to backend after successful login
    await NotificationService().sendTokenToBackend();
    
    print('✅ User session saved: ${user.email}');
  }

  // Clear user session
  /*Future<void> _clearUserSession() async {
    _currentUser = null;
    _isLoggedIn = false;
    
    await _storage.delete(key: _keyIsLoggedIn);
    await _storage.delete(key: _keyUser);
    
    print('✅ User session cleared');
  }*/

  Future<void> _clearUserSession() async {
    _currentUser = null;
    _isLoggedIn = false;
    
    // Delete FCM token from backend on logout
    await NotificationService().deleteTokenFromBackend();
    
    await _storage.delete(key: _keyIsLoggedIn);
    await _storage.delete(key: _keyUser);
    
    print('✅ User session cleared');
  }

  String _encodeUserJson(User user) {
    return '{"id":"${user.id}","name":"${user.name}","email":"${user.email}","role":"${user.role}"}';
  }

  Map<String, dynamic> _decodeUserJson(String jsonStr) {
    final Map<String, dynamic> map = {};
    try {
      // Simple parsing for stored JSON
      final content = jsonStr.replaceAll('{', '').replaceAll('}', '');
      final parts = content.split(',');
      for (var part in parts) {
        final kv = part.split(':');
        if (kv.length == 2) {
          final key = kv[0].replaceAll('"', '').trim();
          final value = kv[1].replaceAll('"', '').trim();
          map[key] = value;
        }
      }
    } catch (e) {
      print('Error decoding user JSON: $e');
    }
    return map;
  }
}

// Global instance
final authService = AuthService();