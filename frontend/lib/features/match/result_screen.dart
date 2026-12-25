import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(currentMatchProvider);
    final cs = Theme.of(context).colorScheme;

    if (m == null) {
      return Scaffold(
        body: Center(
          child: FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(160, 48)),
            onPressed: () => context.go('/home'),
            child: const Text('Back home'),
          ),
        ),
      );
    }

    final matched = [...m.matched]
      ..sort((a, b) => (b.similarity ?? 0).compareTo(a.similarity ?? 0));
    final hasRecs = m.recommendations.isNotEmpty;

    Widget miniStat(String value, String label, Color color) => Expanded(
      child: SoftCard(
        radius: 20,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(shape: const StadiumBorder()),
            onPressed: () => hasRecs
                ? context.push('/match/recommendations')
                : context.go('/home'),
            icon: Icon(
              hasRecs ? Icons.rocket_launch_rounded : Icons.home_rounded,
            ),
            label: Text(
              hasRecs
                  ? 'Get my learning plan (${m.recommendations.length})'
                  : 'Back to home',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // ----- Hero -----
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(40),
            ),
            child: Container(
              decoration: BoxDecoration(gradient: AppTheme.heroFor(m.score)),
              padding: EdgeInsets.fromLTRB(
                16,
                MediaQuery.of(context).padding.top + 6,
                16,
                30,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Positioned(
                    right: -80,
                    top: -20,
                    child: Bubble(220, 0.12),
                  ),
                  const Positioned(
                    left: -70,
                    bottom: 40,
                    child: Bubble(160, 0.08),
                  ),
                  Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => context.canPop()
                                ? context.pop()
                                : context.go('/home'),
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () => ScaffoldMessenger.of(context)
                                .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Sharing will be available soon.',
                                    ),
                                  ),
                                ),
                            icon: const Icon(
                              Icons.ios_share_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ScoreRing(
                        score: m.score,
                        size: 200,
                        stroke: 16,
                        color: Colors.white,
                        trackColor: Colors.white.withValues(alpha: 0.25),
                        textColor: Colors.white,
                        caption: 'MATCH SCORE',
                        duration: const Duration(milliseconds: 1800),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              m.score >= 65
                                  ? Icons.verified_rounded
                                  : Icons.trending_up_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              m.verdict,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        m.offerTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${m.company} · ${m.cvName}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          m.summary,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // ----- Quick stats -----
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Reveal(
              child: Row(
                children: [
                  miniStat('${m.matched.length}', 'Matched', AppTheme.mint),
                  const SizedBox(width: 10),
                  miniStat('${m.missing.length}', 'Missing', AppTheme.coral),
                  const SizedBox(width: 10),
                  miniStat(
                    '${(m.coverage * 100).round()}%',
                    'Coverage',
                    AppTheme.gradientBottom,
                  ),
                ],
              ),
            ),
          ),

          // ----- Radar -----
          if (m.categories.length >= 3) ...[
            const SectionTitle('Coverage by area'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Reveal(
                delay: 100,
                child: SoftCard(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: SizedBox(
                    height: 260,
                    width: double.infinity,
                    child: RadarChart(
                      values: m.categories,
                      color: AppTheme.gradientBottom,
                    ),
                  ),
                ),
              ),
            ),
          ],

          // ----- Matched skills -----
          SectionTitle('Skills we found (${matched.length})'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Reveal(
              delay: 150,
              child: SoftCard(
                child: Column(
                  children: [
                    for (var i = 0; i < matched.length; i++) ...[
                      _SkillRow(match: matched[i]),
                      if (i != matched.length - 1) const SizedBox(height: 16),
                    ],
                    if (matched.isEmpty)
                      const Text('No matching skills were found.'),
                  ],
                ),
              ),
            ),
          ),

          // ----- Missing skills -----
          SectionTitle('Missing skills (${m.missing.length})'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Reveal(
              delay: 200,
              child: SoftCard(
                child: m.missing.isEmpty
                    ? Row(
                        children: [
                          const Icon(
                            Icons.celebration_rounded,
                            color: AppTheme.mint,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Nothing is missing. Great CV!',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      )
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final s in m.missing)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppTheme.coral.withValues(alpha: 0.6),
                                ),
                                color: AppTheme.coral.withValues(alpha: 0.08),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.add_circle_outline_rounded,
                                    size: 16,
                                    color: AppTheme.coral,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    s,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
              ),
            ),
          ),

          if (hasRecs) ...[
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SoftCard(
                gradient: AppTheme.violetGradient,
                onTap: () => context.push('/match/recommendations'),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.rocket_launch_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Close the gaps',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'A step-by-step plan with courses and projects.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SkillRow extends StatelessWidget {
  const _SkillRow({required this.match});
  final SkillMatch match;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = match.levelOk ? AppTheme.mint : AppTheme.amber;
    final partial = match.matchedAs != match.skill;
    return Column(
      children: [
        Row(
          children: [
            Icon(
              match.levelOk
                  ? Icons.check_circle_rounded
                  : Icons.timelapse_rounded,
              color: color,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    match.skill,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  if (partial)
                    Text(
                      'Closest in your CV: ${match.matchedAs}',
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            if (match.similarity != null)
              Text(
                '${(match.similarity! * 100).round()}%',
                style: TextStyle(color: color, fontWeight: FontWeight.w800),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (match.similarity != null)
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: match.similarity!),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: v,
                minHeight: 7,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
              ),
            ),
          ),
      ],
    );
  }
}
