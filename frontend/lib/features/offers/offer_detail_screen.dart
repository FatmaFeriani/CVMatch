import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/api.dart';
import '../../data/cv_upload.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../auth/auth_provider.dart';

class OfferDetailScreen extends ConsumerWidget {
  const OfferDetailScreen({super.key, required this.id});
  final String id;

  Future<void> _apply(BuildContext context, WidgetRef ref, JobOffer o) async {
    final choice = await showModalBottomSheet<({String cvId, String message})>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ApplySheet(offer: o),
    );
    if (choice == null || !context.mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    );
    final navigator = Navigator.of(context, rootNavigator: true);
    try {
      final entry = await ref
          .read(apiProvider)
          .createMatch(
            cvId: choice.cvId,
            offerId: o.id,
            apply: true,
            message: choice.message,
          );
      ref.invalidate(historyProvider);
      await ref.read(historyProvider.future);
      ref.invalidate(notificationsProvider);
      navigator.pop();
      if (context.mounted) context.push('/applications/${entry.id}');
    } on ApiException catch (e) {
      navigator.pop();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final async = ref.watch(offersProvider);
    final list = (async.asData?.value ?? const <JobOffer>[]).where(
      (x) => x.id == id,
    );
    if (list.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: async.isLoading
              ? const CircularProgressIndicator()
              : const Text('Offer not found.'),
        ),
      );
    }
    final o = list.first;
    final isRecruiter = ref.watch(authProvider).isRecruiter;
    // Null until a CV has been uploaded and compared.
    final m = isRecruiter
        ? null
        : ref.watch(previewsProvider).asData?.value[o.id];
    final found = {
      for (final d in m?.matched ?? const <SkillMatch>[]) d.skill.toLowerCase(),
    };

    return Scaffold(
      bottomNavigationBar: isRecruiter && !o.mine
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: isRecruiter
                      ? () => context.push('/offers/${o.id}/applicants')
                      : () => _apply(context, ref, o),
                  icon: Icon(
                    isRecruiter ? Icons.people_outline : Icons.send_outlined,
                  ),
                  label: Text(
                    isRecruiter ? 'Review applicants' : 'Apply with my CV',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ),
              ),
            ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            decoration: BoxDecoration(
              color: cs.surface,
              border: Border(bottom: BorderSide(color: cs.outlineVariant)),
            ),
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.of(context).padding.top + 6,
              16,
              28,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/offers'),
                  icon: Icon(Icons.arrow_back_rounded, color: cs.onSurface),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CompanyAvatar(o.company, size: 60),
                      const SizedBox(height: 16),
                      Text(
                        o.title,
                        style: TextStyle(
                          color: cs.onSurface,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${o.company} · ${o.location}',
                        style: TextStyle(color: cs.onSurfaceVariant),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Pill(o.contract, color: cs.primary),
                          if (o.remote)
                            Pill(
                              'Remote',
                              color: cs.primary,
                              icon: Icons.home_work_rounded,
                              solid: true,
                            ),
                          Pill(timeAgo(o.createdAt), color: cs.outline),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (m != null)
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
                            Text(
                              m.verdict,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${m.matched.length} of ${m.detail.length} required skills found in your latest CV.',
                              style: TextStyle(
                                color: cs.onSurfaceVariant,
                                height: 1.35,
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
          const SectionTitle('About the role'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              o.description,
              style: TextStyle(color: cs.onSurfaceVariant, height: 1.5),
            ),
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
                    color: m == null
                        ? cs.outline
                        : found.contains(s.toLowerCase())
                        ? AppTheme.mint
                        : AppTheme.coral,
                    icon: m == null
                        ? null
                        : found.contains(s.toLowerCase())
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
  bool _uploading = false;
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _upload() async {
    try {
      await pickAndUploadCv(
        ref,
        onPicked: () => setState(() => _uploading = true),
      );
      if (mounted) setState(() => _selected = 0);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final cvs = ref.watch(cvListProvider).asData?.value ?? const <CvFile>[];
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Apply to ${widget.offer.company}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Choose the CV to send.',
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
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
                      const Icon(
                        Icons.picture_as_pdf_rounded,
                        color: AppTheme.coral,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cvs[i].name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              cvs[i].size,
                              style: TextStyle(
                                color: cs.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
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
          TextButton.icon(
            onPressed: _uploading ? null : _upload,
            icon: const Icon(Icons.upload_file_rounded),
            label: Text(_uploading ? 'Reading your CV…' : 'Upload a PDF'),
          ),
          TextField(
            controller: _message,
            minLines: 2,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Message to the recruiter (optional)',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(shape: const StadiumBorder()),
            onPressed: cvs.isEmpty || _uploading
                ? null
                : () => Navigator.of(context).pop((
                    cvId: cvs[_selected < cvs.length ? _selected : 0].id,
                    message: _message.text.trim(),
                  )),
            child: const Text(
              'Send application',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
