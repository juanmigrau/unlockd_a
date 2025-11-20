import 'package:flutter/material.dart';
import 'package:project_a/core/models/blog_post.dart';
import 'package:project_a/features/auth/providers/auth_notifier.dart';
import 'package:project_a/features/blog/providers/blog_notifier.dart';
import 'package:project_a/shared/widgets/app_error_view.dart';
import 'package:project_a/shared/widgets/app_loading_indicator.dart';
import 'package:provider/provider.dart';

class BlogListScreen extends StatefulWidget {
  const BlogListScreen({super.key});

  @override
  State<BlogListScreen> createState() => _BlogListScreenState();
}

class _BlogListScreenState extends State<BlogListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPosts());
  }

  Future<void> _loadPosts({bool forceRefresh = false}) async {
    final auth = context.read<AuthNotifier>();
    final token = auth.token;
    if (token == null) return;
    await context.read<BlogNotifier>().loadPosts(
      token: token,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blog posts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadPosts(forceRefresh: true),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _handleLogout(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Consumer<BlogNotifier>(
          builder: (context, blog, _) {
            if (blog.isLoading && blog.posts.isEmpty) {
              return const AppLoadingIndicator(message: 'Loading posts...');
            }

            if (blog.errorMessage != null && blog.posts.isEmpty) {
              return AppErrorView(
                message: blog.errorMessage!,
                onRetry: () => _loadPosts(forceRefresh: true),
              );
            }

            return RefreshIndicator(
              onRefresh: () => _loadPosts(forceRefresh: true),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: blog.posts.length,
                itemBuilder: (context, index) {
                  final post = blog.posts[index];
                  return _BlogCard(post: post);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    final authNotifier = context.read<AuthNotifier>();
    final blogNotifier = context.read<BlogNotifier>();

    await authNotifier.logout();
    blogNotifier.clear();
  }
}

class _BlogCard extends StatelessWidget {
  const _BlogCard({required this.post});

  final BlogPost post;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(post.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(post.description),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  post.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, _, __) => Container(
                    color: Colors.grey.shade300,
                    alignment: Alignment.center,
                    child: const Icon(Icons.image_not_supported),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
