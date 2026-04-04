import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class VoltAtelierColors {
  static const Color primary = Color(0xFF586400); // from tailwind config, mostly we use primaryContainer
  static const Color primaryContainer = Color(0xFFE6FF55); // The neon accent
  static const Color onPrimaryContainer = Color(0xFF000000); // adjusted for high contrast on neon
  
  static const Color background = Color(0xFF131313);
  static const Color surface = Color(0xFF131313);
  static const Color surfaceContainerLowest = Color(0xFF131313); // fallback
  static const Color surfaceContainerLow = Color(0xFF171717); // soft shift
  static const Color surfaceContainer = Color(0xFF1A1919);
  static const Color surfaceContainerHigh = Color(0xFF201F1F);
  static const Color surfaceContainerHighest = Color(0xFF262626);
  static const Color surfaceVariant = Color(0xFF262626); // often used with opacity/blur
  static const Color outlineVariant = Color(0xFF484847); // ghost border
  
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFFF4F4F5); // zinc-100
  static const Color onSurfaceVariant = Color(0xFFA1A1AA); // zinc-400
}

class AppTheme {
  static ThemeData get darkTheme {
    final base = ThemeData.dark();

    final displayFont = GoogleFonts.newsreaderTextTheme(base.textTheme);
    final bodyFont = GoogleFonts.manropeTextTheme(base.textTheme);

    final textTheme = bodyFont.copyWith(
      displayLarge: displayFont.displayLarge?.copyWith(fontWeight: FontWeight.bold, letterSpacing: -1.0, color: VoltAtelierColors.onSurface),
      displayMedium: displayFont.displayMedium?.copyWith(fontWeight: FontWeight.bold, letterSpacing: -0.5, color: VoltAtelierColors.onSurface),
      displaySmall: displayFont.displaySmall?.copyWith(fontWeight: FontWeight.bold, color: VoltAtelierColors.onSurface),
      headlineLarge: displayFont.headlineLarge?.copyWith(fontWeight: FontWeight.bold, color: VoltAtelierColors.onSurface),
      headlineMedium: displayFont.headlineMedium?.copyWith(fontWeight: FontWeight.w600, color: VoltAtelierColors.onSurface),
      headlineSmall: displayFont.headlineSmall?.copyWith(fontWeight: FontWeight.w600, color: VoltAtelierColors.onSurface),
    ).apply(
      bodyColor: VoltAtelierColors.onSurface,
      displayColor: VoltAtelierColors.onSurface,
    );

    return base.copyWith(
      scaffoldBackgroundColor: VoltAtelierColors.background,
      primaryColor: VoltAtelierColors.primary,
      colorScheme: base.colorScheme.copyWith(
        primary: VoltAtelierColors.primary,
        onPrimary: VoltAtelierColors.onPrimary,
        primaryContainer: VoltAtelierColors.primaryContainer,
        onPrimaryContainer: VoltAtelierColors.onPrimaryContainer,
        secondary: VoltAtelierColors.primary,
        surface: VoltAtelierColors.surface,
        onSurface: VoltAtelierColors.onSurface,
        onSurfaceVariant: VoltAtelierColors.onSurfaceVariant,
        surfaceContainerHighest: VoltAtelierColors.surfaceContainerHighest,
        outlineVariant: VoltAtelierColors.outlineVariant,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: displayFont.titleLarge?.copyWith(
          color: VoltAtelierColors.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: VoltAtelierColors.surface,
        selectedItemColor: VoltAtelierColors.primaryContainer,
        unselectedItemColor: VoltAtelierColors.onSurfaceVariant,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: VoltAtelierColors.primaryContainer,
          foregroundColor: VoltAtelierColors.onPrimaryContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9999),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
          textStyle: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.bold),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VoltAtelierColors.surfaceContainerHighest.withOpacity(0.4),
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
          borderSide: const BorderSide(color: VoltAtelierColors.primaryContainer, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        hintStyle: GoogleFonts.manrope(color: VoltAtelierColors.onSurfaceVariant.withOpacity(0.5)),
      ),
      cardTheme: CardThemeData(
        color: VoltAtelierColors.surfaceContainer,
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
