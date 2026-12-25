import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_provider.dart';

class _Tab {
  const _Tab(this.path, this.icon, this.label);
  final String path;
  final IconData icon;
  final String label;
}

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.location, required this.child});
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final recruiter = ref.watch(authProvider).isRecruiter;
    final tabs = recruiter
        ? const [
            _Tab('/home', Icons.dashboard_outlined, 'Overview'),
            _Tab('/offers', Icons.work_outline, 'My jobs'),
            _Tab('/profile', Icons.person_outline, 'Profile'),
          ]
        : const [
            _Tab('/home', Icons.home_outlined, 'Home'),
            _Tab('/offers', Icons.work_outline, 'Jobs'),
            _Tab('/history', Icons.list_alt, 'Activity'),
            _Tab('/profile', Icons.person_outline, 'Profile'),
          ];

    Widget item(_Tab t) {
      final selected = location.startsWith(t.path);
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.go(t.path),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? cs.primary.withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                t.icon,
                size: 20,
                color: selected ? cs.primary : cs.onSurfaceVariant,
              ),
              if (selected) ...[
                const SizedBox(width: 6),
                Text(
                  t.label,
                  style: TextStyle(
                    color: cs.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: cs.surface,
            border: Border(top: BorderSide(color: cs.outlineVariant)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [for (final tab in tabs) item(tab)],
          ),
        ),
      ),
    );
  }
}
