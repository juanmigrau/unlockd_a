import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:project_a/core/services/auth_service.dart';
import 'package:project_a/core/services/blog_service.dart';
import 'package:project_a/core/storage/token_store.dart';
import 'package:project_a/features/auth/providers/auth_notifier.dart';
import 'package:project_a/features/blog/providers/blog_notifier.dart';
import 'package:provider/provider.dart';

const bool useMockServices = bool.fromEnvironment(
  'USE_MOCK_SERVICES',
  defaultValue: true,
);

class AppProviders extends StatelessWidget {
  const AppProviders({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<TokenStore>(create: (_) => TokenStore()),
        Provider<http.Client>(
          create: (_) => http.Client(),
          dispose: (_, client) => client.close(),
        ),
        Provider<AuthService>(
          create: (context) => useMockServices
              ? MockAuthService()
              : RemoteAuthService(client: context.read<http.Client>()),
        ),
        Provider<BlogService>(
          create: (context) => useMockServices
              ? MockBlogService()
              : RemoteBlogService(client: context.read<http.Client>()),
        ),
        ChangeNotifierProvider<AuthNotifier>(
          create: (context) => AuthNotifier(
            authService: context.read<AuthService>(),
            tokenStore: context.read<TokenStore>(),
          )..bootstrap(),
        ),
        ChangeNotifierProvider<BlogNotifier>(
          create: (context) => BlogNotifier(
            blogService: context.read<BlogService>(),
          ),
        ),
      ],
      child: child,
    );
  }
}
