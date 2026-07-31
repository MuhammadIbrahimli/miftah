import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_radius.dart';
import 'app_spacing.dart';

/// Цветовые токены приложения Miftah.
abstract final class AppColors {
  static const Color primary = Color(0xFF2D6A4F);
  static const Color primaryLight = Color(0xFFD8F0E1);
  static const Color secondary = Color(0xFFE8A93B);
  static const Color background = Color(0xFFF7FBF8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1A2E25);
  static const Color textSecondary = Color(0xFF5A7A6A);

  /// Фон полей ввода и мягких панелей.
  static const Color inputFill = Color(0xFFF0F7F4);
  static const Color success = Color(0xFF52B788);
  static const Color error = Color(0xFFE07856);
  static const Color border = Color(0xFFE3EDE7);
}

/// Возвращает основную [ThemeData] приложения Miftah.
///
/// Использует Material 3 с цветовой схемой на основе [AppColors.primary].
/// Шрифт UI — Nunito (Google Fonts), арабские шрифты подключаются
/// отдельно через [arabicTextStyle] и [arabicLargeTextStyle].
ThemeData buildAppTheme() {
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.primary,
        onPrimary: AppColors.surface,
        primaryContainer: AppColors.primaryLight,
        onPrimaryContainer: AppColors.textPrimary,
        secondary: AppColors.secondary,
        onSecondary: AppColors.surface,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
        onError: AppColors.surface,
        outline: AppColors.border,
        surfaceContainerHighest: AppColors.background,
      );

  final baseTextTheme = GoogleFonts.nunitoTextTheme().copyWith(
    // Заголовки — минимум 24sp для детской аудитории
    displayLarge: GoogleFonts.nunito(
      fontSize: 40,
      fontWeight: FontWeight.w800,
      color: AppColors.textPrimary,
    ),
    displayMedium: GoogleFonts.nunito(
      fontSize: 34,
      fontWeight: FontWeight.w800,
      color: AppColors.textPrimary,
    ),
    displaySmall: GoogleFonts.nunito(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
    headlineLarge: GoogleFonts.nunito(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
    headlineMedium: GoogleFonts.nunito(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
    headlineSmall: GoogleFonts.nunito(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
    titleLarge: GoogleFonts.nunito(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
    titleMedium: GoogleFonts.nunito(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
    titleSmall: GoogleFonts.nunito(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.textSecondary,
    ),
    // Body — минимум 16sp
    bodyLarge: GoogleFonts.nunito(
      fontSize: 18,
      fontWeight: FontWeight.w500,
      color: AppColors.textPrimary,
    ),
    bodyMedium: GoogleFonts.nunito(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: AppColors.textPrimary,
    ),
    bodySmall: GoogleFonts.nunito(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppColors.textSecondary,
    ),
    labelLarge: GoogleFonts.nunito(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
    labelMedium: GoogleFonts.nunito(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: AppColors.textSecondary,
    ),
    labelSmall: GoogleFonts.nunito(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: AppColors.textSecondary,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.background,
    textTheme: baseTextTheme,

    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: GoogleFonts.nunito(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    ),

    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.cardBorderRadius,
        side: BorderSide(color: AppColors.border),
      ),
      margin: const EdgeInsets.all(AppSpacing.xs),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.surface,
        minimumSize: const Size.fromHeight(52),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.buttonBorderRadius,
        ),
        textStyle: GoogleFonts.nunito(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        elevation: 0,
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size.fromHeight(52),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.buttonBorderRadius,
        ),
        side: const BorderSide(color: AppColors.primary, width: 2),
        textStyle: GoogleFonts.nunito(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: GoogleFonts.nunito(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.s + AppSpacing.xs,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      hintStyle: GoogleFonts.nunito(
        fontSize: 16,
        color: AppColors.textSecondary,
      ),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: AppColors.primaryLight,
      labelStyle: GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.primary,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      side: BorderSide.none,
    ),

    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: AppSpacing.m,
    ),

    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.textPrimary,
      contentTextStyle: GoogleFonts.nunito(
        fontSize: 14,
        color: AppColors.surface,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

/// [TextStyle] для арабских текстов аятов и дуа (шрифт Amiri).
///
/// Используй для отображения аятов Корана и текстов дуа.
TextStyle arabicTextStyle({
  double fontSize = 24,
  FontWeight fontWeight = FontWeight.w400,
  Color color = AppColors.textPrimary,
}) {
  return GoogleFonts.amiri(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
  );
}

/// [TextStyle] для крупных арабских букв при обучении алфавиту (шрифт Lateef).
///
/// Используй для отображения отдельных букв арабского алфавита.
TextStyle arabicLargeTextStyle({
  double fontSize = 80,
  FontWeight fontWeight = FontWeight.w700,
  Color color = AppColors.textPrimary,
}) {
  return GoogleFonts.lateef(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
  );
}
