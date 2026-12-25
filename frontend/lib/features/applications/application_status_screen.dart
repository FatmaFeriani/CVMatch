import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

class ApplicationStatusScreen extends ConsumerWidget {
  const ApplicationStatusScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final async = ref.watch(historyProvider);
    final list = (async.asData?.value ?? const <HistoryEntry>[])
        .where((e) => e.id == id)
        .toList();
    if (list.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: async.isLoading
              ? const CircularProgressIndicator()
              : const Text('Application not found.'),
        ),
      );
    }
    final e = list.first;
    final status = e.status ?? ApplicationStatus.submitted;

    // How many steps are finished, and which one is currently in progress.
    int done;
    int active;
    switch (status) {
      case ApplicationStatus.submitted:
        done = 1;
        active = 1;
        break;
      case ApplicationStatus.analyzing:
        done = 1;
        active = 1;
        break;
      case ApplicationStatus.underReview:
        done = 3;
        active = 3;
        break;
      case ApplicationStatus.shortlisted:
        done = 4;
        active = -1;
        break;
      case ApplicationStatus.rejected:
        done = 3;
        active = -1;
        break;
    }
    final rejected = status == ApplicationStatus.rejected;
    final steps = <List<String>>[
      ['Application sent', 'Your CV reached ${e.company}.'],
      [
        'CV analysis',
        status == ApplicationStatus.submitted
            ? 'In the queue…'
            : (done > 1
                  ? 'Skills extracted and compared.'
                  : 'Extracting skills and comparing…'),
      ],
      [
        'Result ready',
        e.score != null ? 'Your match score is available.' : 'Almost there…',
      ],
      [
        'Recruiter review',
        rejected
            ? 'The recruiter chose other profiles this time.'
            : (status == ApplicationStatus.shortlisted
                  ? 'You are shortlisted. Expect a call soon!'
                  : 'Waiting for the recruiter.'),
      ],
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Application'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/history'),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(historyProvider.future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Reveal(
              child: SoftCard(
                child: Row(
                  children: [
                    CompanyAvatar(e.company, size: 52),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            e.company,
                            style: TextStyle(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Pill(status.label, color: status.color),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            for (var i = 0; i < steps.length; i++)
              _StepTile(
                title: steps[i][0],
                subtitle: steps[i][1],
                state: i < done
                    ? (rejected && i == 3 ? _StepState.failed : _StepState.done)
                    : (i == active ? _StepState.active : _StepState.pending),
                isLast: i == steps.length - 1,
              ),
            if (rejected) _FailedFix(),
            if (e.score != null) ...[
              const SizedBox(height: 10),
              Reveal(
                child: SoftCard(
                  gradient: AppTheme.nightGradient,
                  child: Row(
                    children: [
                      ScoreRing(
                        score: e.score!,
                        size: 88,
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
                            const Text(
                              'Your match is in',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 10),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppTheme.ink,
                                minimumSize: const Size(0, 42),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                ),
                                shape: const StadiumBorder(),
                              ),
                              onPressed: () {
                                ref
                                    .read(currentMatchProvider.notifier)
                                    .set(e.match);
                                context.push('/match/result');
                              },
                              child: const Text(
                                'View detailed result',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FailedFix extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        'Tip: open your result and follow the learning plan, then apply again.',
        style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
      ),
    );
  }
}

enum _StepState { done, active, pending, failed }

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.title,
    required this.subtitle,
    required this.state,
    required this.isLast,
  });
  final String title;
  final String subtitle;
  final _StepState state;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget dot;
    switch (state) {
      case _StepState.done:
        dot = const Icon(
          Icons.check_circle_rounded,
          color: AppTheme.mint,
          size: 30,
        );
        break;
      case _StepState.failed:
        dot = const Icon(Icons.cancel_rounded, color: AppTheme.coral, size: 30);
        break;
      case _StepState.active:
        dot = SizedBox(
          width: 30,
          height: 30,
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: CircularProgressIndicator(strokeWidth: 3, color: cs.primary),
          ),
        );
        break;
      case _StepState.pending:
        dot = Icon(Icons.circle_outlined, color: cs.outline, size: 30);
        break;
    }
    final lineColor = state == _StepState.done
        ? AppTheme.mint
        : cs.outlineVariant.withValues(alpha: 0.7);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 36,
            child: Column(
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: KeyedSubtree(key: ValueKey(state), child: dot),
                ),
                if (!isLast)
                  Expanded(child: Container(width: 3, color: lineColor)),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 3, 0, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: state == _StepState.pending
                          ? cs.onSurfaceVariant
                          : cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: cs.onSurfaceVariant,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
