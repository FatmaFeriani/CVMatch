import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

class OfferDetailScreen extends ConsumerWidget {
  const OfferDetailScreen({super.key, required this.id});
  final String id;

  Future<void> _apply(BuildContext context, WidgetRef ref, JobOffer o) async {
    final cv = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ApplySheet(offer: o),
    );
    if (cv == null || !context.mounted) return;
    final appId = ref.read(historyProvider.notifier).apply(o, cv);
    context.push('/applications/$appId');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final offers = ref.watch(offersProvider);
    final o = offers.firstWhere((x) => x.id == id, orElse: () => offers.first);
    final m = matchForOffer(o, 'CV');
    final found = m.matched.map((e) => e.skill).toSet();

    return Scaffold(
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(shape: const StadiumBorder()),
            onPressed: () => _apply(context, ref, o),
            icon: const Icon(Icons.send_rounded),
            label: const Text('Apply with my CV',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
            child: Container(
              decoration: const BoxDecoration(gradient: AppTheme.nightGradient),
              padding: EdgeInsets.fromLTRB(
                  16, MediaQuery.of(context).padding.top + 6, 16, 28),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Positioned(right: -70, top: -30, child: Bubble(200, 0.08)),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        onPressed: () =>
                            context.canPop() ? context.pop() : context.go('/offers'),
                        icon: const Icon(Icons.arrow_back_rounded,
                            color: Colors.white),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CompanyAvatar(o.company, size: 60),
                            const SizedBox(height: 16),
                            Text(o.title,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    height: 1.15)),
                            const SizedBox(height: 6),
                            Text('${o.company} · ${o.location}',
                                style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.8))),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                Pill(o.contract, color: AppTheme.violet, solid: true),
                                if (o.remote)
                                  const Pill('Remote',
                                      color: AppTheme.mint,
                                      icon: Icons.home_work_rounded,
                                      solid: true),
                                Pill('${o.daysAgo}d ago',
                                    color: Colors.white24, solid: true),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Reveal(
              child: SoftCard(
                child: Row(
                  children: [
                    ScoreRing(score: m.score, size: 84, caption: 'MATCH'),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.verdict,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 17)),
                          const SizedBox(height: 4),
                          Text(
                            '${found.length} of ${o.skills.length} required skills found in your CV.',
                            style: TextStyle(
                                color: cs.onSurfaceVariant, height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SectionTitle('About the role'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(o.description,
                style: TextStyle(color: cs.onSurfaceVariant, height: 1.5)),
          ),
          const SectionTitle('Required skills'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in o.skills)
                  Pill(
                    s,
                    color: found.contains(s) ? AppTheme.mint : AppTheme.coral,
                    icon: found.contains(s)
                        ? Icons.check_rounded
                        : Icons.close_rounded,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ApplySheet extends ConsumerStatefulWidget {
  const _ApplySheet({required this.offer});
  final JobOffer offer;

  @override
  ConsumerState<_ApplySheet> createState() => _ApplySheetState();
}

class _ApplySheetState extends ConsumerState<_ApplySheet> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final cvs = ref.watch(cvListProvider);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Apply to ${widget.offer.company}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('Choose the CV to send.',
              style: TextStyle(color: cs.onSurfaceVariant)),
          const SizedBox(height: 16),
          for (var i = 0; i < cvs.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GestureDetector(
                onTap: () => setState(() => _selected = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: _selected == i
                        ? cs.primary.withValues(alpha: 0.08)
                        : cs.surface,
                    border: Border.all(
                      color: _selected == i ? cs.primary : cs.outlineVariant,
                      width: _selected == i ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.picture_as_pdf_rounded,
                          color: AppTheme.coral),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(cvs[i].name,
                                style: const TextStyle(fontWeight: FontWeight.w800)),
                            Text(cvs[i].size,
                                style: TextStyle(
                                    color: cs.onSurfaceVariant, fontSize: 12)),
                          ],
                        ),
                      ),
                      Icon(
                        _selected == i
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: _selected == i ? cs.primary : cs.outline,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 6),
          const TextField(
            minLines: 2,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Message to the recruiter (optional)',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(shape: const StadiumBorder()),
            onPressed: () => Navigator.of(context).pop(cvs[_selected].name),
            child: const Text('Send application',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
