// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:project_a/app/app_providers.dart';
import 'package:project_a/app/project_a_app.dart';

void main() {
  testWidgets('Shows login screen by default', (WidgetTester tester) async {
    await tester.pumpWidget(
      const AppProviders(child: ProjectAApp()),
    );

    await tester.pumpAndSettle();

    expect(find.text('Project A'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
