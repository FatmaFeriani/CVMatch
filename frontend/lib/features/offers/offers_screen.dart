import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../auth/auth_provider.dart';

class OfferCard extends ConsumerWidget {
  const OfferCard({super.key, required this.offer, required this.onTap});
  final JobOffer offer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final recruiter = ref.watch(authProvider).isRecruiter;
    final score = recruiter
        ? null
        : ref.watch(previewsProvider).asData?.value[offer.id]?.score;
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
                    Text(
                      offer.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${offer.company} · ${offer.location}',
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (score != null) ScoreRing(score: score, size: 54),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Pill(offer.contract, color: AppTheme.violet),
              if (offer.remote)
                const Pill(
                  'Remote',
                  color: AppTheme.mint,
                  icon: Icons.home_work_rounded,
                ),
              for (final s in offer.skills.take(3)) Pill(s, color: cs.outline),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Posted ${timeAgo(offer.createdAt).toLowerCase()}',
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
  static const _filters = [
    'All',
    'Internship',
    'Full-time',
    'Contract',
    'Freelance',
  ];
  String _query = '';
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final recruiter = ref.watch(authProvider).isRecruiter;
    final q = _query.trim().toLowerCase();
    final async = ref.watch(offersProvider);
    final scores = recruiter
        ? const <String, MatchData>{}
        : ref.watch(previewsProvider).asData?.value ??
              const <String, MatchData>{};
    final offers =
        (async.asData?.value ?? const <JobOffer>[]).where((o) {
          if (recruiter && !o.mine) return false;
          final okFilter = _filter == 'All' || o.contract == _filter;
          final okQuery =
              q.isEmpty ||
              o.title.toLowerCase().contains(q) ||
              o.company.toLowerCase().contains(q) ||
              o.skills.any((s) => s.toLowerCase().contains(q));
          return okFilter && okQuery;
        }).toList()..sort(
          (a, b) =>
              (scores[b.id]?.score ?? -1).compareTo(scores[a.id]?.score ?? -1),
        );

    return Scaffold(
      floatingActionButton: !recruiter
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push('/offers/new'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add job'),
            ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Text(
                recruiter ? 'Your job posts' : 'Find a role',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                recruiter
                    ? 'Manage your listings and review applicants'
                    : scores.isEmpty
                    ? 'Upload a CV to see your match with each role'
                    : 'Roles ranked by how well your CV fits',
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            ),
            if (!recruiter)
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
            if (!recruiter)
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
                          color: sel
                              ? cs.primary.withValues(alpha: 0.1)
                              : cs.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: sel
                                ? cs.primary.withValues(alpha: 0.35)
                                : cs.outlineVariant,
                          ),
                        ),
                        child: Text(
                          _filters[i],
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: sel ? cs.primary : cs.onSurface,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),
            Expanded(
              child: async.hasError
                  ? Center(
                      child: TextButton.icon(
                        onPressed: () => ref.invalidate(offersProvider),
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text('${async.error}\nTap to retry'),
                      ),
                    )
                  : async.isLoading && offers.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : offers.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 56,
                            color: cs.outline,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            recruiter ? 'No jobs posted yet' : 'No jobs found',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            recruiter
                                ? 'Post a role to start receiving applications.'
                                : 'Try another keyword or filter.',
                            style: TextStyle(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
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
