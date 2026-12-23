import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _next();
  }

  Future<void> _next() async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      Future<void>.delayed(const Duration(milliseconds: 1400)),
      ref.read(authProvider.notifier).restore(),
    ]);
    if (!mounted) return;
    final seen = prefs.getBool('onboarding_seen') ?? false;
    // The router redirects to /home if the user is already logged in.
    context.go(seen ? '/welcome' : '/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.description_outlined, size: 72, color: cs.onPrimary),
            const SizedBox(height: 16),
            Text(
              'CVMatch',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: cs.onPrimary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Know how well your CV fits the job',
              style: TextStyle(color: cs.onPrimary.withValues(alpha: 0.8)),
            ),
          ],
        ),
      ),
    );
  }
}
