import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;
  void set(ThemeMode mode) => state = mode;
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class AppTheme {
  static const seed = Color(0xFF0B8FD1);
  static const gradientTop = Color(0xFF38BDF8);
  static const gradientBottom = Color(0xFF0B8FD1);
  static const ink = Color(0xFF0B1B33);
  static const mint = Color(0xFF16B981);
  static const amber = Color(0xFFF5A524);
  static const coral = Color(0xFFFF6B6B);
  static const violet = Color(0xFF7C5CFC);
  static const good = mint;
  static const warn = amber;
  static const bad = coral;

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gradientTop, gradientBottom],
  );

  static const nightGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B1B33), Color(0xFF14406F)],
  );

  static const violetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B6CFF), Color(0xFF4F46E5)],
  );

  /// Hero gradient that follows the verdict of a match score.
  static LinearGradient heroFor(num score) {
    final colors = score >= 75
        ? const [Color(0xFF10B981), Color(0xFF0B8FD1)]
        : score >= 50
            ? const [Color(0xFF38BDF8), Color(0xFF4F46E5)]
            : const [Color(0xFFFFA24B), Color(0xFFFF6B6B)];
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: colors,
    );
  }

  static ThemeData _build(Brightness b) {
    final dark = b == Brightness.dark;
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: b)
        .copyWith(surface: dark ? const Color(0xFF111B2E) : Colors.white);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          dark ? const Color(0xFF0A1220) : const Color(0xFFF1F5FB),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static Color scoreColor(int score) =>
      score >= 75 ? good : (score >= 50 ? warn : bad);
}
