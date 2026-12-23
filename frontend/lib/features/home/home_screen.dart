import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../auth/auth_provider.dart';
import '../history/history_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final auth = ref.watch(authProvider);
    final historyAsync = ref.watch(historyProvider);
    final history = historyAsync.asData?.value ?? const <HistoryEntry>[];
    final unread = ref.watch(unreadProvider);
    final scores = ref.watch(previewsProvider).asData?.value ?? const {};
    final offers = [...ref.watch(offersProvider).asData?.value ?? const <JobOffer>[]]
      ..sort((a, b) => (scores[b.id]?.score ?? -1).compareTo(scores[a.id]?.score ?? -1));

    final scored = history.where((h) => h.score != null).toList();
    final best = scored.fold<double>(0, (a, e) => e.score! > a ? e.score! : a);
    final avg = scored.isEmpty
        ? 0.0
        : scored.fold<double>(0, (a, e) => a + e.score!) / scored.length;
    final latest = history.where((h) => h.match != null).toList();

    final rawName = (auth.name ?? 'there').trim().split(' ').first;
    final first = rawName.isEmpty
        ? 'there'
        : rawName[0].toUpperCase() + rawName.substring(1);

    Widget stat(IconData icon, String value, String label, Color color) {
      return Expanded(
        child: SoftCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          radius: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // ----- Hero -----
          Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(36),
                ),
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: AppTheme.brandGradient,
                  ),
                  padding: EdgeInsets.fromLTRB(
                    22,
                    MediaQuery.of(context).padding.top + 14,
                    22,
                    72,
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Positioned(
                        right: -70,
                        top: -40,
                        child: Bubble(200, 0.12),
                      ),
                      const Positioned(
                        left: -60,
                        bottom: -50,
                        child: Bubble(140, 0.08),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.25,
                                ),
                                child: Text(
                                  first[0],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${_greeting()},',
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.85,
                                        ),
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      first,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  ref.invalidate(notificationsProvider);
                                  context.push('/notifications');
                                },
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.2,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.notifications_rounded,
                                        color: Colors.white,
                                      ),
                                    ),
                                    if (unread > 0)
                                      Positioned(
                                        right: -2,
                                        top: -2,
                                        child: Container(
                                          padding: const EdgeInsets.all(5),
                                          decoration: BoxDecoration(
                                            color: AppTheme.coral,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 1.5,
                                            ),
                                          ),
                                          child: Text(
                                            '$unread',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.mint.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: AppTheme.mint.withValues(alpha: 0.28),
                              ),
                            ),
                            child: const Text(
                              'YOUR NEXT MOVE STARTS HERE',
                              style: TextStyle(
                                color: AppTheme.mint,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Make your next\nmove a match.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              height: 1.12,
                              letterSpacing: -0.7,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            'See how your experience lines up with the role.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.76),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 22),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.mint,
                              foregroundColor: AppTheme.ink,
                              minimumSize: const Size(0, 50),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                              ),
                              shape: const StadiumBorder(),
                            ),
                            onPressed: () => context.push('/match/new'),
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text(
                              'Check my fit',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: -48,
                child: Row(
                  children: [
                    stat(
                      Icons.insights_rounded,
                      '${history.length}',
                      'Analyses',
                      AppTheme.gradientBottom,
                    ),
                    const SizedBox(width: 10),
                    stat(
                      Icons.emoji_events_rounded,
                      '${best.round()}%',
                      'Best score',
                      AppTheme.amber,
                    ),
                    const SizedBox(width: 10),
                    stat(
                      Icons.speed_rounded,
                      '${avg.round()}%',
                      'Average',
                      AppTheme.mint,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 62),

          if (historyAsync.hasError)
            TextButton.icon(
              onPressed: () {
                ref.invalidate(historyProvider);
                ref.invalidate(offersProvider);
                ref.invalidate(cvListProvider);
              },
              icon: const Icon(Icons.refresh_rounded),
              label: Text('${historyAsync.error} Tap to retry.'),
            ),

          // ----- Latest result -----
          if (latest.isNotEmpty) ...[
            const SectionTitle('Latest result'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Reveal(
                child: SoftCard(
                  gradient: AppTheme.nightGradient,
                  onTap: () {
                    ref
                        .read(currentMatchProvider.notifier)
                        .set(latest.first.match);
                    context.push('/match/result');
                  },
                  child: Row(
                    children: [
                      ScoreRing(
                        score: latest.first.score!,
                        size: 84,
                        color: Colors.white,
                        trackColor: Colors.white24,
                        textColor: Colors.white,
                        caption: 'MATCH',
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              latest.first.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              latest.first.company,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.75),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Text(
                                  'View details',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.95),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],

          // ----- Tips -----
          const SectionTitle('Boost your CV'),
          SizedBox(
            height: 138,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: const [
                _TipCard(
                  icon: Icons.key_rounded,
                  title: 'Mirror the keywords',
                  text: 'Reuse the exact skill names used in the offer.',
                  colors: [Color(0xFF8B6CFF), Color(0xFF4F46E5)],
                ),
                _TipCard(
                  icon: Icons.stacked_line_chart_rounded,
                  title: 'Show numbers',
                  text: 'Users, speed-ups, team size: impact beats duties.',
                  colors: [Color(0xFF16B981), Color(0xFF0B8FD1)],
                ),
                _TipCard(
                  icon: Icons.description_rounded,
                  title: 'Keep it to one page',
                  text: 'Recruiters scan for seconds. Make them count.',
                  colors: [Color(0xFFFFA24B), Color(0xFFFF6B6B)],
                ),
              ],
            ),
          ),

          // ----- Offers for you -----
          SectionTitle(
            'Offers for you',
            action: 'See all',
            onAction: () => context.go('/offers'),
          ),
          if (offers.isEmpty && !auth.isRecruiter)
            const Center(child: Text('No job offers yet.'))
          else if (offers.isEmpty)
            Center(
              child: TextButton.icon(
                onPressed: () => context.push('/offers/new'),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add your first job offer'),
              ),
            )
          else SizedBox(
            height: 176,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: offers.length > 5 ? 5 : offers.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final o = offers[i];
                return SizedBox(
                  width: 230,
                  child: SoftCard(
                    onTap: () => context.push('/offers/${o.id}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CompanyAvatar(o.company, size: 40),
                            const Spacer(),
                            if (scores[o.id] != null)
                              Pill(
                                '${scores[o.id]!.score.round()}% match',
                                color: AppTheme.scoreColor(scores[o.id]!.score.round()),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          o.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${o.company} · ${o.location}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontSize: 12.5,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          o.contract,
                          style: TextStyle(
                            color: cs.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // ----- Recent activity -----
          SectionTitle(
            'Recent activity',
            action: 'See all',
            onAction: () => context.go('/history'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                for (final e in history.take(3)) ...[
                  HistoryTile(
                    entry: e,
                    onTap: () => openEntry(context, ref, e),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({
    required this.icon,
    required this.title,
    required this.text,
    required this.colors,
  });
  final IconData icon;
  final String title;
  final String text;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 236,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const Spacer(),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}
