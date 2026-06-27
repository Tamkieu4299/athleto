import 'package:flutter/material.dart';

import '../features/auth/auth_page.dart';

Future<void> showLoginRequiredDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Sign in required'),
      content: const Text('You need to sign in or create an account to use this feature.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Close'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(ctx).pop();
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AuthPage()),
            );
          },
          child: const Text('Sign in'),
        ),
      ],
    ),
  );
}
