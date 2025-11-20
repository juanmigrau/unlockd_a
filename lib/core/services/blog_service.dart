import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:project_a/core/models/blog_post.dart';
import 'package:project_a/core/services/api_config.dart';

/// Contract to fetch blog posts with an auth token.
abstract class BlogService {
  Future<List<BlogPost>> fetchPosts({required String token});
}

class MockBlogService implements BlogService {
  static const _validToken = 'mocked-jwt-token';

  @override
  Future<List<BlogPost>> fetchPosts({required String token}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    // Simulate error when using error token
    if (token == 'error-token') {
      throw BlogServiceException(
        'Unable to load posts. Please try again later.',
      );
    }

    if (token != _validToken) {
      throw BlogServiceException('Unauthorized');
    }

    return BlogPostSamples.fakeResponse
        .map((json) => BlogPost.fromJson(json))
        .toList(growable: false);
  }
}

class BlogServiceException implements Exception {
  BlogServiceException(this.message);
  final String message;

  @override
  String toString() => 'BlogServiceException: $message';
}

class RemoteBlogService implements BlogService {
  RemoteBlogService({
    required http.Client client,
    this.baseUrl = apiBaseUrl,
    this.timeout = apiTimeout,
  }) : _client = client;

  final http.Client _client;
  final String baseUrl;
  final Duration timeout;

  Uri _endpoint(String path) => Uri.parse('$baseUrl$path');

  @override
  Future<List<BlogPost>> fetchPosts({required String token}) async {
    final response = await _client
        .get(
          _endpoint('/blog/posts'),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(timeout);

    if (response.statusCode == 200) {
      final payload = jsonDecode(response.body) as List<dynamic>;
      return payload
          .map((item) => BlogPost.fromJson(item as Map<String, dynamic>))
          .toList(growable: false);
    }

    if (response.statusCode == 401) {
      throw BlogServiceException('Unauthorized');
    }

    throw BlogServiceException('Failed to load posts (${response.statusCode})');
  }
}
