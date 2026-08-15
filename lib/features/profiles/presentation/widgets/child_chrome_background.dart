import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/style/child_themes.dart';

/// Фоновый chrome по [ChildThemeId] (профиль / модули / приветствие).
///
/// Не затрагивает [ModulePathTheme] тропинок уроков.
class ChildChromeBackground extends StatelessWidget {
  /// Создаёт фон для темы [themeId].
  const ChildChromeBackground({this.themeId = ChildThemeId.book, super.key});

  /// Активная тема оформления ребёнка.
  final ChildThemeId themeId;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _chromeBackgroundGradient(themeId),
            ),
          ),
        ),
        if (themeId == ChildThemeId.book) ...[
          Opacity(
            opacity: 0.28,
            child: Image.asset(
              'assets/images/backgrounds/path_bg.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              cacheWidth:
                  (MediaQuery.sizeOf(context).width *
                          MediaQuery.devicePixelRatioOf(context))
                      .ceil(),
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          RepaintBoundary(
            child: CustomPaint(painter: _BookSoftPatternPainter()),
          ),
          ColoredBox(color: AppColors.background.withValues(alpha: 0.55)),
        ] else
          RepaintBoundary(
            child: CustomPaint(painter: _ThemeDecorPainter(themeId: themeId)),
          ),
      ],
    );
  }
}

/// Спокойный плоский оттенок темы для верхней зоны экрана модулей.
///
/// Здесь намеренно нет паттерна: карта обучения сохраняет собственный фон.
Color chromeThemeSurface(ChildThemeId themeId) {
  return switch (themeId) {
    ChildThemeId.book => Color.lerp(
      AppColors.background,
      AppColors.secondary,
      0.045,
    )!,
    ChildThemeId.garden => Color.lerp(
      AppColors.background,
      AppColors.success,
      0.1,
    )!,
    ChildThemeId.stars => Color.lerp(
      AppColors.background,
      const Color(0xFF8176B5),
      0.1,
    )!,
    ChildThemeId.ornament => Color.lerp(
      AppColors.background,
      AppColors.primary,
      0.075,
    )!,
  };
}

List<Color> _chromeBackgroundGradient(ChildThemeId themeId) {
  final surface = chromeThemeSurface(themeId);
  return switch (themeId) {
    ChildThemeId.book => [AppColors.background, surface, AppColors.background],
    ChildThemeId.garden => [
      Color.lerp(surface, AppColors.surface, 0.42)!,
      surface,
      Color.lerp(AppColors.background, AppColors.success, 0.065)!,
    ],
    ChildThemeId.stars => [
      Color.lerp(surface, const Color(0xFFB8B1D7), 0.14)!,
      surface,
      Color.lerp(AppColors.background, AppColors.secondary, 0.075)!,
    ],
    ChildThemeId.ornament => [
      Color.lerp(surface, AppColors.secondary, 0.045)!,
      surface,
      Color.lerp(AppColors.background, AppColors.primary, 0.05)!,
    ],
  };
}

/// Фон шапки профиля — мягкий оливковый, темнее экрана.
Color chromeHeaderSurface() {
  return Color.lerp(AppColors.surface, AppColors.primaryLight, 0.9)!;
}

/// Градиент полосы приветствия — тёплый кремово-золотой (отличается от шапки).
List<Color> chromeGreetingGradient(ChildThemeId themeId) {
  return switch (themeId) {
    ChildThemeId.book => [
      Color.lerp(AppColors.starBadge, AppColors.secondary, 0.18)!,
      Color.lerp(AppColors.inputFill, AppColors.secondary, 0.28)!,
    ],
    ChildThemeId.garden => [
      Color.lerp(AppColors.starBadge, AppColors.success, 0.12)!,
      Color.lerp(AppColors.secondary, AppColors.success, 0.22)!,
    ],
    ChildThemeId.stars => [
      Color.lerp(AppColors.starBadge, AppColors.secondary, 0.35)!,
      Color.lerp(AppColors.starBadge, AppColors.primaryLight, 0.2)!,
    ],
    ChildThemeId.ornament => [
      Color.lerp(AppColors.inputFill, AppColors.secondary, 0.3)!,
      Color.lerp(AppColors.starBadge, AppColors.primary, 0.12)!,
    ],
  };
}

class _BookSoftPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(42);
    final dot = Paint()..color = AppColors.primary.withValues(alpha: 0.045);
    final soft = Paint()..color = AppColors.secondary.withValues(alpha: 0.05);

    for (var i = 0; i < 28; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), 2.2 + rnd.nextDouble() * 2.5, dot);
    }

    for (var i = 0; i < 6; i++) {
      final cx = size.width * (0.1 + rnd.nextDouble() * 0.8);
      final cy = size.height * (0.08 + i * 0.15);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width: 90 + rnd.nextDouble() * 70,
          height: 28 + rnd.nextDouble() * 16,
        ),
        soft,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ThemeDecorPainter extends CustomPainter {
  _ThemeDecorPainter({required this.themeId});

  final ChildThemeId themeId;

  @override
  void paint(Canvas canvas, Size size) {
    switch (themeId) {
      case ChildThemeId.book:
        break;
      case ChildThemeId.garden:
        _paintGarden(canvas, size);
      case ChildThemeId.stars:
        _paintStars(canvas, size);
      case ChildThemeId.ornament:
        _paintOrnament(canvas, size);
    }
  }

  void _paintGarden(Canvas canvas, Size size) {
    final haze = Paint()
      ..shader =
          RadialGradient(
            colors: [
              AppColors.success.withValues(alpha: 0.1),
              AppColors.success.withValues(alpha: 0),
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.1, size.height * 0.18),
              radius: size.width * 0.55,
            ),
          );
    canvas.drawRect(Offset.zero & size, haze);

    _paintGardenBranch(
      canvas,
      size,
      fromLeft: true,
      startY: size.height * 0.03,
      length: math.min(size.height * 0.42, 360),
    );
    _paintGardenBranch(
      canvas,
      size,
      fromLeft: false,
      startY: size.height * 0.48,
      length: math.min(size.height * 0.4, 340),
    );

    final rnd = math.Random(17);
    final pollen = Paint()..color = AppColors.secondary.withValues(alpha: 0.15);
    for (var i = 0; i < 18; i++) {
      canvas.drawCircle(
        Offset(
          size.width * (0.12 + rnd.nextDouble() * 0.76),
          size.height * (0.08 + rnd.nextDouble() * 0.84),
        ),
        1.2 + rnd.nextDouble() * 1.8,
        pollen,
      );
    }
  }

  void _paintStars(Canvas canvas, Size size) {
    final rnd = math.Random(21);
    final glow = Paint()
      ..color = const Color(0xFF8176B5).withValues(alpha: 0.045);
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.16),
      math.min(size.width, size.height) * 0.36,
      glow,
    );

    final constellation = <Offset>[
      Offset(size.width * 0.12, size.height * 0.2),
      Offset(size.width * 0.3, size.height * 0.14),
      Offset(size.width * 0.46, size.height * 0.28),
      Offset(size.width * 0.7, size.height * 0.21),
      Offset(size.width * 0.86, size.height * 0.34),
    ];
    final thread = Paint()
      ..color = const Color(0xFF8176B5).withValues(alpha: 0.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final constellationPath = Path()
      ..moveTo(constellation.first.dx, constellation.first.dy);
    for (final point in constellation.skip(1)) {
      constellationPath.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(constellationPath, thread);

    final fill = Paint()..color = AppColors.secondary.withValues(alpha: 0.2);
    final soft = Paint()
      ..color = const Color(0xFF8176B5).withValues(alpha: 0.11);
    for (var i = 0; i < 28; i++) {
      final cx = rnd.nextDouble() * size.width;
      final cy = rnd.nextDouble() * size.height;
      final r = 2.5 + rnd.nextDouble() * 5;
      _drawStar(canvas, Offset(cx, cy), r, i.isEven ? fill : soft);
    }

    final moonCenter = Offset(size.width * 0.78, size.height * 0.72);
    final moonOuter = Path()
      ..addOval(Rect.fromCircle(center: moonCenter, radius: 34));
    final moonInner = Path()
      ..addOval(
        Rect.fromCircle(center: moonCenter.translate(13, -7), radius: 31),
      );
    canvas.drawPath(
      Path.combine(PathOperation.difference, moonOuter, moonInner),
      Paint()..color = AppColors.secondary.withValues(alpha: 0.16),
    );
  }

  void _paintOrnament(Canvas canvas, Size size) {
    final archPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final archWidth = math.min(size.width * 0.42, 170.0);
    for (final side in [-1.0, 1.0]) {
      final centerX = side < 0 ? 0.0 : size.width;
      final path = Path()
        ..moveTo(centerX - side * archWidth, size.height * 0.04)
        ..quadraticBezierTo(
          centerX,
          -size.height * 0.03,
          centerX + side * archWidth,
          size.height * 0.04,
        )
        ..lineTo(centerX + side * archWidth, size.height * 0.33)
        ..quadraticBezierTo(
          centerX,
          size.height * 0.2,
          centerX - side * archWidth,
          size.height * 0.33,
        );
      canvas.drawPath(path, archPaint);
    }

    final motifPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.055)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const step = 74.0;
    for (var y = 38.0; y < size.height; y += step) {
      for (var x = 24.0; x < size.width; x += step) {
        _drawRosette(
          canvas,
          Offset(x + ((y / step).floor().isOdd ? step / 2 : 0), y),
          15,
          motifPaint,
        );
      }
    }
  }

  void _paintGardenBranch(
    Canvas canvas,
    Size size, {
    required bool fromLeft,
    required double startY,
    required double length,
  }) {
    final side = fromLeft ? 1.0 : -1.0;
    final startX = fromLeft ? -12.0 : size.width + 12;
    final stem = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(startX, startY)
      ..cubicTo(
        startX + side * 54,
        startY + length * 0.25,
        startX + side * 18,
        startY + length * 0.68,
        startX + side * 76,
        startY + length,
      );
    canvas.drawPath(path, stem);

    final leaf = Paint()
      ..color = AppColors.success.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    final leafDark = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.09)
      ..style = PaintingStyle.fill;
    for (var i = 0; i < 7; i++) {
      final t = (i + 1) / 8;
      final center = Offset(
        startX + side * (25 + 38 * t + math.sin(t * math.pi * 3) * 12),
        startY + length * t,
      );
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(side * (i.isEven ? -0.55 : 0.55));
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * (i.isEven ? 9 : -9), 0),
          width: 29,
          height: 13,
        ),
        i.isEven ? leaf : leafDark,
      );
      canvas.restore();
    }
  }

  void _drawRosette(Canvas canvas, Offset center, double radius, Paint paint) {
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final petalCenter = Offset(
        center.dx + math.cos(angle) * radius * 0.48,
        center.dy + math.sin(angle) * radius * 0.48,
      );
      canvas.save();
      canvas.translate(petalCenter.dx, petalCenter.dy);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: radius,
          height: radius * 0.48,
        ),
        paint,
      );
      canvas.restore();
    }
    canvas.drawCircle(center, radius * 0.22, paint);
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = -math.pi / 2 + i * math.pi / 4;
      final r = i.isEven ? radius : radius * 0.42;
      final point = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ThemeDecorPainter oldDelegate) {
    return oldDelegate.themeId != themeId;
  }
}
