import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../module_path_palette.dart';

/// Фон карты мира + мягкая тропинка между центрами островов.
class ModulesMapPathPainter extends CustomPainter {
  /// Создаёт painter для центров [islandCenters].
  const ModulesMapPathPainter({
    required this.islandCenters,
    this.blendTopColor = ModulePathPalette.groundLight,
    this.topBlendHeight = 20,
  });

  /// Центры островов сверху вниз.
  final List<Offset> islandCenters;

  /// Цвет плавного входа сверху (фон chrome / заголовка).
  final Color blendTopColor;

  /// Высота зоны мягкого перехода в песок (px).
  final double topBlendHeight;

  static const Color _pearl = Color(0xFFFFF8EC);
  static const Color _pearlEdge = Color(0xFFE0C48A);

  @override
  void paint(Canvas canvas, Size size) {
    _paintAtmosphere(canvas, size);
    _paintHills(canvas, size);
    _paintSoftDecor(canvas, size);
    if (islandCenters.length >= 2) {
      _paintTrail(canvas);
    }
  }

  void _paintAtmosphere(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final blendEnd = (topBlendHeight / size.height).clamp(0.04, 0.35);

    // Сплошная заливка без скруглений — края не «выпирают» другим цветом.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          [
            blendTopColor,
            Color.lerp(blendTopColor, ModulePathPalette.groundLight, 0.35)!,
            ModulePathPalette.groundLight,
            ModulePathPalette.groundMid,
            ModulePathPalette.groundDeep,
          ],
          [0, blendEnd * 0.55, blendEnd, 0.55, 1],
        ),
    );
  }

  void _paintHills(Canvas canvas, Size size) {
    final rnd = math.Random(21);
    final startY = topBlendHeight + 8;
    for (var i = 0; i < 8; i++) {
      final cy = startY + (size.height - startY) * (0.08 + i * 0.11);
      if (cy > size.height) {
        break;
      }
      final left = i.isEven;
      final cx = left
          ? size.width * (0.06 + rnd.nextDouble() * 0.16)
          : size.width * (0.78 + rnd.nextDouble() * 0.16);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width: size.width * (0.2 + rnd.nextDouble() * 0.1),
          height: 22 + rnd.nextDouble() * 14,
        ),
        Paint()..color = ModulePathPalette.hill,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + (left ? 8 : -8), cy + 6),
          width: size.width * 0.1,
          height: 12,
        ),
        Paint()..color = ModulePathPalette.hillSoft,
      );
    }
  }

  void _paintSoftDecor(Canvas canvas, Size size) {
    final rnd = math.Random(77);
    final speck = Paint()..color = const Color(0x33FFF0C8);
    final startY = topBlendHeight * 0.65;
    for (var i = 0; i < 36; i++) {
      final y = startY + rnd.nextDouble() * (size.height - startY);
      canvas.drawCircle(
        Offset(rnd.nextDouble() * size.width, y),
        1.0 + rnd.nextDouble() * 1.8,
        speck,
      );
    }

    for (var i = 0; i < 6; i++) {
      final y =
          topBlendHeight + (size.height - topBlendHeight) * (0.12 + i * 0.14);
      final left = i.isEven;
      final x = left ? size.width * 0.09 : size.width * 0.91;
      _drawTinyBush(canvas, Offset(x, y));
    }
  }

  void _drawTinyBush(Canvas canvas, Offset c) {
    final leaf = Paint()..color = const Color(0x447A9E6A);
    canvas.drawCircle(c, 11, leaf);
    canvas.drawCircle(c.translate(-7, 2), 8, leaf);
    canvas.drawCircle(c.translate(7, 2), 8, leaf);
  }

  void _paintTrail(Canvas canvas) {
    final path = _serpentinePath();
    if (path == null) {
      return;
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0x182F4F3E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = ModulePathPalette.pathEdge.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = ModulePathPalette.pathFill
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    for (final metric in path.computeMetrics()) {
      var d = 10.0;
      while (d < metric.length) {
        final pos = metric.getTangentForOffset(d)?.position;
        if (pos != null) {
          canvas.drawCircle(pos, 3.6, Paint()..color = _pearlEdge);
          canvas.drawCircle(pos, 2.4, Paint()..color = _pearl);
        }
        d += 18;
      }
    }
  }

  Path? _serpentinePath() {
    if (islandCenters.length < 2) {
      return null;
    }
    final path = Path()..moveTo(islandCenters.first.dx, islandCenters.first.dy);
    for (var i = 1; i < islandCenters.length; i++) {
      final a = islandCenters[i - 1];
      final b = islandCenters[i];
      final midY = (a.dy + b.dy) / 2;
      final swing = (i.isOdd ? 1.0 : -1.0) * 36;
      final c1 = Offset(a.dx + swing, midY - 8);
      final c2 = Offset(b.dx - swing, midY + 8);
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, b.dx, b.dy);
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant ModulesMapPathPainter oldDelegate) {
    if (oldDelegate.blendTopColor != blendTopColor ||
        oldDelegate.topBlendHeight != topBlendHeight) {
      return true;
    }
    if (oldDelegate.islandCenters.length != islandCenters.length) {
      return true;
    }
    for (var i = 0; i < islandCenters.length; i++) {
      if (oldDelegate.islandCenters[i] != islandCenters[i]) {
        return true;
      }
    }
    return false;
  }
}
