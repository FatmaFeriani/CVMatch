import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets.dart';
import '../../data/cv_upload.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../auth/auth_provider.dart';
import '../history/history_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final recruiter = auth.isRecruiter;
    final cs = Theme.of(context).colorScheme;
    final jobsAsync = ref.watch(offersProvider);
    final historyAsync = ref.watch(historyProvider);
    final jobs = jobsAsync.asData?.value ?? const <JobOffer>[];
    final cvs = recruiter
        ? const <CvFile>[]
        : ref.watch(cvListProvider).asData?.value ?? const <CvFile>[];
    final history = historyAsync.asData?.value ?? const <HistoryEntry>[];
    final visibleJobs = recruiter
        ? jobs.where((j) => j.mine).toList()
        : jobs.toList();
    final scores = recruiter
        ? const <String, MatchData>{}
        : ref.watch(previewsProvider).asData?.value ??
              const <String, MatchData>{};
    visibleJobs.sort(
      (a, b) =>
          (scores[b.id]?.score ?? -1).compareTo(scores[a.id]?.score ?? -1),
    );

    Widget header() => Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recruiter ? 'Recruiter workspace' : 'Candidate workspace',
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  recruiter
                      ? 'Your hiring, in one place'
                      : 'Find a role that fits your CV',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {
              ref.invalidate(notificationsProvider);
              context.push('/notifications');
            },
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
    );

    Widget section(String title, {String? action, VoidCallback? onAction}) =>
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (action != null)
                TextButton(onPressed: onAction, child: Text(action)),
            ],
          ),
        );

    Widget metric(String value, String label) => Expanded(
      child: SoftCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          children: [
            header(),
            if (recruiter) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    metric('${visibleJobs.length}', 'Jobs posted'),
                    const SizedBox(width: 12),
                    metric(
                      '${visibleJobs.where((j) => j.remote).length}',
                      'Remote roles',
                    ),
                  ],
                ),
              ),
              section(
                'Your job posts',
                action: 'Manage jobs',
                onAction: () => context.go('/offers'),
              ),
              if (jobsAsync.isLoading && jobs.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (visibleJobs.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'No jobs posted yet',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Create a listing to start receiving applications.',
                          style: TextStyle(color: cs.onSurfaceVariant),
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: () => context.push('/offers/new'),
                          icon: const Icon(Icons.add),
                          label: const Text('Post a job'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...visibleJobs
                    .take(5)
                    .map(
                      (job) => Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                        child: SoftCard(
                          onTap: () => context.push('/offers/${job.id}'),
                          child: Row(
                            children: [
                              CompanyAvatar(job.company, size: 42),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      job.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${job.company} · ${job.location}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: cs.onSurfaceVariant,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'View applicants',
                                onPressed: () => context.push(
                                  '/offers/${job.id}/applicants',
                                ),
                                icon: const Icon(Icons.people_outline),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
              if (visibleJobs.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/offers/new'),
                    icon: const Icon(Icons.add),
                    label: const Text('Post another job'),
                  ),
                ),
            ] else ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SoftCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.description_outlined, color: cs.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cvs.isEmpty
                                  ? 'Start with your CV'
                                  : 'Your CV library',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              cvs.isEmpty
                                  ? 'Upload a PDF to compare your experience with open roles.'
                                  : '${cvs.length} CV${cvs.length == 1 ? '' : 's'} ready for job matching',
                              style: TextStyle(
                                color: cs.onSurfaceVariant,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: () async {
                                try {
                                  await pickAndUploadCv(ref);
                                } on Exception catch (e) {
                                  if (context.mounted)
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(e.toString())),
                                    );
                                }
                              },
                              icon: const Icon(Icons.upload_file_outlined),
                              label: Text(
                                cvs.isEmpty ? 'Upload CV' : 'Add another CV',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              section(
                'Recommended jobs',
                action: 'Browse jobs',
                onAction: () => context.go('/offers'),
              ),
              if (jobsAsync.isLoading && visibleJobs.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (visibleJobs.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'New job posts will appear here.',
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                )
              else
                ...visibleJobs
                    .take(5)
                    .map(
                      (job) => Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                        child: SoftCard(
                          onTap: () => context.push('/offers/${job.id}'),
                          child: Row(
                            children: [
                              CompanyAvatar(job.company, size: 42),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      job.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${job.company} · ${job.location}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: cs.onSurfaceVariant,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (scores[job.id] != null)
                                Text(
                                  '${scores[job.id]!.score.round()}%',
                                  style: TextStyle(
                                    color: cs.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
              finalApplicationsSection(context, history),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget finalApplicationsSection(
    BuildContext context,
    List<HistoryEntry> history,
  ) {
    final cs = Theme.of(context).colorScheme;
    final applications = history.where((h) => h.isApplication).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Your applications',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              TextButton(
                onPressed: () => context.go('/history'),
                child: const Text('View all'),
              ),
            ],
          ),
        ),
        if (applications.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Text(
              'When you apply to a job, its status will show here.',
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          )
        else
          ...applications
              .take(5)
              .map(
                (entry) => Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: HistoryTile(
                    entry: entry,
                    onTap: () => context.push('/applications/${entry.id}'),
                  ),
                ),
              ),
      ],
    );
  }
}
