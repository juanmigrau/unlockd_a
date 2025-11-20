import 'package:flutter/material.dart';
import 'package:project_a/app/app_providers.dart';
import 'package:project_a/app/project_a_app.dart';

void main() {
  runApp(
    const AppProviders(
      child: ProjectAApp(),
    ),
  );
}
