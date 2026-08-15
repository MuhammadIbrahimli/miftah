import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Пути и fallback-иконки модулей обучения.
abstract final class ModuleIcons {
  /// PNG-глиф модуля по [moduleId], или `null` если нет ассета.
  static String? assetFor(String moduleId) {
    return switch (moduleId) {
      'alphabet' => 'assets/images/modules/alphabet.png',
      'surahs' => 'assets/images/modules/surahs.png',
      'prophets' || 'stories' => 'assets/images/modules/prophets.png',
      'dua' || 'duas' => 'assets/images/modules/dua.png',
      _ => null,
    };
  }

  /// Material-fallback, если ассет недоступен.
  static IconData fallbackIconFor(String moduleId) {
    return switch (moduleId) {
      'alphabet' => Icons.abc_rounded,
      'surahs' => Icons.menu_book_rounded,
      'prophets' || 'stories' => Icons.auto_stories_rounded,
      'dua' || 'duas' => Icons.volunteer_activism_rounded,
      _ => Icons.school_rounded,
    };
  }

  /// Акцентный цвет модуля (текст / прогресс).
  static Color accentColorFor(String moduleId) {
    return switch (moduleId) {
      'alphabet' => AppColors.primary,
      'surahs' => const Color(0xFF8B6000),
      'prophets' || 'stories' => const Color(0xFF1A4080),
      'dua' || 'duas' => const Color(0xFF2C6A5A),
      _ => AppColors.primary,
    };
  }

  /// Фон плитки иконки, если PNG содержит «бумажный» квадрат.
  ///
  /// Возвращает `null` — использовать фон карточки модуля.
  static Color? iconTileBackgroundFor(String moduleId) {
    return switch (moduleId) {
      'dua' || 'duas' => AppColors.background,
      _ => null,
    };
  }
}
