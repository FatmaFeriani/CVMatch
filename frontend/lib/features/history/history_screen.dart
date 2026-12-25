import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

/// Opens the right screen for a history entry.
void openEntry(BuildContext context, WidgetRef ref, HistoryEntry e) {
  if (e.isApplication) {
    context.push('/applications/${e.id}');
    return;
  }
  if (e.match != null) {
    ref.read(currentMatchProvider.notifier).set(e.match);
    context.push('/match/result');
  }
}

class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.entry, required this.onTap});
  final HistoryEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final s = entry.status;
    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          entry.score != null
              ? ScoreRing(score: entry.score!, size: 54)
              : SizedBox(
                  width: 54,
                  height: 54,
                  child: Center(
                    child: SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: cs.primary,
                      ),
                    ),
                  ),
                ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${entry.company} · ${timeAgo(entry.date)}',
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: [
                    entry.isApplication
                        ? const Pill(
                            'Application',
                            color: AppTheme.violet,
                            icon: Icons.send_rounded,
                          )
                        : const Pill(
                            'Quick match',
                            color: AppTheme.gradientBottom,
                            icon: Icons.bolt_rounded,
                          ),
                    if (s != null) Pill(s.label, color: s.color),
                  ],
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
        ],
      ),
    );
  }
}

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  int _filter = 0; // 0 all, 1 quick, 2 applications

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final async = ref.watch(historyProvider);
    final all = async.asData?.value ?? const <HistoryEntry>[];
    final items = all.where((e) {
      if (_filter == 1) return !e.isApplication;
      if (_filter == 2) return e.isApplication;
      return true;
    }).toList();
    const labels = ['All', 'Quick matches', 'Applications'];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text(
                'Your activity',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                '${all.length} analyses so far',
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: labels.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final sel = i == _filter;
                  return GestureDetector(
                    onTap: () => setState(() => _filter = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: sel ? AppTheme.brandGradient : null,
                        color: sel ? null : cs.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: sel
                            ? null
                            : Border.all(
                                color: cs.outlineVariant.withValues(alpha: 0.6),
                              ),
                      ),
                      child: Text(
                        labels[i],
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: sel ? Colors.white : cs.onSurface,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(historyProvider.future),
                child: items.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.only(top: 80),
                        children: [
                          Icon(
                            Icons.inbox_rounded,
                            size: 56,
                            color: cs.outline,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Nothing here yet',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            async.hasError
                                ? '${async.error}'
                                : 'Run a quick match to get started.',
                            style: TextStyle(color: cs.onSurfaceVariant),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => Reveal(
                          delay: (i > 8 ? 8 : i) * 60,
                          child: HistoryTile(
                            entry: items[i],
                            onTap: () => openEntry(context, ref, items[i]),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
