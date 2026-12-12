import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// الهوية البصرية والألوان الرسمية لتطبيق My Money.
class AppTheme {
  AppTheme._();

  static const Color backgroundNavy = Color(0xFF0D1B2A);
  static const Color cardNavy = Color(0xFF13263A);
  static const Color cardNavyLight = Color(0xFF1A334D);
  static const Color dividerCreamGreen = Color(0xFFD8E8D5);
  static const Color headerMint = Color(0xFFD5E9D6);
  static const Color headerCream = Color(0xFFF3E6C8);
  static const Color headerPeach = Color(0xFFF9CFA0);

  static const Color orangeBadge = Color(0xFFF59E0B);
  static const Color tealBadge = Color(0xFF2DD4BF);
  static const Color greenIncomeBadge = Color(0xFF10B981);
  static const Color dangerRed = Color(0xFFEF4444);

  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFFCBD5E1);
  static const Color textMuted = Color(0xFF94A3B8);

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      headerMint,
      headerCream,
      headerPeach,
    ],
  );

  static ThemeData buildTheme() {
    final baseTextTheme = ThemeData.dark().textTheme;
    TextTheme cairoTheme;
    try {
      cairoTheme = GoogleFonts.cairoTextTheme(baseTextTheme);
    } catch (_) {
      cairoTheme = baseTextTheme;
    }

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundNavy,
      colorScheme: const ColorScheme.dark(
        primary: tealBadge,
        secondary: orangeBadge,
        tertiary: greenIncomeBadge,
        surface: cardNavy,
        onPrimary: backgroundNavy,
        onSecondary: backgroundNavy,
        onSurface: textPrimary,
        error: dangerRed,
      ),
      textTheme: cairoTheme.apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundNavy,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardNavyLight,
        hintStyle: const TextStyle(color: textMuted),
        labelStyle: const TextStyle(color: textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: dividerCreamGreen.withOpacity(0.25),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: dividerCreamGreen.withOpacity(0.22),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: tealBadge,
            width: 1.6,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: tealBadge,
          foregroundColor: backgroundNavy,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: cardNavy,
        selectedItemColor: tealBadge,
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }
}
