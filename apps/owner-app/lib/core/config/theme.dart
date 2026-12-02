import 'package:flutter/material.dart';

class UptimeTheme {
  UptimeTheme._();

  // Light & Airy White + Emerald Teal + Warm Amber Premium Palette
  static const Color teal900 = Color(0xFF134E4A);
  static const Color teal700 = Color(0xFF0F766E);
  static const Color teal600 = Color(0xFF0D9488); // Primary Emerald Teal
  static const Color teal500 = Color(0xFF14B8A6);
  static const Color teal100 = Color(0xFFCCFBF1);
  static const Color teal50 = Color(0xFFF0FDFA);

  static const Color amber700 = Color(0xFFB45309);
  static const Color amber600 = Color(0xFFD97706); // Warm Amber Accent
  static const Color amber100 = Color(0xFFFEF3C7);
  static const Color amber50 = Color(0xFFFFFBEB);

  // Backwards-compatible semantic aliases
  static const Color blue950 = Color(0xFF0F172A);
  static const Color blue900 = Color(0xFF134E4A);
  static const Color blue800 = Color(0xFF115E59);
  static const Color blue700 = teal600;
  static const Color blue600 = teal700;
  static const Color blue500 = teal500;
  static const Color blue100 = teal100;
  static const Color blue50 = teal50;

  // 3-Sector Semantic Accents (matching design-system/index.html)
  static const Color industrial = Color(0xFF7C3AED); // Royal Violet
  static const Color industrialBg = Color(0xFFF5F3FF);
  static const Color automobile = Color(0xFFE11D48); // Highway Rose / SOS
  static const Color automobileBg = Color(0xFFFFF1F2);
  static const Color electronics = Color(0xFF0891B2); // Precision Cyan
  static const Color electronicsBg = Color(0xFFECFEFF);

  // Status & Semantic Tokens
  static const Color success = Color(0xFF16A34A);
  static const Color warning = amber600;
  static const Color danger = Color(0xFFDC2626);
  static const Color orange = Color(0xFFEA580C);

  // Neutral Surfaces
  static const Color dark = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkCard = Color(0xFF1E293B);
  static const Color gray700 = Color(0xFF334155);
  static const Color gray500 = Color(0xFF64748B);
  static const Color gray300 = Color(0xFFCBD5E1);
  static const Color gray200 = Color(0xFFE2E8F0);
  static const Color gray100 = Color(0xFFF1F5F9);
  static const Color gray50 = Color(0xFFF8FAFC);

  static Color industryColor(String industry) {
    switch (industry.toUpperCase()) {
      case 'INDUSTRIAL':
        return industrial;
      case 'AUTOMOBILE':
      case 'AUTOMOTIVE':
        return automobile;
      case 'ELECTRONICS':
        return electronics;
      default:
        return teal600;
    }
  }

  static Color industrySoftBg(String industry) {
    switch (industry.toUpperCase()) {
      case 'INDUSTRIAL':
        return industrialBg;
      case 'AUTOMOBILE':
      case 'AUTOMOTIVE':
        return automobileBg;
      case 'ELECTRONICS':
        return electronicsBg;
      default:
        return teal50;
    }
  }

  static LinearGradient industryGradient(String industry) {
    switch (industry.toUpperCase()) {
      case 'INDUSTRIAL':
        return const LinearGradient(
          colors: [Color(0xFFF0FDFA), Color(0xFFF5F3FF), Color(0xFFFFFFFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'AUTOMOBILE':
      case 'AUTOMOTIVE':
        return const LinearGradient(
          colors: [Color(0xFFFFF1F2), Color(0xFFFFFBEB), Color(0xFFFFFFFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'ELECTRONICS':
        return const LinearGradient(
          colors: [Color(0xFFECFEFF), Color(0xFFF0FDFA), Color(0xFFFFFFFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      default:
        return const LinearGradient(
          colors: [teal50, amber50, Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  static Color statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
        return success;
      case 'EN_ROUTE':
      case 'ARRIVED':
        return amber600;
      case 'IN_PROGRESS':
        return industrial;
      case 'MATCHED':
        return teal600;
      case 'CANCELLED':
        return danger;
      case 'DISPUTED':
        return orange;
      default:
        return gray500;
    }
  }

  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: teal600,
        secondary: amber600,
        surface: Colors.white,
        error: danger,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: dark,
      ),
      scaffoldBackgroundColor: gray50,
    );
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: dark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: gray200),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: teal600,
          foregroundColor: Colors.white,
          minimumSize: const Size(88, 48),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: teal700,
          minimumSize: const Size(88, 48),
          side: const BorderSide(color: teal600, width: 1.4),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: gray200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: gray200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: teal600, width: 1.8),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: teal500,
        secondary: amber600,
        surface: darkCard,
        error: danger,
        onPrimary: dark,
        onSecondary: Colors.white,
        onSurface: gray50,
      ),
      scaffoldBackgroundColor: darkSurface,
    );
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: darkSurface,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFF334155)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: teal500,
          foregroundColor: dark,
          minimumSize: const Size(88, 48),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkCard,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: teal500, width: 1.8),
        ),
      ),
    );
  }
}
