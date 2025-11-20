import 'package:flutter/foundation.dart';
import 'package:project_a/core/services/auth_service.dart';
import 'package:project_a/core/storage/token_store.dart';

class AuthNotifier extends ChangeNotifier {
  AuthNotifier({
    required AuthService authService,
    required TokenStore tokenStore,
  })  : _authService = authService,
        _tokenStore = tokenStore;

  final AuthService _authService;
  final TokenStore _tokenStore;

  bool _isLoading = false;
  String? _errorMessage;
  String? _token;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _token != null;
  String? get token => _token;

  Future<void> bootstrap() async {
    _setLoading(true);
    try {
      _token = await _tokenStore.read();
      _errorMessage = null;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login(
      {required String username, required String password}) async {
    _setLoading(true);
    try {
      final result = await _authService.login(
        username: username,
        password: password,
      );
      _token = result;
      await _tokenStore.save(result);
      _errorMessage = null;
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Something went wrong';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    if (_token == null) {
      return;
    }

    _setLoading(true);
    try {
      await _authService.logout(token: _token!);
    } catch (_) {
      // ignore mock logout errors
    } finally {
      _token = null;
      await _tokenStore.clear();
      _errorMessage = null;
      _setLoading(false);
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    if (_isLoading == value) return;
    _isLoading = value;
    notifyListeners();
  }
}
