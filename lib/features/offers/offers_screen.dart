import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

class OfferCard extends StatelessWidget {
  const OfferCard({super.key, required this.offer, required this.onTap});
  final JobOffer offer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final score = previewScore(offer);
    return SoftCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CompanyAvatar(offer.company),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(offer.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text('${offer.company} · ${offer.location}',
                        style: TextStyle(
                            color: cs.onSurfaceVariant, fontSize: 12.5)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ScoreRing(score: score.toDouble(), size: 54),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Pill(offer.contract, color: AppTheme.violet),
              if (offer.remote)
                const Pill('Remote',
                    color: AppTheme.mint, icon: Icons.home_work_rounded),
              for (final s in offer.skills.take(3)) Pill(s, color: cs.outline),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Posted ${offer.daysAgo == 1 ? '1 day' : '${offer.daysAgo} days'} ago',
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class OffersScreen extends ConsumerStatefulWidget {
  const OffersScreen({super.key});

  @override
  ConsumerState<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends ConsumerState<OffersScreen> {
  static const _filters = ['All', 'Internship', 'Full-time', 'Contract', 'Freelance'];
  String _query = '';
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final q = _query.trim().toLowerCase();
    final offers = ref.watch(offersProvider).where((o) {
      final okFilter = _filter == 'All' || o.contract == _filter;
      final okQuery = q.isEmpty ||
          o.title.toLowerCase().contains(q) ||
          o.company.toLowerCase().contains(q) ||
          o.skills.any((s) => s.toLowerCase().contains(q));
      return okFilter && okQuery;
    }).toList()
      ..sort((a, b) => previewScore(b).compareTo(previewScore(a)));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text('Find your next role',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('Ranked by how well your CV fits',
                  style: TextStyle(color: cs.onSurfaceVariant)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search title, company or skill',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final sel = _filters[i] == _filter;
                  return GestureDetector(
                    onTap: () => setState(() => _filter = _filters[i]),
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
                                color: cs.outlineVariant.withValues(alpha: 0.6)),
                      ),
                      child: Text(_filters[i],
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: sel ? Colors.white : cs.onSurface)),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: offers.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.search_off_rounded, size: 56, color: cs.outline),
                          const SizedBox(height: 12),
                          const Text('No offers found',
                              style: TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text('Try another keyword or filter.',
                              style: TextStyle(color: cs.onSurfaceVariant)),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: offers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => Reveal(
                        delay: (i > 6 ? 6 : i) * 70,
                        child: OfferCard(
                          offer: offers[i],
                          onTap: () => context.push('/offers/${offers[i].id}'),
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
