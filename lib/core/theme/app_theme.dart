import 'package:flutter/material.dart';

import '../../features/profiles/domain/style/child_palettes.dart';
import 'app_radius.dart';
import 'app_spacing.dart';

/// Цветовые токены Soft Storybook UI.
///
/// Значения берутся из активной [ChildPalette] ([bind]).
/// До вызова [bind] / без выбранного ребёнка — палитра [ChildPalette.olive].
abstract final class AppColors {
  static ChildPalette _palette = ChildPalette.olive;

  /// Привязывает токены к [palette] (вызывать из [buildAppTheme]).
  static void bind(ChildPalette palette) {
    _palette = palette;
  }

  /// Текущая привязанная палитра.
  static ChildPalette get palette => _palette;

  /// Яркий CTA — кнопки, навигация и акцентные иконки.
  static Color get primary => _palette.primary;

  /// Мягкий контейнер primary.
  static Color get primaryLight => _palette.primaryLight;

  /// Тёплый солнечный акцент — награды и звёзды.
  static Color get secondary => _palette.secondary;

  /// Фон экранов.
  static Color get background => _palette.background;

  /// Поверхности карточек.
  static Color get surface => _palette.surface;

  /// Основной текст.
  static Color get textPrimary => _palette.textPrimary;

  /// Вторичный текст.
  static Color get textSecondary => _palette.textSecondary;

  /// Фон полей ввода и мягких панелей.
  static Color get inputFill => _palette.inputFill;

  /// Обводки.
  static Color get border => _palette.border;

  /// Фон бейджа со звёздами / очками.
  static Color get starBadge => _palette.starBadge;

  /// Акцент стрика.
  static Color get streak => _palette.streak;

  /// Светлый фон soft-chip статистики.
  static Color get softChip => _palette.softChip;

  /// Успех — общий для всех палитр на MVP.
  static const Color success = Color(0xFF22A85A);

  /// Ошибка — общая для всех палитр на MVP.
  static const Color error = Color(0xFFE05C48);

  /// Приглушённый цвет заблокированных букв — общий на MVP.
  static const Color letterLocked = Color(0xFFC4B8A4);
}

/// ThemeExtension с токенами Miftah (удобно читать через [BuildContext]).
@immutable
class MiftahColors extends ThemeExtension<MiftahColors> {
  /// Создаёт набор токенов темы.
  const MiftahColors({
    required this.paletteId,
    required this.primary,
    required this.primaryLight,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.inputFill,
    required this.border,
    required this.starBadge,
    required this.streak,
    required this.softChip,
    this.success = AppColors.success,
    this.error = AppColors.error,
    this.letterLocked = AppColors.letterLocked,
  });

  /// Собирает extension из [ChildPalette].
  factory MiftahColors.fromPalette(ChildPalette palette) {
    return MiftahColors(
      paletteId: palette.id.apiId,
      primary: palette.primary,
      primaryLight: palette.primaryLight,
      secondary: palette.secondary,
      background: palette.background,
      surface: palette.surface,
      textPrimary: palette.textPrimary,
      textSecondary: palette.textSecondary,
      inputFill: palette.inputFill,
      border: palette.border,
      starBadge: palette.starBadge,
      streak: palette.streak,
      softChip: palette.softChip,
    );
  }

  /// Дефолтная олива.
  static final olive = MiftahColors.fromPalette(ChildPalette.olive);

  /// Id палитры (`olive`, `sky`, …).
  final String paletteId;

  final Color primary;
  final Color primaryLight;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color inputFill;
  final Color border;
  final Color starBadge;
  final Color streak;
  final Color softChip;
  final Color success;
  final Color error;
  final Color letterLocked;

  @override
  MiftahColors copyWith({
    String? paletteId,
    Color? primary,
    Color? primaryLight,
    Color? secondary,
    Color? background,
    Color? surface,
    Color? textPrimary,
    Color? textSecondary,
    Color? inputFill,
    Color? border,
    Color? starBadge,
    Color? streak,
    Color? softChip,
    Color? success,
    Color? error,
    Color? letterLocked,
  }) {
    return MiftahColors(
      paletteId: paletteId ?? this.paletteId,
      primary: primary ?? this.primary,
      primaryLight: primaryLight ?? this.primaryLight,
      secondary: secondary ?? this.secondary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      inputFill: inputFill ?? this.inputFill,
      border: border ?? this.border,
      starBadge: starBadge ?? this.starBadge,
      streak: streak ?? this.streak,
      softChip: softChip ?? this.softChip,
      success: success ?? this.success,
      error: error ?? this.error,
      letterLocked: letterLocked ?? this.letterLocked,
    );
  }

  @override
  MiftahColors lerp(ThemeExtension<MiftahColors>? other, double t) {
    if (other is! MiftahColors) {
      return this;
    }
    if (t < 0.5) {
      return this;
    }
    return other;
  }
}

/// Доступ к [MiftahColors] из контекста.
extension MiftahColorsX on BuildContext {
  /// Токены текущей темы; fallback — олива.
  MiftahColors get miftahColors =>
      Theme.of(this).extension<MiftahColors>() ?? MiftahColors.olive;
}

final Map<String, ThemeData> _appThemeCache = <String, ThemeData>{};

/// Возвращает основную [ThemeData] приложения Miftah.
///
/// Использует Material 3 с цветовой схемой на основе [palette].
/// Шрифт UI — Fredoka (Google Fonts); storybook-заголовки — Literata.
/// Арабские шрифты подключаются через [arabicTextStyle] и [arabicLargeTextStyle].
ThemeData buildAppTheme({ChildPalette palette = ChildPalette.olive}) {
  AppColors.bind(palette);
  final cacheKey = palette.id.apiId;
  final cached = _appThemeCache[cacheKey];
  if (cached != null) {
    return cached;
  }
  final tokens = MiftahColors.fromPalette(palette);

  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: palette.primary,
        brightness: Brightness.light,
      ).copyWith(
        primary: palette.primary,
        onPrimary: palette.surface,
        primaryContainer: palette.primaryLight,
        onPrimaryContainer: palette.textPrimary,
        secondary: palette.secondary,
        onSecondary: palette.surface,
        surface: palette.surface,
        onSurface: palette.textPrimary,
        error: AppColors.error,
        onError: palette.surface,
        outline: palette.border,
        surfaceContainerHighest: palette.background,
      );

  final baseTextTheme = ThemeData.light().textTheme
      .apply(fontFamily: 'Fredoka')
      .copyWith(
        displayLarge: TextStyle(
          fontFamily: 'Literata',
          fontSize: 40,
          fontWeight: FontWeight.w700,
          color: palette.textPrimary,
        ),
        displayMedium: TextStyle(
          fontFamily: 'Literata',
          fontSize: 34,
          fontWeight: FontWeight.w700,
          color: palette.textPrimary,
        ),
        displaySmall: TextStyle(
          fontFamily: 'Literata',
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: palette.textPrimary,
        ),
        headlineLarge: TextStyle(
          fontFamily: 'Literata',
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: palette.textPrimary,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Literata',
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: palette.textPrimary,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'Literata',
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: palette.textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Literata',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: palette.textPrimary,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: palette.textPrimary,
        ),
        titleSmall: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: palette.textSecondary,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: palette.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: palette.textPrimary,
        ),
        bodySmall: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: palette.textSecondary,
        ),
        labelLarge: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: palette.textPrimary,
        ),
        labelMedium: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: palette.textSecondary,
        ),
        labelSmall: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: palette.textSecondary,
        ),
      );

  final theme = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: palette.background,
    textTheme: baseTextTheme,
    extensions: [tokens],
    appBarTheme: AppBarTheme(
      backgroundColor: palette.surface,
      foregroundColor: palette.textPrimary,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        fontFamily: 'Literata',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: palette.textPrimary,
      ),
    ),
    cardTheme: CardThemeData(
      color: palette.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardBorderRadius,
        side: BorderSide(color: palette.border),
      ),
      margin: const EdgeInsets.all(AppSpacing.xs),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: palette.primary,
        foregroundColor: palette.surface,
        minimumSize: const Size.fromHeight(52),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.buttonBorderRadius,
        ),
        textStyle: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.primary,
        minimumSize: const Size.fromHeight(52),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.buttonBorderRadius,
        ),
        side: BorderSide(color: palette.primary, width: 2),
        textStyle: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: palette.primary,
        textStyle: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.s + AppSpacing.xs,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        borderSide: BorderSide(color: palette.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        borderSide: BorderSide(color: palette.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        borderSide: BorderSide(color: palette.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      hintStyle: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 16,
        color: palette.textSecondary,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: palette.primaryLight,
      labelStyle: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: palette.primary,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      side: BorderSide.none,
    ),
    dividerTheme: DividerThemeData(
      color: palette.border,
      thickness: 1,
      space: AppSpacing.m,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: palette.textPrimary,
      contentTextStyle: TextStyle(
        fontFamily: 'Fredoka',
        fontSize: 14,
        color: palette.surface,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      behavior: SnackBarBehavior.floating,
    ),
  );
  _appThemeCache[cacheKey] = theme;
  return theme;
}

/// [TextStyle] для арабских текстов аятов и азкар (шрифт Amiri).
///
/// Используй для отображения аятов Корана и текстов азкар.
TextStyle arabicTextStyle({
  double fontSize = 24,
  FontWeight fontWeight = FontWeight.w400,
  Color? color,
}) {
  return TextStyle(
    fontFamily: 'Amiri',
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color ?? AppColors.textPrimary,
  );
}

/// [TextStyle] для крупных арабских букв при обучении алфавиту (шрифт Lateef).
///
/// Используй для отображения отдельных букв арабского алфавита.
TextStyle arabicLargeTextStyle({
  double fontSize = 80,
  FontWeight fontWeight = FontWeight.w700,
  Color? color,
}) {
  return TextStyle(
    fontFamily: 'Lateef',
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color ?? AppColors.textPrimary,
  );
}
