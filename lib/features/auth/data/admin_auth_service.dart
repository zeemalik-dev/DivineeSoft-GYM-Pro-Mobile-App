import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:divineesoft_gym_pro_app/core/constants/app_config.dart';
import 'package:http/http.dart' as http;

class AdminAuthException implements Exception {
  final int? statusCode;
  final String message;

  const AdminAuthException({this.statusCode, required this.message});

  @override
  String toString() => message;
}

class AdminAuthService {
  final String loginUrl;
  final Duration timeout;

  const AdminAuthService({
    this.loginUrl = AppConfig.adminAuthLoginUrl,
    this.timeout = const Duration(seconds: 15),
  });

  Future<String> login({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse(loginUrl);
    final client = http.Client();
    // debugger();
    try {
      log({'email': email.trim(), 'password': password}.toString());
      final response = await client
          .post(
            uri,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'email': email.trim(), 'password': password}),
          )
          .timeout(timeout);
      log(response.body);
      final decoded = _tryDecodeMap(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final token = _extractToken(decoded);
        if (token != null && token.isNotEmpty) {
          return token;
        }
        throw const AdminAuthException(
          message: 'Login succeeded but no access token was returned.',
        );
      }

      final serverMessage =
          decoded['message'] as String? ?? decoded['error'] as String?;

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw AdminAuthException(
          statusCode: response.statusCode,
          message: serverMessage ?? 'Invalid email or password.',
        );
      }

      if (response.statusCode == 400) {
        throw AdminAuthException(
          statusCode: 400,
          message: serverMessage ?? 'Please enter a valid email and password.',
        );
      }

      if (response.statusCode == 429) {
        throw AdminAuthException(
          statusCode: 429,
          message:
              serverMessage ??
              'Too many login attempts. Please wait and retry.',
        );
      }

      throw AdminAuthException(
        statusCode: response.statusCode,
        message:
            serverMessage ??
            'Sign in failed (${response.statusCode}). Please try again.',
      );
    } on TimeoutException {
      // debugger();
      throw const AdminAuthException(
        message: 'Connection timed out. Please check your internet connection.',
      );
    } on http.ClientException catch (e) {
      // debugger();
      throw AdminAuthException(message: 'Network error: ${e.message}');
    } finally {
      // debugger();
      client.close();
    }
  }

  String? _extractToken(Map<String, dynamic> map) {
    final direct =
        map['token'] ?? map['accessToken'] ?? map['access_token'] ?? map['jwt'];
    if (direct is String && direct.isNotEmpty) return direct;

    final data = map['data'];
    if (data is Map<String, dynamic>) {
      final nested =
          data['token'] ?? data['accessToken'] ?? data['access_token'];
      if (nested is String && nested.isNotEmpty) return nested;
    }
    return null;
  }

  Map<String, dynamic> _tryDecodeMap(String raw) {
    if (raw.trim().isEmpty) return const <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // Ignore malformed JSON from error pages.
    }
    return const <String, dynamic>{};
  }
}
