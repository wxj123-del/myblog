import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App Colors - Dynamic based on theme
class AppColors {
  final Color bg;
  final Color card;
  final Color cardHover;
  final Color text;
  final Color textSecondary;
  final Color border;
  final Color glow;

  const AppColors({
    required this.bg,
    required this.card,
    required this.cardHover,
    required this.text,
    required this.textSecondary,
    required this.border,
    required this.glow,
  });

  static const dark = AppColors(
    bg: Color(0xFF0A0E1A),
    card: Color(0xFF141829),
    cardHover: Color(0xFF1C2038),
    text: Color(0xFFE8EAED),
    textSecondary: Color(0xFF8B8FA3),
    border: Color(0xFF1E2340),
    glow: Color(0x3300D4FF),
  );

  static const light = AppColors(
    bg: Color(0xFFF5F7FA),
    card: Color(0xFFFFFFFF),
    cardHover: Color(0xFFF0F4FF),
    text: Color(0xFF1A1D2E),
    textSecondary: Color(0xFF6B7280),
    border: Color(0xFFE5E7EB),
    glow: Color(0x2200D4FF),
  );
}

/// Brand colors - constant across themes
class BrandColors {
  static const Color primary = Color(0xFF00D4FF);
  static const Color secondary = Color(0xFF7B61FF);
  static const Color accent = Color(0xFF00FFC8);
  static const Color error = Color(0xFFFF4757);
  static const Color success = Color(0xFF2ED573);
  static const Color warning = Color(0xFFFFA502);
}

/// App Theme Data
class AppTheme {
  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.dark.bg,
      colorScheme: ColorScheme.dark(
        primary: BrandColors.primary,
        secondary: BrandColors.secondary,
        surface: AppColors.dark.card,
        background: AppColors.dark.bg,
        onSurface: AppColors.dark.text,
        onBackground: AppColors.dark.text,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).apply(
        bodyColor: AppColors.dark.text,
        displayColor: AppColors.dark.text,
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.dark.bg.withOpacity(0.9),
        foregroundColor: AppColors.dark.text,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.dark.text,
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.dark.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.dark.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.dark.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.dark.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.dark.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: BrandColors.primary),
        ),
        labelStyle: TextStyle(color: AppColors.dark.textSecondary),
        hintStyle: TextStyle(color: AppColors.dark.textSecondary),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: BrandColors.primary,
        foregroundColor: Colors.black,
        elevation: 4,
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.dark.border,
        thickness: 1,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.dark.card,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.dark.border),
        ),
        textStyle: TextStyle(color: AppColors.dark.text),
      ),
    );
  }

  // ========== Legacy static getters for backward compatibility ==========
  static const Color primaryColor = BrandColors.primary;
  static const Color secondaryColor = BrandColors.secondary;
  static const Color accentColor = BrandColors.accent;
  static const Color bgDark = Color(0xFF0A0E1A);
  static const Color bgCard = Color(0xFF141829);
  static const Color bgCardHover = Color(0xFF1C2038);
  static const Color textPrimary = Color(0xFFE8EAED);
  static const Color textSecondary = Color(0xFF8B8FA3);
  static const Color borderColor = Color(0xFF1E2340);
  static const Color glowColor = Color(0x3300D4FF);

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.light.bg,
      colorScheme: ColorScheme.light(
        primary: BrandColors.primary,
        secondary: BrandColors.secondary,
        surface: AppColors.light.card,
        background: AppColors.light.bg,
        onSurface: AppColors.light.text,
        onBackground: AppColors.light.text,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme).apply(
        bodyColor: AppColors.light.text,
        displayColor: AppColors.light.text,
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.light.bg.withOpacity(0.9),
        foregroundColor: AppColors.light.text,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.light.text,
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.light.card,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.light.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.light.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.light.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.light.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: BrandColors.primary),
        ),
        labelStyle: TextStyle(color: AppColors.light.textSecondary),
        hintStyle: TextStyle(color: AppColors.light.textSecondary),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: BrandColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.light.border,
        thickness: 1,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.light.card,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.light.border),
        ),
        textStyle: TextStyle(color: AppColors.light.text),
      ),
    );
  }
}
