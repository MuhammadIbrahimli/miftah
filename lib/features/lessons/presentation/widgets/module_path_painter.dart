import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'lesson_path_geometry.dart';
import 'module_path_palette.dart';

/// Кэш растеризованных тайлов тропинки (одинаковые theme/index/size).
///
/// Тайлы содержат только грунт и декор — тропа рисуется отдельно
/// непрерывным [ContinuousModulePathPainter], чтобы не было швов.
abstract final class ModulePathTileCache {
  static final Map<String, ui.Picture> _pictures = <String, ui.Picture>{};

  /// Возвращает записанный [ui.Picture] тайла; рисует при первом запросе.
  static ui.Picture picture({
    required ModulePathTheme theme,
    required int tileIndex,
    required Size size,
  }) {
    final key =
        'decor-v2:${theme.index}:$tileIndex:${size.width.round()}x${size.height.round()}';
    final cached = _pictures[key];
    if (cached != null) {
      return cached;
    }

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    ModulePathPainter(tileIndex: tileIndex, theme: theme).paint(canvas, size);
    final picture = recorder.endRecording();
    _pictures[key] = picture;
    return picture;
  }

  /// Сбрасывает кэш (смена размера экрана / тесты).
  static void clear() => _pictures.clear();
}

/// Painter, рисующий тайл из [ModulePathTileCache] без повторной геометрии.
class CachedModulePathPainter extends CustomPainter {
  /// Создаёт кэширующий painter для [tileIndex] и [theme].
  const CachedModulePathPainter({required this.tileIndex, required this.theme});

  /// Индекс тайла снизу вверх (0 — старт).
  final int tileIndex;

  /// Тематический декор модуля.
  final ModulePathTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPicture(
      ModulePathTileCache.picture(
        theme: theme,
        tileIndex: tileIndex,
        size: size,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CachedModulePathPainter oldDelegate) {
    return oldDelegate.tileIndex != tileIndex || oldDelegate.theme != theme;
  }
}

/// Непрерывная тропа на всю высоту карты (без обрывов на стыках тайлов).
class ContinuousModulePathPainter extends CustomPainter {
  /// Создаёт painter сплошной тропы.
  ///
  /// [tileHeight] — высота одного тайла; фаза волны совпадает с
  /// [LessonPathGeometry.pathX] внутри тайла.
  const ContinuousModulePathPainter({required this.tileHeight});

  /// Высота тайла фона (период волны тропы).
  final double tileHeight;

  static const int _stepsPerTile = 40;
  static const Color _pathShadow = Color(0x142F4F3E);
  static const Color _pathShadowSoft = Color(0x1A2F4F3E);
  static const Color _pathHighlight = Color(0x55FFE8B8);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height <= 0 || size.width <= 0 || tileHeight <= 0) {
      return;
    }

    final tileCount = math.max(1, (size.height / tileHeight).round());
    final steps = _stepsPerTile * tileCount;
    final center = Path();

    for (var i = 0; i <= steps; i++) {
      final y = size.height * (i / steps);
      final u = (y % tileHeight) / tileHeight;
      final x = LessonPathGeometry.pathX(u) * size.width;
      if (i == 0) {
        center.moveTo(x, y);
      } else {
        center.lineTo(x, y);
      }
    }

    final pathWidth = size.width * 0.30;

    canvas.drawPath(
      center,
      Paint()
        ..color = _pathShadow
        ..style = PaintingStyle.stroke
        ..strokeWidth = pathWidth + 22
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      center,
      Paint()
        ..color = _pathShadowSoft
        ..style = PaintingStyle.stroke
        ..strokeWidth = pathWidth + 14
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      center,
      Paint()
        ..color = ModulePathPalette.pathEdge.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = pathWidth + 8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      center,
      Paint()
        ..color = ModulePathPalette.pathFill
        ..style = PaintingStyle.stroke
        ..strokeWidth = pathWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      center,
      Paint()
        ..color = _pathHighlight
        ..style = PaintingStyle.stroke
        ..strokeWidth = pathWidth * 0.32
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final dashes = Path();
    for (final metric in center.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        final next = math.min(d + 9, metric.length);
        dashes.addPath(metric.extractPath(d, next), Offset.zero);
        d = next + 7;
      }
    }
    canvas.drawPath(
      dashes,
      Paint()
        ..color = ModulePathPalette.pathDash.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant ContinuousModulePathPainter oldDelegate) {
    return oldDelegate.tileHeight != tileHeight;
  }
}

/// Единый фон тропинки: общий грунт и декор (без тропы).
///
/// Тропа рисуется [ContinuousModulePathPainter] поверх всех тайлов.
class ModulePathPainter extends CustomPainter {
  /// Создаёт painter тайла [tileIndex] для темы [theme].
  const ModulePathPainter({required this.tileIndex, required this.theme});

  /// Индекс тайла снизу вверх (0 — старт).
  final int tileIndex;

  /// Тематический декор модуля.
  final ModulePathTheme theme;

  static const Color _speck = Color(0x33FFF0C8);

  @override
  void paint(Canvas canvas, Size size) {
    _paintGround(canvas, size);
    _paintHills(canvas, size);
    _paintAmbient(canvas, size);
    _paintThemeDecor(canvas, size);
  }

  void _paintGround(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(0, size.height),
        const [
          ModulePathPalette.groundLight,
          ModulePathPalette.groundMid,
          ModulePathPalette.groundDeep,
          ModulePathPalette.groundMid,
          ModulePathPalette.groundLight,
        ],
        const [0, 0.25, 0.5, 0.75, 1],
      );
    canvas.drawRect(Offset.zero & size, paint);
  }

  void _paintHills(Canvas canvas, Size size) {
    final rnd = math.Random(tileIndex * 41 + 7);
    final hillPaint = Paint()..color = ModulePathPalette.hill;
    final softPaint = Paint()..color = ModulePathPalette.hillSoft;
    for (var i = 0; i < 5; i++) {
      final left = rnd.nextBool();
      final cx = left
          ? size.width * (0.07 + rnd.nextDouble() * 0.16)
          : size.width * (0.78 + rnd.nextDouble() * 0.15);
      final cy = size.height * (0.12 + i * 0.16 + rnd.nextDouble() * 0.04);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width: size.width * 0.26,
          height: size.height * 0.065,
        ),
        hillPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + 10, cy + 7),
          width: size.width * 0.14,
          height: size.height * 0.035,
        ),
        softPaint,
      );
    }
  }

  void _paintAmbient(Canvas canvas, Size size) {
    final rnd = math.Random(tileIndex * 911 + 19);
    final speck = Paint()..color = _speck;
    for (var i = 0; i < 28; i++) {
      canvas.drawCircle(
        Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height),
        1.0 + rnd.nextDouble() * 1.8,
        speck,
      );
    }

    for (var i = 0; i < 8; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height;
      if (!_awayFromPath(size, x, y, 0.2)) {
        continue;
      }
      _drawTinyFlower(
        canvas,
        Offset(x, y),
        rnd.nextBool()
            ? ModulePathPalette.decorGold
            : ModulePathPalette.decorMid,
      );
    }
  }

  bool _awayFromPath(Size size, double x, double y, double minFrac) {
    final pathCx = LessonPathGeometry.pathX(y / size.height) * size.width;
    return (x - pathCx).abs() >= size.width * minFrac;
  }

  void _paintThemeDecor(Canvas canvas, Size size) {
    switch (theme) {
      case ModulePathTheme.surahs:
        _paintSurahDecor(canvas, size);
      case ModulePathTheme.alphabet:
        _paintAlphabetDecor(canvas, size);
      case ModulePathTheme.prophets:
        _paintProphetsDecor(canvas, size);
      case ModulePathTheme.dua:
        _paintDuaDecor(canvas, size);
      case ModulePathTheme.godNames:
        _paintGodNamesDecor(canvas, size);
    }
  }

  // —— Суры (эталонный декор) ——

  void _paintSurahDecor(Canvas canvas, Size size) {
    if (tileIndex.isEven) {
      _drawMosque(canvas, Offset(size.width * 0.12, size.height * 0.38));
      _drawCrescent(canvas, Offset(size.width * 0.86, size.height * 0.15));
      _drawLantern(canvas, Offset(size.width * 0.88, size.height * 0.58));
      _drawMushaf(canvas, Offset(size.width * 0.14, size.height * 0.74));
    } else {
      _drawMosque(canvas, Offset(size.width * 0.86, size.height * 0.46));
      _drawCrescent(canvas, Offset(size.width * 0.14, size.height * 0.18));
      _drawLantern(canvas, Offset(size.width * 0.12, size.height * 0.56));
      _drawMushaf(canvas, Offset(size.width * 0.86, size.height * 0.76));
    }
  }

  void _drawMosque(Canvas canvas, Offset base) {
    canvas.drawOval(
      Rect.fromCenter(center: base.translate(0, 18), width: 64, height: 12),
      Paint()..color = const Color(0x182F4F3E),
    );

    final wall = Paint()..color = ModulePathPalette.decorDark;
    final soft = Paint()..color = ModulePathPalette.decorMid;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: base, width: 54, height: 34),
        const Radius.circular(4),
      ),
      wall,
    );

    for (final dx in [-14.0, 14.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: base.translate(dx, -2), width: 8, height: 12),
          const Radius.circular(4),
        ),
        Paint()..color = ModulePathPalette.decorCool.withValues(alpha: 0.85),
      );
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: base.translate(0, 6), width: 12, height: 18),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF1E3328),
    );

    canvas.drawArc(
      Rect.fromCenter(center: base.translate(0, -18), width: 42, height: 32),
      math.pi,
      math.pi,
      true,
      Paint()..color = ModulePathPalette.decorCool,
    );
    canvas.drawCircle(
      base.translate(0, -34),
      3,
      Paint()..color = ModulePathPalette.decorGold,
    );

    void minaret(double dx) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: base.translate(dx, -8), width: 7, height: 44),
          const Radius.circular(2),
        ),
        wall,
      );
      canvas.drawArc(
        Rect.fromCenter(center: base.translate(dx, -32), width: 14, height: 12),
        math.pi,
        math.pi,
        true,
        soft,
      );
      canvas.drawCircle(
        base.translate(dx, -40),
        2,
        Paint()..color = ModulePathPalette.decorGold,
      );
    }

    minaret(-28);
    minaret(28);
  }

  void _drawCrescent(Canvas canvas, Offset c) {
    canvas.drawCircle(
      c,
      22,
      Paint()..color = ModulePathPalette.decorGold.withValues(alpha: 0.2),
    );
    canvas.drawCircle(c, 17, Paint()..color = ModulePathPalette.decorGold);
    canvas.drawCircle(
      c.translate(6, -3),
      14,
      Paint()..color = ModulePathPalette.groundMid,
    );
    canvas.drawCircle(
      c.translate(22, -8),
      3.5,
      Paint()..color = ModulePathPalette.decorGold,
    );
  }

  void _drawLantern(Canvas canvas, Offset c) {
    canvas.drawCircle(
      c,
      16,
      Paint()..color = ModulePathPalette.decorGold.withValues(alpha: 0.22),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: 14, height: 18),
        const Radius.circular(4),
      ),
      Paint()..color = ModulePathPalette.decorGold,
    );
    canvas.drawLine(
      c.translate(0, -10),
      c.translate(0, -20),
      Paint()
        ..color = ModulePathPalette.decorDark
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      c.translate(0, -20),
      2.5,
      Paint()..color = ModulePathPalette.decorDark,
    );
  }

  /// Открытый мусхаф.
  void _drawMushaf(Canvas canvas, Offset c) {
    canvas.drawOval(
      Rect.fromCenter(center: c.translate(0, 10), width: 40, height: 10),
      Paint()..color = const Color(0x182F4F3E),
    );

    final page = Paint()..color = ModulePathPalette.pathFill;
    final cover = Paint()..color = ModulePathPalette.decorDark;

    final left = Path()
      ..moveTo(c.dx, c.dy)
      ..lineTo(c.dx - 22, c.dy - 4)
      ..lineTo(c.dx - 20, c.dy + 12)
      ..lineTo(c.dx, c.dy + 10)
      ..close();
    final right = Path()
      ..moveTo(c.dx, c.dy)
      ..lineTo(c.dx + 22, c.dy - 4)
      ..lineTo(c.dx + 20, c.dy + 12)
      ..lineTo(c.dx, c.dy + 10)
      ..close();

    canvas.drawPath(left, page);
    canvas.drawPath(right, page);
    canvas.drawPath(
      left,
      Paint()
        ..color = cover.color.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawPath(
      right,
      Paint()
        ..color = cover.color.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final line = Paint()
      ..color = ModulePathPalette.decorDark.withValues(alpha: 0.35)
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final dy = -1.0 + i * 4.0;
      canvas.drawLine(c.translate(-14, dy), c.translate(-4, dy), line);
      canvas.drawLine(c.translate(4, dy), c.translate(14, dy), line);
    }
  }

  // —— Алфавит ——

  void _paintAlphabetDecor(Canvas canvas, Size size) {
    if (tileIndex.isEven) {
      _drawOpenBook(canvas, Offset(size.width * 0.12, size.height * 0.36));
      _drawQuill(canvas, Offset(size.width * 0.86, size.height * 0.28));
      _drawLetterTile(
        canvas,
        Offset(size.width * 0.88, size.height * 0.62),
        'ا',
      );
      _drawLetterTile(
        canvas,
        Offset(size.width * 0.14, size.height * 0.72),
        'ب',
      );
    } else {
      _drawOpenBook(canvas, Offset(size.width * 0.86, size.height * 0.40));
      _drawQuill(canvas, Offset(size.width * 0.14, size.height * 0.26));
      _drawLetterTile(
        canvas,
        Offset(size.width * 0.12, size.height * 0.60),
        'ت',
      );
      _drawLetterTile(
        canvas,
        Offset(size.width * 0.86, size.height * 0.74),
        'ث',
      );
    }
  }

  void _drawOpenBook(Canvas canvas, Offset c) {
    _drawMushaf(canvas, c);
  }

  void _drawQuill(Canvas canvas, Offset c) {
    canvas.drawLine(
      c.translate(-8, 16),
      c.translate(10, -18),
      Paint()
        ..color = const Color(0xFF6B4A20)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    final tip = Path()
      ..moveTo(c.dx + 10, c.dy - 18)
      ..lineTo(c.dx + 18, c.dy - 10)
      ..lineTo(c.dx + 6, c.dy - 12)
      ..close();
    canvas.drawPath(tip, Paint()..color = ModulePathPalette.decorMid);
  }

  void _drawLetterTile(Canvas canvas, Offset c, String glyph) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: 36, height: 36),
        const Radius.circular(10),
      ),
      Paint()..color = ModulePathPalette.pathFill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: 36, height: 36),
        const Radius.circular(10),
      ),
      Paint()
        ..color = ModulePathPalette.decorDark.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final builder =
        ui.ParagraphBuilder(ui.ParagraphStyle(textAlign: TextAlign.center))
          ..pushStyle(
            ui.TextStyle(
              color: ModulePathPalette.decorDark,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          )
          ..addText(glyph);
    final paragraph = builder.build()
      ..layout(const ui.ParagraphConstraints(width: 36));
    canvas.drawParagraph(paragraph, c.translate(-18, -12));
  }

  // —— Пророки ——

  void _paintProphetsDecor(Canvas canvas, Size size) {
    if (tileIndex.isEven) {
      _drawTent(canvas, Offset(size.width * 0.12, size.height * 0.38));
      _drawBirds(canvas, Offset(size.width * 0.78, size.height * 0.16));
      _drawArk(canvas, Offset(size.width * 0.86, size.height * 0.64));
      _drawStaff(canvas, Offset(size.width * 0.14, size.height * 0.74));
    } else {
      _drawTent(canvas, Offset(size.width * 0.86, size.height * 0.36));
      _drawBirds(canvas, Offset(size.width * 0.20, size.height * 0.18));
      _drawArk(canvas, Offset(size.width * 0.14, size.height * 0.60));
      _drawStaff(canvas, Offset(size.width * 0.88, size.height * 0.76));
    }
  }

  void _drawTent(Canvas canvas, Offset base) {
    final tent = Path()
      ..moveTo(base.dx, base.dy - 28)
      ..lineTo(base.dx - 24, base.dy + 12)
      ..lineTo(base.dx + 24, base.dy + 12)
      ..close();
    canvas.drawPath(tent, Paint()..color = ModulePathPalette.decorDark);
    canvas.drawLine(
      base.translate(0, -28),
      base.translate(0, 12),
      Paint()
        ..color = const Color(0xFF1E3328)
        ..strokeWidth = 2,
    );
  }

  void _drawArk(Canvas canvas, Offset c) {
    final hull = Path()
      ..moveTo(c.dx - 22, c.dy)
      ..quadraticBezierTo(c.dx, c.dy + 14, c.dx + 22, c.dy)
      ..lineTo(c.dx + 18, c.dy - 6)
      ..lineTo(c.dx - 18, c.dy - 6)
      ..close();
    canvas.drawPath(hull, Paint()..color = ModulePathPalette.decorCool);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c.translate(0, -10), width: 20, height: 12),
        const Radius.circular(2),
      ),
      Paint()..color = ModulePathPalette.decorDark,
    );
  }

  void _drawBirds(Canvas canvas, Offset origin) {
    final paint = Paint()
      ..color = ModulePathPalette.decorDark.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    void bird(Offset c, double s) {
      final path = Path()
        ..moveTo(c.dx - 8 * s, c.dy)
        ..quadraticBezierTo(c.dx - 3 * s, c.dy - 6 * s, c.dx, c.dy)
        ..quadraticBezierTo(c.dx + 3 * s, c.dy - 6 * s, c.dx + 8 * s, c.dy);
      canvas.drawPath(path, paint);
    }

    bird(origin, 1);
    bird(origin.translate(18, -8), 0.75);
    bird(origin.translate(32, 4), 0.65);
  }

  void _drawStaff(Canvas canvas, Offset base) {
    canvas.drawLine(
      base,
      base.translate(4, -36),
      Paint()
        ..color = const Color(0xFF6B4A20)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      Rect.fromCenter(center: base.translate(10, -38), width: 16, height: 14),
      -0.2,
      math.pi * 1.2,
      false,
      Paint()
        ..color = const Color(0xFF6B4A20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  // —— Азкары ——

  void _paintDuaDecor(Canvas canvas, Size size) {
    if (tileIndex.isEven) {
      _drawLantern(canvas, Offset(size.width * 0.86, size.height * 0.18));
      _drawLantern(canvas, Offset(size.width * 0.12, size.height * 0.32));
      _drawBeads(canvas, Offset(size.width * 0.14, size.height * 0.68));
      _drawHands(canvas, Offset(size.width * 0.86, size.height * 0.72));
    } else {
      _drawLantern(canvas, Offset(size.width * 0.14, size.height * 0.20));
      _drawLantern(canvas, Offset(size.width * 0.88, size.height * 0.34));
      _drawBeads(canvas, Offset(size.width * 0.86, size.height * 0.64));
      _drawHands(canvas, Offset(size.width * 0.14, size.height * 0.74));
    }
  }

  void _paintGodNamesDecor(Canvas canvas, Size size) {
    if (tileIndex.isEven) {
      _drawLantern(canvas, Offset(size.width * 0.86, size.height * 0.16));
      _drawStar(canvas, Offset(size.width * 0.14, size.height * 0.24), 10);
      _drawStar(canvas, Offset(size.width * 0.88, size.height * 0.58), 7);
      _drawStar(canvas, Offset(size.width * 0.12, size.height * 0.72), 8);
    } else {
      _drawLantern(canvas, Offset(size.width * 0.14, size.height * 0.18));
      _drawStar(canvas, Offset(size.width * 0.86, size.height * 0.26), 10);
      _drawStar(canvas, Offset(size.width * 0.12, size.height * 0.56), 7);
      _drawStar(canvas, Offset(size.width * 0.88, size.height * 0.74), 8);
    }
  }

  void _drawStar(Canvas canvas, Offset c, double radius) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + i * math.pi / 5;
      final r = i.isEven ? radius : radius * 0.42;
      final point = Offset(c.dx + math.cos(angle) * r, c.dy + math.sin(angle) * r);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = ModulePathPalette.decorGold);
  }

  void _drawBeads(Canvas canvas, Offset c) {
    final bead = Paint()..color = ModulePathPalette.decorMid;
    final cord = Paint()
      ..color = ModulePathPalette.decorDark.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final arc = Path()
      ..moveTo(c.dx - 16, c.dy + 4)
      ..quadraticBezierTo(c.dx, c.dy - 18, c.dx + 16, c.dy + 4);
    canvas.drawPath(arc, cord);

    for (var i = 0; i < 7; i++) {
      final t = i / 6;
      final x = c.dx - 16 + 32 * t;
      final y = c.dy + 4 - 18 * math.sin(math.pi * t);
      canvas.drawCircle(Offset(x, y), 3.2, bead);
    }
    canvas.drawCircle(
      c.translate(0, 10),
      4.5,
      Paint()..color = ModulePathPalette.decorGold,
    );
  }

  void _drawHands(Canvas canvas, Offset c) {
    final paint = Paint()
      ..color = ModulePathPalette.decorDark.withValues(alpha: 0.75);

    void hand(Offset base, bool mirror) {
      final m = mirror ? -1.0 : 1.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: base.translate(m * 8, 0),
            width: 14,
            height: 18,
          ),
          const Radius.circular(5),
        ),
        paint,
      );
      for (var i = 0; i < 4; i++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: base.translate(m * (2.0 + i * 3.5), -14),
              width: 3.2,
              height: 10,
            ),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
    }

    hand(c.translate(-10, 0), false);
    hand(c.translate(10, 0), true);
    canvas.drawCircle(
      c.translate(0, -22),
      8,
      Paint()..color = ModulePathPalette.decorGold.withValues(alpha: 0.3),
    );
  }

  void _drawTinyFlower(Canvas canvas, Offset c, Color petal) {
    final p = Paint()..color = petal.withValues(alpha: 0.7);
    for (var i = 0; i < 5; i++) {
      final a = i * (2 * math.pi / 5);
      canvas.drawCircle(
        c.translate(math.cos(a) * 3.2, math.sin(a) * 3.2),
        2,
        p,
      );
    }
    canvas.drawCircle(c, 1.8, Paint()..color = ModulePathPalette.decorGold);
  }

  @override
  bool shouldRepaint(covariant ModulePathPainter oldDelegate) {
    return oldDelegate.tileIndex != tileIndex || oldDelegate.theme != theme;
  }
}
