import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Цветовая схема карточки модуля.
typedef ModuleColorScheme = ({Color bg, Color border, Color text});

/// Сочные акценты учебных модулей (не зависят от палитры «Мой стиль»).
abstract final class ModuleColors {
  /// Алфавит: лиственный зелёный.
  static const Color alphabetAccent = Color(0xFF1E7A45);

  /// Фон карточки алфавита.
  static const Color alphabetBg = Color(0xFFC8F5D8);

  /// Обводка карточки алфавита.
  static const Color alphabetBorder = Color(0xFF7ED9A4);

  /// Суры: тёплый мёд.
  static const Color surahsAccent = Color(0xFFC8880A);

  /// Текст сур на жёлтой подложке (контрастнее акцента).
  static const Color surahsText = Color(0xFF8A5A00);

  /// Фон карточки сур.
  static const Color surahsBg = Color(0xFFFFE8A8);

  /// Обводка карточки сур.
  static const Color surahsBorder = Color(0xFFF0C44A);

  /// Истории пророков: ясное небо.
  static const Color storiesAccent = Color(0xFF2E7AD1);

  /// Текст историй на голубой подложке.
  static const Color storiesText = Color(0xFF1A4A90);

  /// Фон карточки историй.
  static const Color storiesBg = Color(0xFFD2E8FF);

  /// Обводка карточки историй.
  static const Color storiesBorder = Color(0xFF8BB8F0);

  /// Азкары: яркий бирюзовый.
  static const Color duaAccent = Color(0xFF1A9A78);

  /// Текст азкар на мятной подложке.
  static const Color duaText = Color(0xFF0E6B52);

  /// Фон карточки азкар.
  static const Color duaBg = Color(0xFFC8F2E4);

  /// Обводка карточки азкар.
  static const Color duaBorder = Color(0xFF6FD4B4);

  /// Имена Аллаха: спокойная олива и старинная книга.
  static const Color godNamesAccent = Color(0xFF526D3A);

  /// Текст имён на оливковой подложке.
  static const Color godNamesText = Color(0xFF354A24);

  /// Фон карточки имён.
  static const Color godNamesBg = Color(0xFFEDF1D9);

  /// Обводка карточки имён.
  static const Color godNamesBorder = Color(0xFFB9C991);

  /// Акцент модуля для иконок, прогресса и островов.
  static Color accentFor(String moduleId) {
    return switch (moduleId) {
      'alphabet' => alphabetAccent,
      'surahs' => surahsAccent,
      'prophets' || 'stories' => storiesAccent,
      'dua' || 'duas' => duaAccent,
      'god_names' => godNamesAccent,
      _ => AppColors.primary,
    };
  }

  /// Палитра карточки модуля (фон / край / текст).
  static ModuleColorScheme schemeFor(String moduleId) {
    return switch (moduleId) {
      'alphabet' => (
        bg: alphabetBg,
        border: alphabetBorder,
        text: alphabetAccent,
      ),
      'surahs' => (bg: surahsBg, border: surahsBorder, text: surahsText),
      'prophets' ||
      'stories' => (bg: storiesBg, border: storiesBorder, text: storiesText),
      'dua' || 'duas' => (bg: duaBg, border: duaBorder, text: duaText),
      'god_names' => (
        bg: godNamesBg,
        border: godNamesBorder,
        text: godNamesText,
      ),
      _ => (
        bg: AppColors.primaryLight,
        border: AppColors.border,
        text: AppColors.primary,
      ),
    };
  }
}
