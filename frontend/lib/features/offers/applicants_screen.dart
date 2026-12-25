import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/api.dart';
import '../../data/models.dart';

final _applicantsProvider = FutureProvider.autoDispose
    .family<List<Applicant>, String>(
      (ref, offerId) => ref.watch(apiProvider).applicants(offerId),
    );

/// Recruiter view: who applied to one of my offers.
class ApplicantsScreen extends ConsumerWidget {
  const ApplicantsScreen({super.key, required this.offerId});
  final String offerId;

  Future<void> _decide(
    BuildContext context,
    WidgetRef ref,
    Applicant a,
    String status,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(apiProvider).setStatus(a.id, status);
      ref.invalidate(_applicantsProvider(offerId));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final async = ref.watch(_applicantsProvider(offerId));
    final list = async.asData?.value ?? const <Applicant>[];

    return Scaffold(
      appBar: AppBar(title: const Text('Applicants')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(_applicantsProvider(offerId).future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            if (async.hasError) Text('${async.error}'),
            if (async.isLoading && list.isEmpty)
              const Center(child: CircularProgressIndicator()),
            if (async.hasValue && list.isEmpty)
              const Center(child: Text('No applications yet.')),
            for (final a in list) ...[
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ScoreRing(score: a.score, size: 54),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                '${a.email} · ${a.cvName}',
                                style: TextStyle(
                                  color: cs.onSurfaceVariant,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Pill(a.status.label, color: a.status.color),
                      ],
                    ),
                    if (a.detail.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        '${a.matchedCount} of ${a.detail.length} required skills matched',
                        style: TextStyle(
                          color: cs.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final skill in a.detail.take(8))
                            Pill(
                              skill.skill,
                              color: skill.isMatched
                                  ? AppTheme.good
                                  : AppTheme.bad,
                              icon: skill.isMatched
                                  ? Icons.check_rounded
                                  : Icons.close_rounded,
                            ),
                        ],
                      ),
                    ],
                    if (a.missing.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text('Missing: ${a.missing.join(', ')}'),
                    ],
                    if (a.message.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        '“${a.message}”',
                        style: TextStyle(color: cs.onSurfaceVariant),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => _decide(context, ref, a, 'rejected'),
                          child: const Text(
                            'Reject',
                            style: TextStyle(color: AppTheme.coral),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              _decide(context, ref, a, 'shortlisted'),
                          child: const Text('Shortlist'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
