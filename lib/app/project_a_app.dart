import 'package:flutter/material.dart';
import 'package:project_a/app/auth_gate.dart';
import 'package:project_a/features/auth/view/login_screen.dart';
import 'package:project_a/features/blog/view/blog_list_screen.dart';

class ProjectAApp extends StatelessWidget {
  const ProjectAApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Project A',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const AuthGate(
        authenticatedBuilder: _authenticatedBuilder,
        unauthenticatedBuilder: _unauthenticatedBuilder,
      ),
    );
  }
}

Widget _authenticatedBuilder(BuildContext context) {
  return const BlogListScreen();
}

Widget _unauthenticatedBuilder(BuildContext context) {
  return const LoginScreen();
}
