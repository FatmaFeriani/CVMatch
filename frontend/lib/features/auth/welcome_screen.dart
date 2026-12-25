import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'auth_widgets.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AuthScaffold(
      title: 'WELCOME TO\nCVMATCH',
      headerFraction: 0.52,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Check how well your CV fits any job offer.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 32),
          AuthOutlineButton(
            label: 'SIGN IN',
            onPressed: () => context.go('/login'),
          ),
          const SizedBox(height: 16),
          AuthPrimaryButton(
            label: 'SIGN UP',
            onPressed: () => context.go('/register'),
          ),
        ],
      ),
    );
  }
}
