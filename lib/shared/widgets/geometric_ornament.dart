import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Восьмиконечная геометрическая розетка с опциональным медленным вращением.
class GeometricOrnament extends StatefulWidget {
  /// Создаёт программно отрисованный орнамент.
  const GeometricOrnament({
    this.size = 48,
    this.strokeColor,
    this.backgroundOpacity = 0.2,
    this.animated = false,
    super.key,
  }) : assert(size > 0),
       assert(backgroundOpacity >= 0 && backgroundOpacity <= 1);

  /// Размер квадратной области орнамента в логических пикселях.
  final double size;

  /// Базовый цвет тонких линий; по умолчанию [AppColors.primary].
  final Color? strokeColor;

  /// Прозрачность линий орнамента.
  final double backgroundOpacity;

  /// Включает едва заметный полный оборот за 60 секунд.
  final bool animated;

  @override
  State<GeometricOrnament> createState() => _GeometricOrnamentState();
}

class _GeometricOrnamentState extends State<GeometricOrnament>
    with SingleTickerProviderStateMixin {
  AnimationController? _rotationController;

  @override
  void initState() {
    super.initState();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant GeometricOrnament oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animated != widget.animated) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.animated) {
      _rotationController ??= AnimationController(
        vsync: this,
        duration: const Duration(seconds: 60),
      );
      _rotationController!.repeat();
    } else {
      _rotationController?.dispose();
      _rotationController = null;
    }
  }

  @override
  void dispose() {
    _rotationController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ornament = RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: GeometricOrnamentPainter(
          strokeColor: widget.strokeColor ?? AppColors.primary,
          backgroundOpacity: widget.backgroundOpacity,
        ),
      ),
    );
    final controller = _rotationController;

    return SizedBox.square(
      dimension: widget.size,
      child: controller == null
          ? ornament
          : RotationTransition(turns: controller, child: ornament),
    );
  }
}

/// Рисует розетку из одного канонического лепестка и радиальных поворотов.
class GeometricOrnamentPainter extends CustomPainter {
  /// Создаёт painter геометрического орнамента.
  const GeometricOrnamentPainter({
    this.strokeColor = const Color(0xFF1B8A5C),
    this.backgroundOpacity = 0.2,
  }) : assert(backgroundOpacity >= 0 && backgroundOpacity <= 1);

  /// Базовый цвет линий.
  final Color strokeColor;

  /// Прозрачность линий.
  final double backgroundOpacity;

  static const _petalCount = 8;
  static const _fullTurn = math.pi * 2;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2;
    final outerRadius = radius * 0.9;
    final shoulderRadius = radius * 0.58;
    final octagonRadius = radius * 0.31;
    final sectorAngle = _fullTurn / _petalCount;
    final halfSector = sectorAngle / 2;
    final strokeWidth = (radius * 0.035).clamp(1.0, 1.5);
    final linePaint = Paint()
      ..color = strokeColor.withValues(alpha: backgroundOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round;

    canvas.save();
    canvas.translate(center.dx, center.dy);

    final petal = Path()
      ..moveTo(
        octagonRadius * math.cos(-halfSector),
        octagonRadius * math.sin(-halfSector),
      )
      ..quadraticBezierTo(
        shoulderRadius * math.cos(-halfSector * 0.48),
        shoulderRadius * math.sin(-halfSector * 0.48),
        outerRadius,
        0,
      )
      ..quadraticBezierTo(
        shoulderRadius * math.cos(halfSector * 0.48),
        shoulderRadius * math.sin(halfSector * 0.48),
        octagonRadius * math.cos(halfSector),
        octagonRadius * math.sin(halfSector),
      );

    for (var i = 0; i < _petalCount; i++) {
      canvas.drawPath(petal, linePaint);
      canvas.rotate(sectorAngle);
    }

    final octagon = Path();
    for (var i = 0; i < _petalCount; i++) {
      final angle = halfSector + sectorAngle * i;
      final vertex = Offset(
        octagonRadius * math.cos(angle),
        octagonRadius * math.sin(angle),
      );
      if (i == 0) {
        octagon.moveTo(vertex.dx, vertex.dy);
      } else {
        octagon.lineTo(vertex.dx, vertex.dy);
      }
    }
    octagon.close();
    canvas.drawPath(octagon, linePaint);

    canvas.drawCircle(
      Offset.zero,
      (radius * 0.045).clamp(1.5, 3.0),
      Paint()
        ..color = AppColors.secondary
        ..style = PaintingStyle.fill,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant GeometricOrnamentPainter oldDelegate) {
    return oldDelegate.strokeColor != strokeColor ||
        oldDelegate.backgroundOpacity != backgroundOpacity;
  }
}
