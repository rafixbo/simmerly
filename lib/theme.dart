import 'package:flutter/material.dart';

/// Simmerly palette: warm tomato, cream paper, deep plum ink, sage accent.
/// Flat colours only — no gradients anywhere in the app.
abstract final class SimmerColors {
  static const tomato = Color(0xFFD94F30);
  static const tomatoDark = Color(0xFFB53A20);
  static const cream = Color(0xFFFFF8F0);
  static const paper = Color(0xFFFFFBF5);
  static const ink = Color(0xFF2B1B2E);
  static const sage = Color(0xFF5F7A5A);
  static const turmeric = Color(0xFFE9A13B);
  static const plum = Color(0xFF4A2C4A);
  static const darkBg = Color(0xFF1C141F);
  static const darkCard = Color(0xFF2A1F2E);
}

ThemeData simmerTheme({required bool dark}) {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: SimmerColors.tomato,
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: SimmerColors.tomato,
        secondary: SimmerColors.sage,
        tertiary: SimmerColors.turmeric,
        surface: dark ? SimmerColors.darkCard : SimmerColors.paper,
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? SimmerColors.darkBg : SimmerColors.cream,
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? SimmerColors.darkBg : SimmerColors.cream,
      foregroundColor: dark ? Colors.white : SimmerColors.ink,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: dark ? SimmerColors.darkCard : Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: dark ? Colors.white12 : const Color(0xFFF0DFD2),
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? SimmerColors.darkCard : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: SimmerColors.tomato,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? SimmerColors.darkCard : Colors.white,
      indicatorColor: SimmerColors.tomato.withValues(alpha: 0.16),
    ),
  );
}

/// Cover colours rotate deterministically per recipe so the library feels
/// alive without any external images (fully offline).
Color coverColor(String seed, bool dark) {
  const palette = [
    Color(0xFFF6D7C3),
    Color(0xFFDCE8D4),
    Color(0xFFF3E3B3),
    Color(0xFFE8D8E8),
    Color(0xFFD4E4EC),
    Color(0xFFF6CFCF),
  ];
  const darkPalette = [
    Color(0xFF4A2E22),
    Color(0xFF2E4028),
    Color(0xFF4A3A1E),
    Color(0xFF3E2A3E),
    Color(0xFF24384A),
    Color(0xFF4A2626),
  ];
  final index = seed.codeUnits.fold(0, (a, b) => a + b) % palette.length;
  return dark ? darkPalette[index] : palette[index];
}
