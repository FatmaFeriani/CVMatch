import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/api.dart';
import '../../data/cv_upload.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../auth/auth_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _alerts = true;

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'You will need to sign in again to see your analyses.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Log out',
              style: TextStyle(color: AppTheme.coral),
            ),
          ),
        ],
      ),
    );
    if (ok == true) ref.read(authProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final auth = ref.watch(authProvider);
    final history =
        ref.watch(historyProvider).asData?.value ?? const <HistoryEntry>[];
    final cvs = ref.watch(cvListProvider).asData?.value ?? const <CvFile>[];
    final dark = Theme.of(context).brightness == Brightness.dark;

    final name = (auth.name ?? 'User').trim();
    final display = name.isEmpty
        ? 'User'
        : name[0].toUpperCase() + name.substring(1);
    final scored = history.where((h) => h.score != null).toList();
    final best = scored.fold<double>(0, (a, e) => e.score! > a ? e.score! : a);
    final apps = history.where((h) => h.isApplication).length;

    Widget headerStat(String v, String l) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(
              v,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              l,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );

    Widget settingRow(
      IconData icon,
      String label,
      Widget trailing, {
      VoidCallback? onTap,
    }) {
      return InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: cs.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              trailing,
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(36),
            ),
            child: Container(
              decoration: const BoxDecoration(gradient: AppTheme.brandGradient),
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.of(context).padding.top + 22,
                20,
                24,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Positioned(
                    right: -60,
                    top: -50,
                    child: Bubble(190, 0.12),
                  ),
                  Column(
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: Text(
                          display[0],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        display,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        auth.email ?? '',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          headerStat('${history.length}', 'Analyses'),
                          const SizedBox(width: 10),
                          headerStat('$apps', 'Applications'),
                          const SizedBox(width: 10),
                          headerStat('${best.round()}%', 'Best score'),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SectionTitle(
            'My CVs',
            action: 'Upload',
            onAction: () async {
              final messenger = ScaffoldMessenger.of(context);
              try {
                final cv = await pickAndUploadCv(
                  ref,
                  onPicked: () => messenger.showSnackBar(
                    const SnackBar(content: Text('Reading your CV…')),
                  ),
                );
                if (cv != null) {
                  messenger.showSnackBar(
                    SnackBar(content: Text('${cv.name} uploaded.')),
                  );
                }
              } on ApiException catch (e) {
                messenger.showSnackBar(SnackBar(content: Text(e.message)));
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SoftCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < cvs.length; i++) ...[
                    settingRow(
                      Icons.picture_as_pdf_rounded,
                      cvs[i].name,
                      i == 0
                          ? const Pill('Default', color: AppTheme.mint)
                          : Text(
                              cvs[i].size,
                              style: TextStyle(
                                color: cs.onSurfaceVariant,
                                fontSize: 12.5,
                              ),
                            ),
                    ),
                    if (i != cvs.length - 1)
                      Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: cs.outlineVariant,
                      ),
                  ],
                ],
              ),
            ),
          ),

          const SectionTitle('Preferences'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SoftCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  settingRow(
                    Icons.dark_mode_rounded,
                    'Dark mode',
                    Switch(
                      value: dark,
                      onChanged: (v) => ref
                          .read(themeModeProvider.notifier)
                          .set(v ? ThemeMode.dark : ThemeMode.light),
                    ),
                  ),
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: cs.outlineVariant,
                  ),
                  settingRow(
                    Icons.notifications_active_rounded,
                    'Match alerts',
                    Switch(
                      value: _alerts,
                      onChanged: (v) => setState(() => _alerts = v),
                    ),
                  ),
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: cs.outlineVariant,
                  ),
                  settingRow(
                    Icons.language_rounded,
                    'Language',
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'English',
                          style: TextStyle(color: cs.onSurfaceVariant),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: cs.onSurfaceVariant,
                        ),
                      ],
                    ),
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('More languages are coming soon.'),
                      ),
                    ),
                  ),
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: cs.outlineVariant,
                  ),
                  settingRow(
                    Icons.info_outline_rounded,
                    'About CVMatch',
                    Icon(
                      Icons.chevron_right_rounded,
                      color: cs.onSurfaceVariant,
                    ),
                    onTap: () => showAboutDialog(
                      context: context,
                      applicationName: 'CVMatch',
                      applicationVersion: '1.0.0 (prototype)',
                      children: const [
                        Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: Text(
                            'Match your CV with any job offer, see your gaps and get a learning plan.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: AppTheme.coral,
                side: const BorderSide(color: AppTheme.coral),
                shape: const StadiumBorder(),
              ),
              onPressed: _confirmLogout,
              icon: const Icon(Icons.logout_rounded),
              label: const Text(
                'Log out',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
