import 'dart:async';
import 'dart:convert';

import 'package:divineesoft_gym_pro_app/core/constants/app_config.dart';
import 'package:divineesoft_gym_pro_app/features/member_portal/data/member_portal_models.dart';
import 'package:http/http.dart' as http;

class MemberPortalApiException implements Exception {
  final int? statusCode;
  final String message;
  final bool isUnauthorized;

  const MemberPortalApiException({
    this.statusCode,
    required this.message,
    this.isUnauthorized = false,
  });

  @override
  String toString() => message;
}

class MemberPortalApiClient {
  final String baseUrl;
  final Duration timeout;

  const MemberPortalApiClient({
    this.baseUrl = AppConfig.memberPortalBaseUrl,
    this.timeout = const Duration(seconds: 15),
  });

  Future<MemberLoginResponse> login({
    required String branchCode,
    required String memberId,
  }) async {
    final json = await _request(
      method: 'POST',
      path: '/login',
      body: {'branchCode': branchCode.trim(), 'memberId': memberId.trim()},
    );
    return MemberLoginResponse.fromJson(json);
  }

  Future<(MemberGymInfo, MemberProfile)> getMe({required String token}) async {
    final json = await _request(method: 'GET', path: '/me', token: token);
    final gym = MemberGymInfo.fromJson(
      (json['gym'] as Map<String, dynamic>?) ?? const {},
    );
    final member = MemberProfile.fromJson(
      (json['member'] as Map<String, dynamic>?) ?? const {},
    );
    return (gym, member);
  }

  Future<MemberAttendanceResponse> getAttendance({
    required String token,
    String? month,
    int page = 1,
    int limit = 30,
  }) async {
    final query = <String, String>{
      'page': '$page',
      'limit': '$limit',
      if (month != null && month.trim().isNotEmpty) 'month': month.trim(),
    };
    final json = await _request(
      method: 'GET',
      path: '/attendance',
      token: token,
      queryParameters: query,
    );
    return MemberAttendanceResponse.fromJson(json);
  }

  Future<MemberPaymentsResponse> getPayments({
    required String token,
    int page = 1,
    int limit = 20,
  }) async {
    final json = await _request(
      method: 'GET',
      path: '/payments',
      token: token,
      queryParameters: {'page': '$page', 'limit': '$limit'},
    );
    return MemberPaymentsResponse.fromJson(json);
  }

  Future<Map<String, dynamic>> _request({
    required String method,
    required String path,
    String? token,
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    final uri = Uri.parse(
      '$baseUrl$path',
    ).replace(queryParameters: queryParameters);

    final headers = <String, String>{
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      if (body != null) 'Content-Type': 'application/json',
    };

    final client = http.Client();
    try {
      final http.Response response;
      if (method == 'POST') {
        response = await client
            .post(
              uri,
              headers: headers,
              body: body != null ? jsonEncode(body) : null,
            )
            .timeout(timeout);
      } else {
        response = await client.get(uri, headers: headers).timeout(timeout);
      }

      final decoded = _tryDecodeMap(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      final serverMessage =
          decoded['message'] as String? ?? decoded['error'] as String?;

      if (response.statusCode == 401) {
        throw MemberPortalApiException(
          statusCode: 401,
          isUnauthorized: true,
          message:
              serverMessage ??
              (path == '/login'
                  ? 'Invalid branch code or member ID.'
                  : 'Session expired. Please sign in again.'),
        );
      }

      if (response.statusCode == 429) {
        final retryAfter = response.headers['retry-after'];
        final suffix = retryAfter != null
            ? ' Try again in ${retryAfter}s.'
            : '';
        throw MemberPortalApiException(
          statusCode: 429,
          message:
              serverMessage ??
              'Too many login attempts. Please wait and try again.$suffix',
        );
      }

      if (response.statusCode == 400) {
        throw MemberPortalApiException(
          statusCode: 400,
          message:
              serverMessage ?? 'Please enter both Branch Code and Member ID.',
        );
      }

      throw MemberPortalApiException(
        statusCode: response.statusCode,
        message:
            serverMessage ??
            'Request failed (${response.statusCode}). Please try again.',
      );
    } on TimeoutException {
      throw const MemberPortalApiException(
        message: 'Connection timed out. Please check your internet connection.',
      );
    } on http.ClientException catch (e) {
      throw MemberPortalApiException(message: 'Network error: ${e.message}');
    } finally {
      client.close();
    }
  }

  Map<String, dynamic> _tryDecodeMap(String raw) {
    if (raw.trim().isEmpty) return const <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // Ignore malformed JSON from error pages and fall back to status code.
    }
    return const <String, dynamic>{};
  }
}
