import 'dart:math';

import 'package:flutter/material.dart';

import 'theme.dart';

/// Soft translucent circle used as decoration on gradient headers.
class Bubble extends StatelessWidget {
  const Bubble(this.size, this.opacity, {super.key});
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: opacity),
        ),
      );
}

class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.gradient,
    this.color,
    this.radius = 22,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final br = BorderRadius.circular(radius);
    return Container(
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? cs.surface) : null,
        gradient: gradient,
        borderRadius: br,
        border: gradient == null
            ? Border.all(color: cs.outlineVariant.withValues(alpha: 0.45))
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.28 : 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: br,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.label,
      {super.key, required this.color, this.icon, this.solid = false});
  final String label;
  final Color color;
  final IconData? icon;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final fg = solid ? Colors.white : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: solid ? color : color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(title,
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          ),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                action!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Fade + slide-up entrance with an optional delay (for staggered lists).
class Reveal extends StatefulWidget {
  const Reveal({super.key, required this.child, this.delay = 0});
  final Widget child;
  final int delay;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _c, curve: Curves.easeOut),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
            .animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic)),
        child: widget.child,
      ),
    );
  }
}

/// Animated circular score gauge.
class ScoreRing extends StatelessWidget {
  const ScoreRing({
    super.key,
    required this.score,
    this.size = 64,
    this.stroke,
    this.color,
    this.trackColor,
    this.textColor,
    this.caption,
    this.duration = const Duration(milliseconds: 1300),
  });

  final double score;
  final double size;
  final double? stroke;
  final Color? color;
  final Color? trackColor;
  final Color? textColor;
  final String? caption;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppTheme.scoreColor(score.round());
    final track = trackColor ?? c.withValues(alpha: 0.15);
    final tc = textColor ?? Theme.of(context).colorScheme.onSurface;
    final sw = stroke ?? size * 0.11;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: score),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(v / 100, c, track, sw),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${v.round()}',
                  style: TextStyle(
                    fontSize: size * (caption == null ? 0.3 : 0.34),
                    fontWeight: FontWeight.w800,
                    color: tc,
                    height: 1,
                  ),
                ),
                if (caption != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      caption!,
                      style: TextStyle(
                        fontSize: size * 0.07,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w700,
                        color: tc.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.color, this.track, this.stroke);
  final double value;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawCircle(center, radius, base);
    final double v = value < 0 ? 0.0 : (value > 1 ? 1.0 : value);
    if (v <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: max(2 * pi * v, 0.05),
        colors: [color.withValues(alpha: 0.45), color],
        transform: const GradientRotation(-pi / 2),
      ).createShader(rect);
    canvas.drawArc(rect, -pi / 2, 2 * pi * v, false, arc);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}

/// Dashed rounded border (used for the CV drop zone).
class DashedBorder extends StatelessWidget {
  const DashedBorder(
      {super.key, required this.child, required this.color, this.radius = 24});
  final Widget child;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _DashPainter(color, radius), child: child);
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color, this.radius);
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, Radius.circular(radius)));
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 8), paint);
        d += 14;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter old) => old.color != color;
}

/// Radar chart with one filled polygon (values from 0 to 1).
class RadarChart extends StatelessWidget {
  const RadarChart({super.key, required this.values, required this.color});
  final Map<String, double> values;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => CustomPaint(
        size: Size.infinite,
        painter: _RadarPainter(
          values,
          color,
          t,
          cs.onSurfaceVariant,
          cs.outlineVariant,
        ),
      ),
    );
  }
}

double _unit(double x) => x < 0 ? 0.0 : (x > 1 ? 1.0 : x);

class _RadarPainter extends CustomPainter {
  _RadarPainter(this.values, this.color, this.t, this.label, this.grid);
  final Map<String, double> values;
  final Color color;
  final double t;
  final Color label;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final keys = values.keys.toList();
    final n = keys.length;
    if (n < 3) return;
    final center = size.center(Offset.zero);
    final radius = min(size.width, size.height) / 2 - 40;

    Offset pt(int i, double f) {
      final a = -pi / 2 + 2 * pi * i / n;
      return center + Offset(cos(a), sin(a)) * radius * f;
    }

    final gridPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = grid;
    for (var ring = 1; ring <= 4; ring++) {
      final p = Path();
      for (var i = 0; i < n; i++) {
        final o = pt(i, ring / 4);
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      p.close();
      canvas.drawPath(p, gridPaint);
    }
    for (var i = 0; i < n; i++) {
      canvas.drawLine(center, pt(i, 1), gridPaint);
    }

    final data = Path();
    for (var i = 0; i < n; i++) {
      final double v = _unit(values[keys[i]]!) * t;
      final o = pt(i, max(v, 0.04));
      i == 0 ? data.moveTo(o.dx, o.dy) : data.lineTo(o.dx, o.dy);
    }
    data.close();
    canvas.drawPath(
        data,
        Paint()
          ..style = PaintingStyle.fill
          ..color = color.withValues(alpha: 0.25));
    canvas.drawPath(
        data,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round
          ..color = color);
    for (var i = 0; i < n; i++) {
      final double v = _unit(values[keys[i]]!) * t;
      canvas.drawCircle(pt(i, max(v, 0.04)), 4.5, Paint()..color = color);
    }

    for (var i = 0; i < n; i++) {
      final tp = TextPainter(
        text: TextSpan(
          text: keys[i],
          style: TextStyle(
              color: label, fontSize: 11.5, fontWeight: FontWeight.w700),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final o = pt(i, 1) + (pt(i, 1) - center) / radius * 20;
      tp.paint(canvas, o - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) =>
      old.t != t || old.values != values;
}

class CompanyAvatar extends StatelessWidget {
  const CompanyAvatar(this.name, {super.key, this.size = 46});
  final String name;
  final double size;

  static const _palettes = [
    [Color(0xFF38BDF8), Color(0xFF0B8FD1)],
    [Color(0xFF8B6CFF), Color(0xFF4F46E5)],
    [Color(0xFF16B981), Color(0xFF0E9F6E)],
    [Color(0xFFF5A524), Color(0xFFFF6B6B)],
    [Color(0xFFEC4899), Color(0xFF8B5CF6)],
  ];

  @override
  Widget build(BuildContext context) {
    final seed = name.codeUnits.fold<int>(0, (a, b) => a + b);
    final p = _palettes[seed % _palettes.length];
    final words = name.trim().split(RegExp(r'\s+'));
    final initials = words
        .take(2)
        .map((w) => w.isEmpty ? '' : w[0].toUpperCase())
        .join();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: p,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.38,
        ),
      ),
    );
  }
}

String timeAgo(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inHours < 1) return '${diff.inMinutes} min ago';
  if (diff.inDays < 1) return '${diff.inHours} h ago';
  if (diff.inDays == 1) return 'Yesterday';
  if (diff.inDays < 7) return '${diff.inDays} days ago';
  return '${(diff.inDays / 7).floor()} wk ago';
}
