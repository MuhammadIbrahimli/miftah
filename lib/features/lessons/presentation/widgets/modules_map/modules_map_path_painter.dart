import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'modules_map_palette.dart';

/// Фон карты мира + мягкая тропинка между центрами островов.
class ModulesMapPathPainter extends CustomPainter {
  /// Создаёт painter для центров [islandCenters].
  const ModulesMapPathPainter({
    required this.islandCenters,
    this.blendTopColor = ModulesMapPalette.horizon,
    this.topBlendHeight = 20,
  });

  /// Центры островов сверху вниз.
  final List<Offset> islandCenters;

  /// Цвет плавного входа сверху (фон chrome / заголовка).
  final Color blendTopColor;

  /// Высота зоны мягкого перехода в песок (px).
  final double topBlendHeight;

  @override
  void paint(Canvas canvas, Size size) {
    _paintAtmosphere(canvas, size);
    _paintWaves(canvas, size);
    _paintMarineLife(canvas, size);
    if (islandCenters.length >= 2) {
      _paintTrail(canvas);
    }
  }

  void _paintAtmosphere(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final blendEnd = (topBlendHeight / size.height).clamp(0.04, 0.35);

    // Сплошная заливка без скруглений — край под шапкой остаётся бесшовным.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          [
            blendTopColor,
            Color.lerp(blendTopColor, ModulesMapPalette.horizon, 0.72)!,
            ModulesMapPalette.horizon,
            ModulesMapPalette.oceanSurface,
            ModulesMapPalette.oceanDeep,
          ],
          [0, blendEnd * 0.55, blendEnd, 0.55, 1],
        ),
    );
  }

  void _paintWaves(Canvas canvas, Size size) {
    final bands = <({double y, double amplitude, double phase, Color color})>[
      (y: size.height * 0.11, amplitude: 3.0, phase: 0.0, color: ModulesMapPalette.waveLight),
      (y: size.height * 0.27, amplitude: 4.2, phase: 1.7, color: ModulesMapPalette.waveDeep),
      (y: size.height * 0.45, amplitude: 3.4, phase: 2.4, color: ModulesMapPalette.waveLight),
      (y: size.height * 0.66, amplitude: 4.6, phase: 0.8, color: ModulesMapPalette.waveDeep),
      (y: size.height * 0.84, amplitude: 3.2, phase: 2.8, color: ModulesMapPalette.waveLight),
    ];

    for (final band in bands) {
      canvas.drawPath(
        _wavePath(size, band.y, band.amplitude, band.phase),
        Paint()
          ..color = band.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round,
      );
    }

    final rnd = math.Random(77);
    final bubblePaint = Paint()..color = ModulesMapPalette.foamSoft;
    for (var i = 0; i < 25; i++) {
      final y = topBlendHeight + rnd.nextDouble() * (size.height - topBlendHeight);
      canvas.drawCircle(
        Offset(rnd.nextDouble() * size.width, y),
        0.8 + rnd.nextDouble() * 1.6,
        bubblePaint,
      );
    }
  }

  Path _wavePath(Size size, double y, double amplitude, double phase) {
    const step = 18.0;
    final path = Path()..moveTo(-step, y);
    for (var x = 0.0; x <= size.width + step; x += step) {
      final nextY = y + math.sin(x / 31 + phase) * amplitude;
      path.lineTo(x, nextY);
    }
    return path;
  }

  void _paintMarineLife(Canvas canvas, Size size) {
    _drawFish(canvas, Offset(size.width * 0.84, size.height * 0.13), flip: true);
    _drawFish(canvas, Offset(size.width * 0.12, size.height * 0.58));
    _drawFish(canvas, Offset(size.width * 0.78, size.height * 0.81), scale: 0.76);
    _drawWhale(canvas, Offset(size.width * 0.18, size.height * 0.33));
  }

  void _drawFish(
    Canvas canvas,
    Offset center, {
    bool flip = false,
    double scale = 1,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(flip ? -scale : scale, scale);
    final paint = Paint()..color = ModulesMapPalette.fish;
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 13, height: 7), paint);
    final tail = Path()
      ..moveTo(-6, 0)
      ..lineTo(-11, -5)
      ..lineTo(-11, 5)
      ..close();
    canvas.drawPath(tail, paint);
    canvas.restore();
  }

  void _drawWhale(Canvas canvas, Offset center) {
    final paint = Paint()
      ..color = ModulesMapPalette.whale
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final back = Path()
      ..moveTo(center.dx - 16, center.dy + 3)
      ..quadraticBezierTo(center.dx, center.dy - 10, center.dx + 18, center.dy + 2);
    canvas.drawPath(back, paint);
    canvas.drawCircle(Offset(center.dx + 7, center.dy - 2), 1.1, Paint()..color = ModulesMapPalette.foamSoft);
    canvas.drawCircle(Offset(center.dx + 11, center.dy - 8), 1.5, Paint()..color = ModulesMapPalette.foamSoft);
  }

  void _paintTrail(Canvas canvas) {
    final path = _serpentinePath();
    if (path == null) {
      return;
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = ModulesMapPalette.routeShadow
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = ModulesMapPalette.foamSoft
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = ModulesMapPalette.foam.withValues(alpha: 0.72)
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
          canvas.drawCircle(pos, 3.4, Paint()..color = ModulesMapPalette.oceanMid);
          canvas.drawCircle(pos, 2.15, Paint()..color = ModulesMapPalette.foam);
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
