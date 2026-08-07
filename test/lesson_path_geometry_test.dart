import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/presentation/widgets/lesson_path_geometry.dart';

void main() {
  group('LessonPathGeometry', () {
    test('pathX бесшовен на стыках тайла', () {
      expect(
        LessonPathGeometry.pathX(0),
        closeTo(LessonPathGeometry.pathX(1), 1e-9),
      );
      expect(LessonPathGeometry.pathX(0), closeTo(0.5, 1e-9));
      // Производная тоже сходится — волна не «ломается» на шве.
      const eps = 1e-6;
      final d0 = (LessonPathGeometry.pathX(eps) - LessonPathGeometry.pathX(0)) /
          eps;
      final d1 = (LessonPathGeometry.pathX(1) - LessonPathGeometry.pathX(1 - eps)) /
          eps;
      expect(d0, closeTo(d1, 1e-4));
    });

    test('островковые X совпадают с центром тропы в тех же Y', () {
      const tileWidth = 390.0;
      const tileHeight = 740.0;
      const nodesPerTile = 5;
      const count = 12;
      final tileCount = LessonPathGeometry.tileCountFor(
        count,
        nodesPerTile: nodesPerTile,
      );

      final positions = LessonPathGeometry.islandPositions(
        count: count,
        tileCount: tileCount,
        tileWidth: tileWidth,
        tileHeight: tileHeight,
        nodesPerTile: nodesPerTile,
      );

      expect(positions, hasLength(count));

      for (final pos in positions) {
        final local = pos.dy % tileHeight;
        final u = local / tileHeight;
        final expectedX = LessonPathGeometry.pathX(u) * tileWidth;
        expect(pos.dx, closeTo(expectedX, 1e-9));
      }
    });

    test('слоты одинаковы для разного числа уроков (фаза волны)', () {
      const tileWidth = 390.0;
      const tileHeight = 740.0;
      const nodesPerTile = 5;

      Offset firstOf(int count) {
        final tileCount = LessonPathGeometry.tileCountFor(
          count,
          nodesPerTile: nodesPerTile,
        );
        return LessonPathGeometry.islandPositions(
          count: count,
          tileCount: tileCount,
          tileWidth: tileWidth,
          tileHeight: tileHeight,
          nodesPerTile: nodesPerTile,
        ).first;
      }

      // Старт пути (первый урок) в одной и той же фазе волны.
      expect(firstOf(3).dx, closeTo(firstOf(12).dx, 1e-9));
      expect(firstOf(3).dy % tileHeight, closeTo(firstOf(7).dy % tileHeight, 1e-9));
    });

    test('островковые Y идут снизу вверх с шагом слота', () {
      const tileHeight = 500.0;
      const nodesPerTile = 5;
      final positions = LessonPathGeometry.islandPositions(
        count: 4,
        tileCount: 1,
        tileWidth: 300,
        tileHeight: tileHeight,
        nodesPerTile: nodesPerTile,
      );

      final slot = tileHeight / nodesPerTile;
      for (var i = 0; i < positions.length - 1; i++) {
        expect(positions[i].dy - positions[i + 1].dy, closeTo(slot, 1e-9));
      }
    });
  });
}
