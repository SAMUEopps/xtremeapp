import 'package:extreme_app/models/user_model.dart';

class AuthResponse {
  final bool success;
  final String? error;
  final User? user;

  AuthResponse({
    required this.success,
    this.error,
    this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      success: json['success'] ?? false,
      error: json['error'],
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }
}