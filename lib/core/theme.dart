import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;
  void set(ThemeMode mode) => state = mode;
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class AppTheme {
  static const seed = Color(0xFF176B5B);
  static const gradientTop = Color(0xFF183E39);
  static const gradientBottom = Color(0xFF102B2A);
  static const ink = Color(0xFF152522);
  static const mint = Color(0xFF8DCB62);
  static const amber = Color(0xFFD79A37);
  static const coral = Color(0xFFD96C58);
  static const violet = Color(0xFF176B5B);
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
    colors: [Color(0xFF183E39), Color(0xFF102B2A)],
  );

  static const violetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2D8270), Color(0xFF176B5B)],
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
        .copyWith(
          surface: dark ? const Color(0xFF172321) : const Color(0xFFFFFEFB),
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark
          ? const Color(0xFF101917)
          : const Color(0xFFF5F4EF),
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
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static Color scoreColor(int score) =>
      score >= 75 ? good : (score >= 50 ? warn : bad);
}
