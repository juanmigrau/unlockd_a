import 'dart:async';

/// Minimal in-memory token store so we can later swap to secure storage easily.
class TokenStore {
  String? _token;

  Future<void> save(String token) async {
    _token = token;
  }

  Future<String?> read() async {
    return _token;
  }

  Future<void> clear() async {
    _token = null;
  }
}
