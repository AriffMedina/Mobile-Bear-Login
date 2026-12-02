import 'package:flutter/material.dart';

/// Terrarium palette taken from the catalog screen, which is the visual reference
/// for every other screen. Moss is the single accent; amber is reserved for alerts.
abstract final class AppColors {
  static const moss = Color(0xFF2F4A3A);
  static const forest = Color(0xFF1B322B);
  static const sage = Color(0xFFDCE4D3);
  static const sand = Color(0xFFF4F1EA);
  static const paper = Color(0xFFF9F8F3);
  static const line = Color(0xFFE2E3D9);
  static const field = Color(0xFFD9DDD0);
  static const ink = Color(0xFF1D241F);
  static const muted = Color(0xFF6B756D);
  static const amber = Color(0xFFC9822B);
  static const amberSoft = Color(0xFFF6E7D2);
}

/// Display type used by the catalog cover ("My collection").
const displayFont = TextStyle(
  fontFamily: 'Georgia',
  fontFamilyFallback: ['serif'],
  color: AppColors.ink,
  height: 1.05,
);

/// One radius system: 12 for controls, 14 for cards, 18 for banners.
abstract final class AppRadius {
  static final control = BorderRadius.circular(12);
  static final card = BorderRadius.circular(14);
  static final banner = BorderRadius.circular(18);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.moss,
    primary: AppColors.moss,
    surface: AppColors.paper,
    onSurface: AppColors.ink,
  );
  OutlineInputBorder outline(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: AppRadius.control,
        borderSide: BorderSide(color: color, width: width),
      );
  final controlShape = RoundedRectangleBorder(borderRadius: AppRadius.control);
  const buttonText = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.paper,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.7,
        color: AppColors.ink,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: const TextStyle(color: AppColors.muted),
      floatingLabelStyle: const TextStyle(color: AppColors.moss, fontWeight: FontWeight.w600),
      prefixIconColor: AppColors.muted,
      suffixIconColor: AppColors.muted,
      border: outline(AppColors.field),
      enabledBorder: outline(AppColors.field),
      focusedBorder: outline(AppColors.moss, 1.6),
      errorBorder: outline(scheme.error),
      focusedErrorBorder: outline(scheme.error, 1.6),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: controlShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: controlShape,
        foregroundColor: AppColors.ink,
        backgroundColor: Colors.white,
        side: const BorderSide(color: AppColors.field),
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.moss, textStyle: buttonText),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: AppColors.moss,
      side: const BorderSide(color: AppColors.field),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.control),
      showCheckmark: false,
      labelStyle: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.ink),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.banner),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.forest,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.control),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: Colors.white,
        selectedBackgroundColor: AppColors.sage,
        selectedForegroundColor: AppColors.moss,
        side: const BorderSide(color: AppColors.field),
        shape: controlShape,
        minimumSize: const Size(0, 48),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line),
  );
}
