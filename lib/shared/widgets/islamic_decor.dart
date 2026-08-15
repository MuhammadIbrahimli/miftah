import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Декоративные исламские элементы из дизайн-системы (арки, орнаменты).
abstract final class IslamicDecor {
  IslamicDecor._();
}

/// Арки в верхней части экрана.
class TopArchDecor extends StatelessWidget {
  /// Создаёт верхний декоративный элемент с арками.
  const TopArchDecor({this.color, this.opacity = 0.13, super.key});

  /// Цвет линий арок; по умолчанию [AppColors.primary].
  final Color? color;

  /// Базовая прозрачность.
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: CustomPaint(
          size: const Size(double.infinity, 110),
          painter: _TopArchPainter(
            color: color ?? AppColors.primary,
            opacity: opacity,
          ),
        ),
      ),
    );
  }
}

class _TopArchPainter extends CustomPainter {
  _TopArchPainter({required this.color, required this.opacity});

  final Color color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void drawArch(
      double left,
      double right,
      double peakY,
      double stroke,
      double op,
    ) {
      final paint = Paint()
        ..color = color.withValues(alpha: op)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke;
      final path = Path()
        ..moveTo(left, h)
        ..cubicTo(
          left + (w / 2 - left) * 0.35,
          peakY,
          right - (right - w / 2) * 0.35,
          peakY,
          right,
          h,
        );
      canvas.drawPath(path, paint);
    }

    drawArch(-10, w + 10, h * 0.05, 1, opacity);
    drawArch(w * 0.06, w * 0.94, h * 0.23, 0.75, opacity * 0.75);
    drawArch(w * 0.15, w * 0.85, h * 0.44, 0.5, opacity * 0.55);
  }

  @override
  bool shouldRepaint(covariant _TopArchPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.opacity != opacity;
}

/// Арки в нижней части экрана.
class BottomArchDecor extends StatelessWidget {
  /// Создаёт нижний декоративный элемент с арками.
  const BottomArchDecor({this.color, this.opacity = 0.1, super.key});

  /// Цвет линий арок; по умолчанию [AppColors.primary].
  final Color? color;

  /// Базовая прозрачность.
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: CustomPaint(
          size: const Size(double.infinity, 80),
          painter: _BottomArchPainter(
            color: color ?? AppColors.primary,
            opacity: opacity,
          ),
        ),
      ),
    );
  }
}

class _BottomArchPainter extends CustomPainter {
  _BottomArchPainter({required this.color, required this.opacity});

  final Color color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void drawArch(
      double left,
      double right,
      double peakY,
      double stroke,
      double op,
    ) {
      final paint = Paint()
        ..color = color.withValues(alpha: op)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke;
      final path = Path()
        ..moveTo(left, 0)
        ..cubicTo(
          left + (w / 2 - left) * 0.4,
          peakY,
          right - (right - w / 2) * 0.4,
          peakY,
          right,
          0,
        );
      canvas.drawPath(path, paint);
    }

    drawArch(-10, w + 10, h, 1, opacity);
    drawArch(w * 0.08, w * 0.92, h * 0.81, 0.6, opacity * 0.7);
  }

  @override
  bool shouldRepaint(covariant _BottomArchPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.opacity != opacity;
}

/// Восьмиконечная декоративная звезда.
class Star8Decor extends StatelessWidget {
  /// Создаёт декоративную звезду.
  const Star8Decor({
    this.color,
    this.size = 18,
    this.opacity = 0.35,
    super.key,
  });

  /// Цвет звезды; по умолчанию [AppColors.secondary].
  final Color? color;

  /// Размер в логических пикселях.
  final double size;

  /// Прозрачность.
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: CustomPaint(
        size: Size(size, size),
        painter: _Star8Painter(color: color ?? AppColors.secondary),
      ),
    );
  }
}

class _Star8Painter extends CustomPainter {
  _Star8Painter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outer = size.width * 0.45;
    final inner = size.width * 0.18;
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = -math.pi / 2 + i * math.pi / 4;
      final r = i.isEven ? outer : inner;
      final x = cx + r * math.cos(angle);
      final y = cy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _Star8Painter oldDelegate) =>
      oldDelegate.color != color;
}

/// Разделитель из ромбов.
class DiamondDivider extends StatelessWidget {
  /// Создаёт горизонтальный разделитель из ромбов.
  const DiamondDivider({this.color, this.opacity = 0.15, super.key});

  /// Цвет обводки ромбов; по умолчанию [AppColors.primary].
  final Color? color;

  /// Прозрачность.
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: SizedBox(
        height: 14,
        width: double.infinity,
        child: CustomPaint(
          painter: _DiamondDividerPainter(color: color ?? AppColors.primary),
        ),
      ),
    );
  }
}

class _DiamondDividerPainter extends CustomPainter {
  _DiamondDividerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    const count = 11;
    final step = size.width / count;
    for (var i = 0; i < count; i++) {
      final cx = step * i + step / 2;
      final path = Path()
        ..moveTo(cx, 2)
        ..lineTo(cx + step * 0.35, 7)
        ..lineTo(cx, 12)
        ..lineTo(cx - step * 0.35, 7)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DiamondDividerPainter oldDelegate) =>
      oldDelegate.color != color;
}
