import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/api.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

Color _priorityColor(String p) => p == 'high'
    ? AppTheme.coral
    : p == 'medium'
    ? AppTheme.amber
    : AppTheme.gradientBottom;

IconData _actionIcon(String type) {
  switch (type) {
    case 'formation':
      return Icons.school_rounded;
    case 'pratique':
    case 'portfolio':
      return Icons.build_circle_rounded;
    case 'certification':
      return Icons.workspace_premium_rounded;
    default:
      return Icons.play_circle_rounded;
  }
}

class RecommendationsScreen extends ConsumerStatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  ConsumerState<RecommendationsScreen> createState() =>
      _RecommendationsScreenState();
}

class _RecommendationsScreenState extends ConsumerState<RecommendationsScreen> {
  final Set<String> _done = {};
  String? _matchId;

  @override
  void initState() {
    super.initState();
    _matchId = ref.read(currentMatchProvider)?.id;
    _load();
  }

  Future<void> _load() async {
    final id = _matchId;
    if (id == null || id.isEmpty) return;
    try {
      final saved = await ref.read(apiProvider).progress(id);
      if (mounted) setState(() => _done.addAll(saved));
    } on ApiException catch (e) {
      _showError(e);
    }
  }

  Future<void> _toggle(String key) async {
    final done = !_done.contains(key);
    setState(() => done ? _done.add(key) : _done.remove(key));
    final id = _matchId;
    if (id == null || id.isEmpty) return;
    try {
      await ref.read(apiProvider).setProgress(id, key, done);
    } on ApiException catch (e) {
      if (mounted) setState(() => done ? _done.remove(key) : _done.add(key));
      _showError(e);
    }
  }

  void _showError(ApiException e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(e.message)));
  }

  @override
  Widget build(BuildContext context) {
    final m = ref.watch(currentMatchProvider);
    final cs = Theme.of(context).colorScheme;
    if (m == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('No analysis yet.')),
      );
    }
    final recs = m.recommendations;
    final total = recs.fold<int>(0, (a, r) => a + r.actions.length);
    final progress = total == 0 ? 0.0 : _done.length / total;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your learning plan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Reveal(
            child: SoftCard(
              gradient: AppTheme.nightGradient,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Target: ${m.offerTitle}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${recs.length} skill${recs.length == 1 ? '' : 's'} to work on',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 500),
                      builder: (context, v, _) => LinearProgressIndicator(
                        value: v,
                        minHeight: 9,
                        color: AppTheme.mint,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_done.length} of $total steps done',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          for (var i = 0; i < recs.length; i++)
            Reveal(
              delay: 120 + (i > 6 ? 6 : i) * 80,
              child: _RecTile(
                rec: recs[i],
                isLast: i == recs.length - 1,
                done: _done,
                onToggle: _toggle,
              ),
            ),
          if (recs.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Column(
                children: [
                  const Icon(
                    Icons.celebration_rounded,
                    size: 56,
                    color: AppTheme.mint,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Nothing to improve!',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your CV covers this offer.',
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RecTile extends StatelessWidget {
  const _RecTile({
    required this.rec,
    required this.isLast,
    required this.done,
    required this.onToggle,
  });
  final Recommendation rec;
  final bool isLast;
  final Set<String> done;
  final void Function(String) onToggle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = _priorityColor(rec.priority);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.45),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: cs.outlineVariant.withValues(alpha: 0.7),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            rec.skill,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        Pill(
                          '${rec.priority[0].toUpperCase()}${rec.priority.substring(1)} priority',
                          color: color,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      rec.reason,
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        height: 1.4,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final a in rec.actions)
                      _ActionRow(
                        action: a,
                        checked: done.contains('${rec.skill}|${a.title}'),
                        onTap: () => onToggle('${rec.skill}|${a.title}'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.action,
    required this.checked,
    required this.onTap,
  });
  final RecAction action;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: checked ? AppTheme.mint : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: checked ? AppTheme.mint : cs.outline,
                  width: 2,
                ),
              ),
              child: checked
                  ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 16,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _actionIcon(action.type),
                size: 18,
                color: cs.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    action.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      decoration: checked ? TextDecoration.lineThrough : null,
                      color: checked ? cs.onSurfaceVariant : cs.onSurface,
                    ),
                  ),
                  Text(
                    [
                      action.platform,
                      action.duration,
                    ].where((s) => s.isNotEmpty).join(' · '),
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
