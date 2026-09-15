import 'package:flutter/material.dart';

import '../../../../core/theme/module_colors.dart';
import '../../../../shared/widgets/module_icons.dart';
import '../daily_goal.dart';
import '../hidden_modules.dart';
import 'module_summary.dart';

/// Узел «острова» на карте модулей.
@immutable
class MapIsland {
  /// Создаёт остров модуля.
  const MapIsland({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.totalStars,
    required this.earnedStars,
    required this.isLocked,
    required this.positionOffset,
    this.iconPath,
    this.fallbackIcon = Icons.school_rounded,
    this.isRecommended = false,
    this.dailyGoalComplete = false,
  });

  /// Идентификатор модуля (`alphabet`, `surahs`, …).
  final String id;

  /// Игровое название локации («Остров Букв»).
  final String title;

  /// Короткая подпись («Алфавит»).
  final String subtitle;

  /// Путь к PNG/SVG ассету; `null` — Material-иконка.
  final String? iconPath;

  /// Fallback-иконка, если ассет недоступен.
  final IconData fallbackIcon;

  /// Акцентный цвет острова.
  final Color accentColor;

  /// Максимум звёзд на локации (обычно 3).
  final int totalStars;

  /// Заработанные звёзды.
  final int earnedStars;

  /// Недоступный модуль (замок + полупрозрачность).
  final bool isLocked;

  /// Горизонтальный сдвиг от центра (−1 … 1), для серпантина.
  final double positionOffset;

  /// Модуль выбран как цель дня.
  final bool isRecommended;

  /// Цель дня по этому модулю выполнена.
  final bool dailyGoalComplete;

  /// Тег [Hero] для перелёта иконки на экран уроков.
  String get heroTag => heroTagFor(id);

  /// Стабильный [Hero]-тег по [moduleId].
  static String heroTagFor(String moduleId) => 'module-island-$moduleId';

  /// Собирает острова из сводок API с зигзаг-смещениями.
  static List<MapIsland> fromSummaries(
    List<ModuleSummary> modules, {
    String? preferredModuleId,
    bool dailyGoalComplete = false,
  }) {
    final sorted = visibleForChildUi(modules, (module) => module.id)
      ..sort((a, b) => a.order.compareTo(b.order));
    return [
      for (var i = 0; i < sorted.length; i++)
        _fromSummary(
          sorted[i],
          index: i,
          preferredModuleId: preferredModuleId,
          dailyGoalComplete: dailyGoalComplete,
        ),
    ];
  }

  static MapIsland _fromSummary(
    ModuleSummary module, {
    required int index,
    String? preferredModuleId,
    bool dailyGoalComplete = false,
  }) {
    final meta = _metaFor(module.id);
    final earned = _starsFromProgress(module);
    final recommended =
        preferredModuleId != null &&
        preferredModuleId.isNotEmpty &&
        moduleIdsMatch(preferredModuleId, module.id);

    return MapIsland(
      id: module.id,
      title: meta.title,
      subtitle: meta.subtitle,
      iconPath: ModuleIcons.assetFor(module.id),
      fallbackIcon: ModuleIcons.fallbackIconFor(module.id),
      accentColor: meta.accent,
      totalStars: 3,
      earnedStars: earned,
      // Пустые модули закрыты, кроме Сада Имён — его можно открыть без уроков.
      isLocked: module.totalLessons == 0 && module.id != 'god_names',
      positionOffset: _zigzagOffset(index),
      isRecommended: recommended,
      dailyGoalComplete: recommended && dailyGoalComplete,
    );
  }

  /// Чередование: слева → справа → чуть левее центра → справа.
  static double _zigzagOffset(int index) {
    const pattern = <double>[-0.78, 0.78, -0.42, 0.72];
    return pattern[index % pattern.length];
  }

  static int _starsFromProgress(ModuleSummary module) {
    if (module.totalLessons == 0 || module.completedLessons == 0) {
      return 0;
    }
    final fraction = module.progressFraction;
    if (fraction >= 1) {
      return 3;
    }
    if (fraction >= 2 / 3) {
      return 2;
    }
    return 1;
  }

  static ({String title, String subtitle, Color accent}) _metaFor(
    String moduleId,
  ) {
    return switch (moduleId) {
      'alphabet' => (
        title: 'Остров Букв',
        subtitle: 'Алфавит',
        accent: ModuleColors.alphabetAccent,
      ),
      'surahs' => (
        title: 'Сад Корана',
        subtitle: 'Суры',
        accent: ModuleColors.surahsAccent,
      ),
      'prophets' || 'stories' => (
        title: 'Оазис Историй',
        subtitle: 'Истории',
        accent: ModuleColors.storiesAccent,
      ),
      'dua' || 'duas' => (
        title: 'Родник Азкар',
        subtitle: 'Азкары',
        accent: ModuleColors.duaAccent,
      ),
      'god_names' => (
        title: 'Сад Имён',
        subtitle: 'Имена Аллаха',
        accent: ModuleColors.godNamesAccent,
      ),
      _ => (
        title: 'Новая земля',
        subtitle: 'Модуль',
        accent: ModuleIcons.accentColorFor(moduleId),
      ),
    };
  }
}
