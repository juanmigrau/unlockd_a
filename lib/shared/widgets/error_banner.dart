import 'package:flutter/material.dart';

class ErrorBanner extends StatelessWidget {
  const ErrorBanner(
      {super.key, required this.message, required this.onDismissed});

  final String message;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      color: colorScheme.errorContainer,
      child: ListTile(
        title: Text(
          message,
          style: TextStyle(color: colorScheme.onErrorContainer),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.close),
          onPressed: onDismissed,
        ),
      ),
    );
  }
}
