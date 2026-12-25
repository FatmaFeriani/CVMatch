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

/// A quiet, paper and ink system keeps attention on roles, applications and match evidence.
class AppTheme {
  static const seed = Color(0xFF286653);
  static const gradientTop = Color(0xFF26332D);
  static const gradientBottom = Color(0xFF26332D);
  static const ink = Color(0xFF202521);
  static const mint = Color(0xFF286653);
  static const amber = Color(0xFF9A681D);
  static const coral = Color(0xFFB34E42);
  static const violet = Color(0xFF286653);
  static const good = Color(0xFF28764E);
  static const warn = Color(0xFF94621B);
  static const bad = Color(0xFFB13E38);

  static const brandGradient = LinearGradient(
    colors: [Color(0xFF286653), Color(0xFF286653)],
  );
  static const nightGradient = LinearGradient(
    colors: [Color(0xFF26332D), Color(0xFF26332D)],
  );
  static const violetGradient = LinearGradient(
    colors: [Color(0xFF286653), Color(0xFF286653)],
  );

  static LinearGradient heroFor(num score) =>
      const LinearGradient(colors: [Color(0xFF26332D), Color(0xFF26332D)]);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    const accent = Color(0xFF286653);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: accent,
          brightness: brightness,
        ).copyWith(
          surface: dark ? const Color(0xFF1B1D1B) : Colors.white,
          onSurface: dark ? const Color(0xFFECEDE9) : const Color(0xFF202521),
          onSurfaceVariant: dark
              ? const Color(0xFFB0B4AE)
              : const Color(0xFF626962),
          outlineVariant: dark
              ? const Color(0xFF3A3E39)
              : const Color(0xFFE0E3DD),
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark
          ? const Color(0xFF151715)
          : const Color(0xFFF6F7F4),
      appBarTheme: AppBarTheme(
        backgroundColor: dark
            ? const Color(0xFF151715)
            : const Color(0xFFF6F7F4),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: accent, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(fontWeight: FontWeight.w500),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
    );
  }

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static Color scoreColor(int score) =>
      score >= 75 ? good : (score >= 50 ? warn : bad);
}
