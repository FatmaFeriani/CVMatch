import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/api.dart';
import '../../data/providers.dart';

const _steps = [
  'Reading your CV',
  'Extracting your skills',
  'Understanding the job offer',
  'Comparing skills',
  'Preparing recommendations',
];

class AnalyzingScreen extends ConsumerStatefulWidget {
  const AnalyzingScreen({super.key});

  @override
  ConsumerState<AnalyzingScreen> createState() => _AnalyzingScreenState();
}

class _AnalyzingScreenState extends ConsumerState<AnalyzingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat();
  Timer? _timer;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    // The last step stays "in progress" until the server answers.
    _timer = Timer.periodic(const Duration(milliseconds: 900), (t) {
      if (!mounted) return;
      if (_step < _steps.length - 1) setState(() => _step++);
    });
    _run();
  }

  Future<void> _run() async {
    final d = ref.read(matchDraftProvider);
    try {
      final entry = await ref
          .read(apiProvider)
          .createMatch(
            cvId: d.cvId,
            title: d.title,
            company: d.company,
            description: d.text,
          );
      if (!mounted) return;
      ref.invalidate(historyProvider);
      ref.read(currentMatchProvider.notifier).set(entry.match);
      context.pushReplacement('/match/result');
    } on ApiException catch (e) {
      if (!mounted) return;
      // Retry keeps what the user typed (it is stored in the draft).
      final retry = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Analysis failed'),
          content: Text(e.message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (retry == true) {
        _run();
      } else {
        context.go('/home');
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = _step >= _steps.length ? _steps.length - 1 : _step;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(gradient: AppTheme.nightGradient),
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 2),
                SizedBox(
                  width: 280,
                  height: 280,
                  child: CustomPaint(
                    painter: _PulsePainter(_anim),
                    child: Center(
                      child: Container(
                        width: 92,
                        height: 92,
                        decoration: const BoxDecoration(
                          gradient: AppTheme.brandGradient,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.description_rounded,
                          color: Colors.white,
                          size: 44,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Analyzing your CV',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    '${_steps[current]}…',
                    key: ValueKey(current),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 15,
                    ),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 44),
                  child: Column(
                    children: [
                      for (var i = 0; i < _steps.length; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 22,
                                height: 22,
                                child: i < _step
                                    ? const Icon(
                                        Icons.check_circle_rounded,
                                        color: AppTheme.mint,
                                        size: 22,
                                      )
                                    : i == _step
                                    ? const Padding(
                                        padding: EdgeInsets.all(3),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Icon(
                                        Icons.circle_outlined,
                                        color: Colors.white.withValues(
                                          alpha: 0.3,
                                        ),
                                        size: 20,
                                      ),
                              ),
                              const SizedBox(width: 14),
                              Text(
                                _steps[i],
                                style: TextStyle(
                                  color: Colors.white.withValues(
                                    alpha: i <= _step ? 1 : 0.4,
                                  ),
                                  fontWeight: i == _step
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  _PulsePainter(this.anim) : super(repaint: anim);
  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (var i = 0; i < 3; i++) {
      final p = (anim.value + i / 3) % 1.0;
      final radius = 50 + 90 * p;
      canvas.drawCircle(
        c,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = AppTheme.gradientTop.withValues(alpha: (1 - p) * 0.55),
      );
    }
    // a slow orbiting dot for extra life
    final a = anim.value * 2 * pi;
    canvas.drawCircle(
      c + Offset(cos(a), sin(a)) * 118,
      5,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(covariant _PulsePainter old) => false;
}
