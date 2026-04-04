import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class VoltNoirColors {
  static const Color primary = Color(0xFFE4FD53);
  static const Color primaryContainer = Color(0xFFAAC10F);
  static const Color background = Color(0xFF0E0E0E);
  static const Color surface = Color(0xFF0E0E0E);
  static const Color surfaceContainer = Color(0xFF1A1919);
  static const Color surfaceContainerHigh = Color(0xFF201F1F);
  static const Color surfaceContainerHighest = Color(0xFF262626);
  static const Color surfaceVariant = Color(0xFF262626); // often used with opacity/blur
  static const Color outlineVariant = Color(0xFF484847);
  static const Color onPrimary = Color(0xFF000000);
  static const Color onSurface = Color(0xFFFFFFFF);
  static const Color onSurfaceVariant = Color(0xFF999999);
}

class AppTheme {
  static ThemeData get darkTheme {
    final base = ThemeData.dark();

    final displayFont = GoogleFonts.plusJakartaSansTextTheme(base.textTheme);
    final bodyFont = GoogleFonts.interTextTheme(base.textTheme);

    final textTheme = bodyFont.copyWith(
      displayLarge: displayFont.displayLarge?.copyWith(fontWeight: FontWeight.bold, letterSpacing: -1.0, color: VoltNoirColors.onSurface),
      displayMedium: displayFont.displayMedium?.copyWith(fontWeight: FontWeight.bold, letterSpacing: -0.5, color: VoltNoirColors.onSurface),
      displaySmall: displayFont.displaySmall?.copyWith(fontWeight: FontWeight.bold, color: VoltNoirColors.onSurface),
      headlineLarge: displayFont.headlineLarge?.copyWith(fontWeight: FontWeight.bold, color: VoltNoirColors.onSurface),
      headlineMedium: displayFont.headlineMedium?.copyWith(fontWeight: FontWeight.w600, color: VoltNoirColors.onSurface),
      headlineSmall: displayFont.headlineSmall?.copyWith(fontWeight: FontWeight.w600, color: VoltNoirColors.onSurface),
    ).apply(
      bodyColor: VoltNoirColors.onSurface,
      displayColor: VoltNoirColors.onSurface,
    );

    return base.copyWith(
      scaffoldBackgroundColor: VoltNoirColors.background,
      primaryColor: VoltNoirColors.primary,
      colorScheme: base.colorScheme.copyWith(
        primary: VoltNoirColors.primary,
        onPrimary: VoltNoirColors.onPrimary,
        primaryContainer: VoltNoirColors.primaryContainer,
        secondary: VoltNoirColors.primary,
        surface: VoltNoirColors.surface,
        onSurface: VoltNoirColors.onSurface,
        onSurfaceVariant: VoltNoirColors.onSurfaceVariant,
        surfaceContainerHighest: VoltNoirColors.surfaceContainerHighest,
        outlineVariant: VoltNoirColors.outlineVariant,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: displayFont.titleLarge?.copyWith(
          color: VoltNoirColors.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: VoltNoirColors.surface,
        selectedItemColor: VoltNoirColors.primary,
        unselectedItemColor: VoltNoirColors.onSurfaceVariant,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: VoltNoirColors.primary,
          foregroundColor: VoltNoirColors.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9999),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
          textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VoltNoirColors.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9999),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9999),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9999),
          borderSide: const BorderSide(color: VoltNoirColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        hintStyle: GoogleFonts.inter(color: VoltNoirColors.onSurfaceVariant.withOpacity(0.5)),
      ),
      cardTheme: CardThemeData(
        color: VoltNoirColors.surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Colors.transparent, width: 0),
        ),
        margin: EdgeInsets.zero,
      ),
    );
  }
}
