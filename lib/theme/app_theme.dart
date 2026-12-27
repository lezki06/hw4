import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // Core Off-White & Crimson Red Palette
  static const Color offWhiteBackground = Color(0xFFFAF7F2);
  static const Color ivorySurface = Color(0xFFFFFDF9);
  static const Color warmCream = Color(0xFFF3ECE3);
  static const Color warmBorder = Color(0xFFE4DAD0);

  static const Color crimsonPrimary = Color(0xFFB91C1C);
  static const Color crimsonDark = Color(0xFF881313);
  static const Color crimsonSoftTint = Color(0xFFFEF2F2);
  static const Color crimsonSoftBorder = Color(0xFFFECACA);

  static const Color charcoalInk = Color(0xFF211A17);
  static const Color mutedInk = Color(0xFF6E6058);
  static const Color dangerRed = Color(0xFFDC2626);

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: crimsonPrimary,
      onPrimary: ivorySurface,
      primaryContainer: crimsonSoftTint,
      onPrimaryContainer: crimsonDark,
      secondary: Color(0xFF7C2D12),
      onSecondary: ivorySurface,
      secondaryContainer: warmCream,
      onSecondaryContainer: charcoalInk,
      tertiary: Color(0xFF9A3412),
      onTertiary: ivorySurface,
      error: dangerRed,
      onError: Colors.white,
      errorContainer: Color(0xFFFEE2E2),
      onErrorContainer: Color(0xFF7F1D1D),
      surface: ivorySurface,
      onSurface: charcoalInk,
      onSurfaceVariant: mutedInk,
      surfaceContainerHighest: warmCream,
      outline: Color(0xFF9C8E84),
      outlineVariant: warmBorder,
      shadow: Color(0x1A211A17),
      scrim: Color(0x66211A17),
      inverseSurface: charcoalInk,
      onInverseSurface: offWhiteBackground,
      inversePrimary: Color(0xFFFCA5A5),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: offWhiteBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: crimsonDark,
        foregroundColor: ivorySurface,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 2,
      ),
      cardTheme: CardThemeData(
        color: ivorySurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: warmBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: ivorySurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: warmBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: offWhiteBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        labelStyle: const TextStyle(color: mutedInk),
        hintStyle: TextStyle(color: mutedInk.withValues(alpha: 0.7)),
        prefixIconColor: crimsonPrimary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: warmBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: warmBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: crimsonPrimary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: dangerRed, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: dangerRed, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: crimsonPrimary,
          foregroundColor: ivorySurface,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: crimsonPrimary,
          side: const BorderSide(color: crimsonPrimary, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: crimsonPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: offWhiteBackground,
        side: const BorderSide(color: warmBorder),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        labelStyle: const TextStyle(
          color: charcoalInk,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: charcoalInk,
        contentTextStyle: const TextStyle(
          color: ivorySurface,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: warmBorder,
        thickness: 1,
      ),
    );
  }
}
