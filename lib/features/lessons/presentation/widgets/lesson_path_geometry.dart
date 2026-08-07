import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Геометрия извилистой тропинки (бесшовная по вертикали).
///
/// `u = 0` — верх тайла, `u = 1` — низ. На стыках `pathX(0) == pathX(1)`.
///
/// Островки ставятся в те же точки, что и центр линии тропы в [ModulePathPainter]:
/// слот `(i + 0.5) / nodesPerTile` внутри тайла — без растягивания по всей
/// высоте карты, чтобы фазы волны совпадали во всех модулях.
abstract final class LessonPathGeometry {
  /// Нормализованная X-координата центра тропы.
  static double pathX(double u) {
    final t = u.clamp(0.0, 1.0);
    return 0.50 +
        0.26 * math.sin(2 * math.pi * t) +
        0.06 * math.sin(4 * math.pi * t);
  }

  /// Точка на тропе в пикселях тайла.
  static Offset point(Size size, double u) {
    return Offset(pathX(u) * size.width, u * size.height);
  }

  /// Абсолютные позиции узлов вдоль бесшовной многотайловой тропы.
  ///
  /// Индекс `i = 0` — старт у низа карты; далее вверх с шагом слота тайла.
  static List<Offset> islandPositions({
    required int count,
    required int tileCount,
    required double tileWidth,
    required double tileHeight,
    int nodesPerTile = 5,
  }) {
    if (count <= 0) {
      return const [];
    }

    final slots = math.max(1, nodesPerTile);
    final slotHeight = tileHeight / slots;
    final totalHeight = tileCount * tileHeight;
    final positions = <Offset>[];

    for (var i = 0; i < count; i++) {
      // Центр слота снизу вверх — совпадает с линией тропы в painter.
      final yFromBottom = (i + 0.5) * slotHeight;
      final y = totalHeight - yFromBottom;
      final u = _localU(y, tileHeight);
      positions.add(Offset(pathX(u) * tileWidth, y));
    }

    return positions;
  }

  /// Локальный параметр `u` внутри тайла для абсолютной Y (от верха контента).
  static double _localU(double y, double tileHeight) {
    if (tileHeight <= 0) {
      return 0;
    }
    var local = y % tileHeight;
    if (local < 0) {
      local += tileHeight;
    }
    // На стыке тайлов `%` даёт 0 — это верх нижнего тайла (`u = 0`),
    // что совпадает с `pathX(1)` верхнего из‑за бесшовности.
    return local / tileHeight;
  }

  /// Сколько тайлов нужно под [lessonCount] узлов.
  static int tileCountFor(int lessonCount, {int nodesPerTile = 5}) {
    if (lessonCount <= 0) {
      return 1;
    }
    return math.max(1, (lessonCount / nodesPerTile).ceil());
  }
}
