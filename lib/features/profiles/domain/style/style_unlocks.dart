import '../models/child.dart';
import 'avatar_frames.dart';
import 'child_palettes.dart';

/// Условие открытия палитры или рамки.
class StyleUnlockRequirement {
  /// Создаёт условие unlock.
  const StyleUnlockRequirement({this.minPoints = 0, this.minStreak = 0});

  /// Достаточно набрать столько очков.
  final int minPoints;

  /// Или поддерживать столько дней streak.
  final int minStreak;

  /// Выполнено ли условие (очки **или** streak, если оба заданы).
  bool isMet({required int points, required int streak}) {
    if (minPoints == 0 && minStreak == 0) {
      return true;
    }
    final byPoints = minPoints > 0 && points >= minPoints;
    final byStreak = minStreak > 0 && streak >= minStreak;
    if (minPoints > 0 && minStreak > 0) {
      return byPoints || byStreak;
    }
    if (minPoints > 0) {
      return byPoints;
    }
    return byStreak;
  }

  /// Короткая подпись для UI («25 очков или 2 дня подряд»).
  String hintLabel() {
    if (minPoints > 0 && minStreak > 0) {
      return '$minPoints очков или $minStreak ${_dayWord(minStreak)} подряд';
    }
    if (minPoints > 0) {
      return '$minPoints очков';
    }
    if (minStreak > 0) {
      return '$minStreak ${_dayWord(minStreak)} подряд';
    }
    return '';
  }
}

/// Проверка unlock для текущего профиля ребёнка.
class StyleUnlockAccess {
  /// Создаёт доступ по очкам/streak и активному стилю.
  const StyleUnlockAccess({
    required this.points,
    required this.streak,
    required this.activePaletteId,
    required this.activeFrameId,
  });

  /// Фабрика из [Child].
  factory StyleUnlockAccess.fromChild(Child child) {
    return StyleUnlockAccess(
      points: child.totalPoints,
      streak: child.currentStreak,
      activePaletteId: resolveChildPaletteId(child.paletteId),
      activeFrameId: resolveAvatarFrameId(child.avatarFrameId),
    );
  }

  /// Очки ребёнка.
  final int points;

  /// Текущий streak.
  final int streak;

  /// Уже выбранная палитра (остаётся доступной).
  final ChildPaletteId activePaletteId;

  /// Уже выбранная рамка (остаётся доступной).
  final AvatarFrameId activeFrameId;

  /// Можно выбрать палитру [id].
  bool canSelectPalette(ChildPaletteId id) {
    if (id == activePaletteId) {
      return true;
    }
    return paletteUnlockRequirement(id).isMet(points: points, streak: streak);
  }

  /// Можно выбрать рамку [id].
  bool canSelectFrame(AvatarFrameId id) {
    if (id == activeFrameId) {
      return true;
    }
    return frameUnlockRequirement(id).isMet(points: points, streak: streak);
  }

  /// Подсказка, как открыть палитру.
  String paletteUnlockHint(ChildPaletteId id) =>
      '«${ChildPalette.of(id).label}»: ${paletteUnlockRequirement(id).hintLabel()}';

  /// Подсказка, как открыть рамку.
  String frameUnlockHint(AvatarFrameId id) =>
      '«${AvatarFrame.of(id).label}»: ${frameUnlockRequirement(id).hintLabel()}';
}

/// Условие unlock для палитры.
StyleUnlockRequirement paletteUnlockRequirement(ChildPaletteId id) =>
    _paletteUnlocks[id] ?? const StyleUnlockRequirement();

/// Условие unlock для рамки.
StyleUnlockRequirement frameUnlockRequirement(AvatarFrameId id) =>
    _frameUnlocks[id] ?? const StyleUnlockRequirement();

const _paletteUnlocks = <ChildPaletteId, StyleUnlockRequirement>{
  ChildPaletteId.olive: StyleUnlockRequirement(),
  ChildPaletteId.sky: StyleUnlockRequirement(minPoints: 25, minStreak: 2),
  ChildPaletteId.sand: StyleUnlockRequirement(minPoints: 50),
  ChildPaletteId.lavender: StyleUnlockRequirement(minPoints: 75, minStreak: 5),
  ChildPaletteId.rose: StyleUnlockRequirement(minPoints: 120, minStreak: 7),
};

const _frameUnlocks = <AvatarFrameId, StyleUnlockRequirement>{
  AvatarFrameId.plain: StyleUnlockRequirement(),
  AvatarFrameId.star: StyleUnlockRequirement(minPoints: 30, minStreak: 3),
  AvatarFrameId.ornament: StyleUnlockRequirement(minPoints: 60, minStreak: 5),
};

String _dayWord(int days) {
  final mod10 = days % 10;
  final mod100 = days % 100;
  if (mod10 == 1 && mod100 != 11) {
    return 'день';
  }
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return 'дня';
  }
  return 'дней';
}
