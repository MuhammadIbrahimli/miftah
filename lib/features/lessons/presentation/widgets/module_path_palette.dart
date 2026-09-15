import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Единая палитра тропинки уроков для всех модулей.
///
/// Тёплый пустынный крем / светло-коричневый песок.
/// Фон и островки общие; модули отличаются только тематическим декором.
abstract final class ModulePathPalette {
  /// Светлый песок.
  static const Color groundLight = Color(0xFFF6D89A);

  /// Средний песочный тон.
  static const Color groundMid = Color(0xFFE2C898);

  /// Более насыщенный песок для глубины (бесшовный градиент).
  static const Color groundDeep = Color(0xFFD0AE78);

  /// Заливка тропинки — тёплый крем, не белый.
  static const Color pathFill = Color(0xFFF7E8C8);

  /// Край тропинки.
  static const Color pathEdge = Color(0xFFC9A878);

  /// Пунктир по центру тропы.
  static const Color pathDash = Color(0xFF8B6914);

  /// Мягкие дюны.
  static const Color hill = Color(0x44A88840);

  /// Второй слой дюн.
  static const Color hillSoft = Color(0x338B6914);

  /// Декор: тёмно-коричневый / лесной.
  static const Color decorDark = Color(0xFF5C4030);

  /// Декор: тёплый оливково-песочный.
  static const Color decorMid = Color(0xFF8B7340);

  /// Декор: тёплый золотой акцент.
  static Color get decorGold => AppColors.secondary;

  /// Декор: мягкий купол / вода.
  static const Color decorCool = Color(0xFF4AA3C4);

  /// Пройденный островок.
  static const Color islandCompleted = Color(0xFFF0C01A);

  /// Текущий островок.
  static const Color islandCurrent = AppColors.success;

  /// Заблокированный островок.
  static const Color islandLocked = Color(0xFFD4C4A0);

  /// Подложка под картой / пустое состояние.
  static const Color fallback = groundMid;
}

/// Тематический набор декораций на общем фоне тропинки.
enum ModulePathTheme {
  /// Алфавит — книга, перо, буквы.
  alphabet,

  /// Суры — мечеть, мусхаф, полумесяц.
  surahs,

  /// Истории пророков — шатёр, ковчег, посох.
  prophets,

  /// Азкары — ладони, чётки, фонарь (без луны/звёзд).
  dua,

  /// Имена Бога — фонари и звёзды.
  godNames,
}
