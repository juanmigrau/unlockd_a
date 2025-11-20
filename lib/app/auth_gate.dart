import 'package:flutter/material.dart';
import 'package:project_a/features/auth/providers/auth_notifier.dart';
import 'package:provider/provider.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.authenticatedBuilder,
    required this.unauthenticatedBuilder,
    this.loadingBuilder,
  });

  final WidgetBuilder authenticatedBuilder;
  final WidgetBuilder unauthenticatedBuilder;
  final WidgetBuilder? loadingBuilder;

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthNotifier>(
      builder: (context, auth, _) {
        if (auth.isLoading) {
          return loadingBuilder?.call(context) ??
              const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
        }

        if (auth.isAuthenticated) {
          return authenticatedBuilder(context);
        }

        return unauthenticatedBuilder(context);
      },
    );
  }
}
