import 'package:flutter/material.dart';

class VoltAtelierColors {
  static const Color primary = Color(0xFF1DB954); // Spotify Green
  static const Color primaryContainer = Color(0xFF1DB954); // The green accent
  static const Color onPrimaryContainer = Color(0xFF000000); 
  
  static const Color background = Color(0xFF121212); // Deep black
  static const Color surface = Color(0xFF121212);
  static const Color surfaceContainerLowest = Color(0xFF121212); 
  static const Color surfaceContainerLow = Color(0xFF181818); 
  static const Color surfaceContainer = Color(0xFF282828);
  static const Color surfaceContainerHigh = Color(0xFF3E3E3E);
  static const Color surfaceContainerHighest = Color(0xFF4B4B4B);
  static const Color surfaceVariant = Color(0xFF282828); 
  static const Color primaryVariant = Color(0xFF1AA34A); // Darker version of Spotify Green
  static const Color outlineVariant = Color(0xFF535353); 
  
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFFFFFFFF); 
  static const Color onSurfaceVariant = Color(0xFFB3B3B3); // Spotify light grey
}

class VoltAtelierTextStyles {
  // Brand / Display
  static TextStyle get brandTitle => TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 32, fontWeight: FontWeight.bold, color: VoltAtelierColors.onSurface);
  static TextStyle get brandTitleLarge => TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 48, fontWeight: FontWeight.bold, color: VoltAtelierColors.onSurface, height: 1.1);
  static TextStyle get brandTitleLight => TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 48, fontWeight: FontWeight.w200, color: VoltAtelierColors.onSurface, height: 1.1, letterSpacing: -1);
  static TextStyle get brandTitleMedium => TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 24, fontWeight: FontWeight.w600, color: VoltAtelierColors.onSurface);
  static TextStyle get brandTitleSmall => TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 20, fontWeight: FontWeight.w600, color: VoltAtelierColors.onSurface);
  static TextStyle get collectiveItalic => TextStyle(fontFamily: 'Plus Jakarta Sans', fontStyle: FontStyle.italic);
  static TextStyle get titleLarge => TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 22, fontWeight: FontWeight.bold, color: VoltAtelierColors.onSurface);
  
  // Body
  static TextStyle get body => TextStyle(fontFamily: 'Manrope', fontSize: 14, color: VoltAtelierColors.onSurfaceVariant);
  static TextStyle get bodyLarge => TextStyle(fontFamily: 'Manrope', fontSize: 16, color: VoltAtelierColors.onSurfaceVariant);
  static TextStyle get bodyMediumBold => TextStyle(fontFamily: 'Manrope', fontSize: 14, fontWeight: FontWeight.bold, color: VoltAtelierColors.onSurface);
  static TextStyle get bodySmall => TextStyle(fontFamily: 'Manrope', fontSize: 12, color: VoltAtelierColors.onSurfaceVariant);
  static TextStyle get bodySmallLinked => TextStyle(fontFamily: 'Manrope', fontSize: 12, fontWeight: FontWeight.bold, color: VoltAtelierColors.onSurface, decoration: TextDecoration.underline, decorationColor: VoltAtelierColors.primaryContainer.withValues(alpha: 0.5));
  static TextStyle get bodySmallPrimary => TextStyle(fontFamily: 'Manrope', fontSize: 12, fontWeight: FontWeight.bold, color: VoltAtelierColors.primaryContainer);
  static TextStyle get socialButton => TextStyle(fontFamily: 'Manrope', fontSize: 12, color: VoltAtelierColors.onSurface);
  
  // Labels
  static TextStyle get label => TextStyle(fontFamily: 'Manrope', fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2.0, color: VoltAtelierColors.onSurfaceVariant);
  static TextStyle get labelPrimary => TextStyle(fontFamily: 'Manrope', fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2.0, color: VoltAtelierColors.primaryContainer);
  static TextStyle get labelWide => TextStyle(fontFamily: 'Manrope', fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 3.0, color: VoltAtelierColors.primaryContainer);
  static TextStyle get caption => TextStyle(fontFamily: 'Manrope', fontSize: 10, letterSpacing: 2.0, color: VoltAtelierColors.onSurfaceVariant);
  static TextStyle get legal => TextStyle(fontFamily: 'Manrope', fontSize: 10, color: VoltAtelierColors.onSurfaceVariant, height: 1.5, letterSpacing: 0.5);
  static TextStyle get legalLink => TextStyle(color: VoltAtelierColors.onSurface);
  
  // Buttons
  static TextStyle get buttonPrimary => TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 16, fontWeight: FontWeight.bold, color: VoltAtelierColors.onPrimaryContainer, letterSpacing: 0.5);
  static TextStyle get buttonSecondary => TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5);
  
  // Extra
  static String? get inputFontFamily => 'Manrope';
  static TextStyle get input => TextStyle(color: VoltAtelierColors.onSurface, fontFamily: inputFontFamily);
  static TextStyle get inputHint => TextStyle(color: VoltAtelierColors.onSurfaceVariant, fontFamily: inputFontFamily);
  static TextStyle get bottomNav => TextStyle(fontFamily: 'Inter', fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5);

  // Spotify-specific headings
  static TextStyle get sectionHeader => TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 24, fontWeight: FontWeight.bold, color: VoltAtelierColors.onSurface, letterSpacing: -0.5);
  static TextStyle get cardTitle => TextStyle(fontFamily: 'Manrope', fontSize: 14, fontWeight: FontWeight.w700, color: VoltAtelierColors.onSurface);
  static TextStyle get cardSubtitle => TextStyle(fontFamily: 'Manrope', fontSize: 12, fontWeight: FontWeight.w500, color: VoltAtelierColors.onSurfaceVariant);
}

class AppTheme {
  static ThemeData get darkTheme {
    final base = ThemeData.dark();

    final textTheme = base.textTheme.apply(
      fontFamily: 'Manrope',
      bodyColor: VoltAtelierColors.onSurface,
      displayColor: VoltAtelierColors.onSurface,
    ).copyWith(
      displayLarge: TextStyle(fontFamily: 'Newsreader', fontWeight: FontWeight.bold, letterSpacing: -1.0, color: VoltAtelierColors.onSurface),
      displayMedium: TextStyle(fontFamily: 'Newsreader', fontWeight: FontWeight.bold, letterSpacing: -0.5, color: VoltAtelierColors.onSurface),
      displaySmall: TextStyle(fontFamily: 'Newsreader', fontWeight: FontWeight.bold, color: VoltAtelierColors.onSurface),
      headlineLarge: TextStyle(fontFamily: 'Newsreader', fontWeight: FontWeight.bold, color: VoltAtelierColors.onSurface),
      headlineMedium: TextStyle(fontFamily: 'Newsreader', fontWeight: FontWeight.w600, color: VoltAtelierColors.onSurface),
      headlineSmall: TextStyle(fontFamily: 'Newsreader', fontWeight: FontWeight.w600, color: VoltAtelierColors.onSurface),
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
        titleTextStyle: TextStyle(
          fontFamily: 'Newsreader',
          fontSize: 22,
          color: VoltAtelierColors.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: VoltAtelierColors.surface.withValues(alpha: 0.95),
        selectedItemColor: VoltAtelierColors.onSurface,
        unselectedItemColor: VoltAtelierColors.onSurfaceVariant,
        selectedLabelStyle: VoltAtelierTextStyles.bottomNav,
        unselectedLabelStyle: VoltAtelierTextStyles.bottomNav,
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
          textStyle: TextStyle(fontFamily: 'Manrope', fontSize: 16, fontWeight: FontWeight.bold),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VoltAtelierColors.surfaceContainerHighest.withValues(alpha: 0.4),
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
        hintStyle: TextStyle(fontFamily: 'Manrope', color: VoltAtelierColors.onSurfaceVariant.withValues(alpha: 0.5)),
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
