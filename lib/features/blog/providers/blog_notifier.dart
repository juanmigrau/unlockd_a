import 'package:flutter/foundation.dart';
import 'package:project_a/core/models/blog_post.dart';
import 'package:project_a/core/services/blog_service.dart';

class BlogNotifier extends ChangeNotifier {
  BlogNotifier({required BlogService blogService}) : _blogService = blogService;

  final BlogService _blogService;

  bool _isLoading = false;
  String? _errorMessage;
  List<BlogPost> _posts = const [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<BlogPost> get posts => _posts;

  Future<void> loadPosts(
      {required String token, bool forceRefresh = false}) async {
    if (_posts.isNotEmpty && !forceRefresh) {
      return;
    }

    _setLoading(true);
    try {
      _posts = await _blogService.fetchPosts(token: token);
      _errorMessage = null;
    } on BlogServiceException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Unable to load posts';
    } finally {
      _setLoading(false);
    }
  }

  void clear() {
    if (_posts.isEmpty && _errorMessage == null) {
      return;
    }
    _posts = const [];
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    if (_isLoading == value) return;
    _isLoading = value;
    notifyListeners();
  }
}
