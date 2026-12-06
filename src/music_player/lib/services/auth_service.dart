import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/app_user.dart';
import 'upload_service.dart';

class AuthResult {
  const AuthResult({
    required this.message,
    this.user,
    this.activationUrl,
    this.resetUrl,
  });

  final String message;
  final AppUser? user;
  final String? activationUrl;
  final String? resetUrl;
}

class AuthService {
  static Future<AuthResult> register({
    required String firstName,
    required String surname,
    required String email,
    required String username,
    required String password,
    required String role,
  }) async {
    final response = await http.post(
      Uri.parse('$backendBaseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'first_name': firstName,
        'surname': surname,
        'email': email,
        'username': username,
        'password': password,
        'role': role,
      }),
    );
    final data = _decode(response);
    if (response.statusCode >= 400) {
      throw Exception(data['error'] ?? 'Registration failed');
    }
    return AuthResult(
      message: data['message'] as String,
      activationUrl: data['activation_url'] as String?,
      user: AppUser.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  static Future<AppUser> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$backendBaseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    final data = _decode(response);
    if (response.statusCode >= 400) {
      throw Exception(data['error'] ?? 'Invalid username or password');
    }
    return AppUser.fromJson(data['user'] as Map<String, dynamic>);
  }

  static Future<AuthResult> activate(String activationUrl) async {
    final response = await http.post(Uri.parse('$backendBaseUrl$activationUrl'));
    final data = _decode(response);
    if (response.statusCode >= 400) {
      throw Exception(data['error'] ?? 'Activation failed');
    }
    return AuthResult(
      message: data['message'] as String,
      user: AppUser.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  static Future<AuthResult> requestPasswordReset(String email) async {
    final response = await http.post(
      Uri.parse('$backendBaseUrl/password-reset'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );
    final data = _decode(response);
    return AuthResult(
      message: data['message'] as String,
      resetUrl: data['reset_url'] as String?,
    );
  }

  static Map<String, dynamic> _decode(http.Response response) {
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
