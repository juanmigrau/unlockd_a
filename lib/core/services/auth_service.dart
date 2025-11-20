import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:project_a/core/services/api_config.dart';

/// Abstraction so we can plug in the real API later without touching UI code.
abstract class AuthService {
  Future<String> login({required String username, required String password});

  Future<void> logout({required String token});
}

/// Simple mock that mimics latency and returns a fake JWT token.
/// Use username 'error' to simulate login failure.
/// Use username 'posterror' to simulate blog posts loading error.
class MockAuthService implements AuthService {
  static const _mockToken = 'mocked-jwt-token';
  static const _errorToken = 'error-token';

  @override
  Future<String> login({
    required String username,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    if (username.isEmpty || password.isEmpty) {
      throw AuthException('Username and password are required');
    }

    // Simulate login error when username is 'error'
    if (username.toLowerCase() == 'error') {
      throw AuthException('Invalid credentials. Please try again.');
    }

    // Return error token to trigger blog error
    if (username.toLowerCase() == 'posterror') {
      return _errorToken;
    }

    return _mockToken;
  }

  @override
  Future<void> logout({required String token}) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (token != _mockToken) {
      throw AuthException('Invalid token');
    }
  }
}

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => 'AuthException: $message';
}

class RemoteAuthService implements AuthService {
  RemoteAuthService({
    required http.Client client,
    this.baseUrl = apiBaseUrl,
    this.timeout = apiTimeout,
  }) : _client = client;

  final http.Client _client;
  final String baseUrl;
  final Duration timeout;

  Uri _endpoint(String path) => Uri.parse('$baseUrl$path');

  @override
  Future<String> login({
    required String username,
    required String password,
  }) async {
    final response = await _client
        .post(
          _endpoint('/login'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({'username': username, 'password': password}),
        )
        .timeout(timeout);

    if (response.statusCode == 200) {
      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final token = payload['token'] as String?;
      if (token == null || token.isEmpty) {
        throw AuthException('Token missing in response');
      }
      return token;
    }

    if (response.statusCode == 400) {
      throw AuthException('Invalid credentials');
    }

    throw AuthException('Login failed (${response.statusCode})');
  }

  @override
  Future<void> logout({required String token}) async {
    final response = await _client
        .post(_endpoint('/logout'), headers: {'Authorization': 'Bearer $token'})
        .timeout(timeout);

    if (response.statusCode == 200) {
      return;
    }

    if (response.statusCode == 401) {
      throw AuthException('Unauthorized');
    }

    throw AuthException('Logout failed (${response.statusCode})');
  }
}
