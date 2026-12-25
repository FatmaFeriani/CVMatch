import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/api.dart';
import '../../data/cv_upload.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

class NewMatchScreen extends ConsumerStatefulWidget {
  const NewMatchScreen({super.key});

  @override
  ConsumerState<NewMatchScreen> createState() => _NewMatchScreenState();
}

class _NewMatchScreenState extends ConsumerState<NewMatchScreen> {
  final _page = PageController();
  final _title = TextEditingController();
  final _company = TextEditingController();
  final _text = TextEditingController();
  int _step = 0;
  bool _uploading = false;
  CvFile? _cv;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _page.dispose();
    _title.dispose();
    _company.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _uploadCv() async {
    try {
      final cv = await pickAndUploadCv(
        ref,
        onPicked: () => setState(() => _uploading = true),
      );
      if (mounted && cv != null) setState(() => _cv = cv);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _go(int step) {
    setState(() => _step = step);
    _page.animateToPage(
      step,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  bool get _textOk => _text.text.trim().length >= 30;

  void _analyze() {
    ref
        .read(matchDraftProvider.notifier)
        .set(
          MatchDraft(
            cvId: _cv!.id,
            title: _title.text.trim(),
            company: _company.text.trim(),
            text: _text.text.trim(),
          ),
        );
    context.pushReplacement('/match/analyzing');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final saved = ref.watch(cvListProvider).asData?.value ?? const <CvFile>[];

    Widget header(String title, String sub) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(sub, style: TextStyle(color: cs.onSurfaceVariant, height: 1.4)),
        ],
      ),
    );

    // ---------- Step 1: CV ----------
    final cvStep = ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        header(
          'Upload your CV',
          'We read your PDF and pick out your skills automatically.',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: _cv != null
              ? SoftCard(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppTheme.coral.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.picture_as_pdf_rounded,
                          color: AppTheme.coral,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _cv!.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${_cv!.size} · PDF · Ready',
                              style: TextStyle(
                                color: cs.onSurfaceVariant,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppTheme.mint,
                      ),
                      IconButton(
                        onPressed: () => setState(() => _cv = null),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                )
              : GestureDetector(
                  onTap: _uploading ? null : _uploadCv,
                  child: DashedBorder(
                    color: cs.primary.withValues(alpha: 0.6),
                    child: Container(
                      height: 210,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: _uploading
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 120,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: const LinearProgressIndicator(
                                      minHeight: 6,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Uploading and reading your CV…',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 68,
                                  height: 68,
                                  decoration: const BoxDecoration(
                                    gradient: AppTheme.brandGradient,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.cloud_upload_rounded,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  'Tap to choose your CV',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'PDF · up to 10 MB',
                                  style: TextStyle(color: cs.onSurfaceVariant),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
        ),
        if (_cv == null && !_uploading && saved.isNotEmpty) ...[
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Or reuse a saved CV',
              style: TextStyle(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final f in saved)
                  ActionChip(
                    avatar: const Icon(Icons.description_rounded, size: 18),
                    label: Text(f.name),
                    onPressed: () => setState(() => _cv = f),
                  ),
              ],
            ),
          ),
        ],
      ],
    );

    // ---------- Step 2: Offer ----------
    final offerStep = ListView(
      padding: EdgeInsets.fromLTRB(
        0,
        0,
        0,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      children: [
        header(
          'Add the job offer',
          'Paste the description and we compare it with your CV.',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              TextField(
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Job title (optional)',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _company,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Company (optional)',
                  prefixIcon: Icon(Icons.business_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _text,
                minLines: 7,
                maxLines: 10,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Job description',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Spacer(),
                  Text(
                    '${_text.text.trim().length} chars',
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => _step == 0 ? context.pop() : _go(0),
                    icon: Icon(
                      _step == 0
                          ? Icons.close_rounded
                          : Icons.arrow_back_rounded,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Row(
                      children: [
                        for (var i = 0; i < 2; i++) ...[
                          Expanded(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              height: 6,
                              decoration: BoxDecoration(
                                gradient: i <= _step
                                    ? AppTheme.brandGradient
                                    : null,
                                color: i <= _step ? null : cs.outlineVariant,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          if (i == 0) const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${_step + 1}/2',
                    style: TextStyle(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _page,
                physics: const NeverScrollableScrollPhysics(),
                children: [cvStep, offerStep],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: FilledButton(
                style: FilledButton.styleFrom(shape: const StadiumBorder()),
                onPressed: _step == 0
                    ? (_cv == null ? null : () => _go(1))
                    : (_textOk ? _analyze : null),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_step == 1) ...[
                      const Icon(Icons.auto_awesome_rounded, size: 20),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      _step == 0 ? 'Continue' : 'Analyze my CV',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
