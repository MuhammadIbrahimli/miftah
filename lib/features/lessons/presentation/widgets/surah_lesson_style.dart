import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/module_colors.dart';

/// Акценты урока суры — тёплый мёд / страница мусхафа.
abstract final class SurahLessonColors {
  /// Медовый акцент заголовков и бейджей.
  static const Color accent = ModuleColors.surahsAccent;

  /// Мягкая заливка неактивных карточек и чипов.
  static const Color accentSoft = Color(0xFFFFF3D0);

  /// Обводка карточек в покое.
  static const Color accentBorder = ModuleColors.surahsBorder;

  /// Страница урока — следует активной палитре ребёнка.
  static Color get page => AppColors.background;

  /// Фон активной карточки (караоке): золотисто-зелёный.
  static const Color karaokeFill = Color(0xFFD4F0A8);

  /// Рамка активной карточки.
  static const Color karaokeBorder = Color(0xFFC4B05A);

  /// Золото «заслуженной» звезды прогресса.
  static const Color starGold = Color(0xFFF0C01A);

  /// Живой розовый микрофон во время записи — не цвет ошибки.
  static const Color recording = Color(0xFFE56B78);

  /// Мягкая заливка записи.
  static const Color recordingSoft = Color(0xFFFFE4E8);

  /// Обводка карточки и кнопки при записи.
  static const Color recordingBorder = Color(0xFFF3A4AD);

  /// Радиус карточки аята.
  static const double ayahCardRadius = 20;
}
