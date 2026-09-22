import 'package:flutter/material.dart';

import '../../../../../core/feedback/ui_feedback.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../shared/widgets/presentation_scope.dart';
import '../../../../../theme/kids_ui.dart';
import '../../../domain/models/map_island.dart';

/// Интерактивный остров модуля с bounce и [Hero].
class ModuleIslandNode extends StatefulWidget {
  const ModuleIslandNode({
    required this.island,
    this.onTap,
    this.onLongPress,
    super.key,
  });

  final MapIsland island;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  State<ModuleIslandNode> createState() => _ModuleIslandNodeState();
}

class _ModuleIslandNodeState extends State<ModuleIslandNode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce;
  late Animation<double> _scale;
  double _pressScale = PresentationDensity.junior.islandPressScale;

  MapIsland get island => widget.island;
  bool get _enabled => widget.onTap != null && !island.isLocked;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 150),
    );
    _scale = _scaleFor(_pressScale);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = PresentationScope.densityOf(context).islandPressScale;
    if (next == _pressScale) {
      return;
    }
    _pressScale = next;
    _scale = _scaleFor(next);
  }

  Animation<double> _scaleFor(double end) => Tween<double>(begin: 1, end: end)
      .animate(CurvedAnimation(parent: _bounce, curve: Curves.easeOut));

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  void _pressDown() {
    if (_enabled) {
      _bounce.forward();
    }
  }

  void _pressUp({required bool invoke}) {
    if (!_enabled) {
      return;
    }
    _bounce.reverse();
    if (invoke) {
      uiFeedbackOf(context)?.buttonTap();
      widget.onTap?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final visual = _IslandVisual.fromIsland(island);

    return Opacity(
      opacity: island.isLocked ? 0.56 : 1,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) => Transform.scale(scale: _scale.value, child: child),
        child: Semantics(
          button: _enabled,
          label: '${island.title}, ${island.subtitle}',
          child: GestureDetector(
            onTapDown: (_) => _pressDown(),
            onTapUp: (_) => _pressUp(invoke: true),
            onTapCancel: () => _pressUp(invoke: false),
            onLongPress: island.isLocked ? null : widget.onLongPress,
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 156,
              height: 166,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: 8,
                    left: 4,
                    child: CustomPaint(
                      size: const Size(148, 106),
                      painter: _IslandTerrainPainter(
                        visual: visual,
                        highlighted: island.isRecommended,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 30,
                    left: 50,
                    child: Hero(
                      tag: island.heroTag,
                      child: Material(
                        color: Colors.transparent,
                        child: _IslandEmblem(
                          accent: island.accentColor,
                          iconPath: island.iconPath,
                          fallbackIcon: island.fallbackIcon,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 94,
                    left: 0,
                    right: 0,
                    child: _StarsRow(
                      earned: island.earnedStars,
                      total: island.totalStars,
                    ),
                  ),
                  Positioned(
                    top: 117,
                    left: 0,
                    right: 0,
                    child: Text(
                      island.title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Literata',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.surface,
                        shadows: [
                          Shadow(
                            color: AppColors.primary.withValues(alpha: 0.52),
                            blurRadius: 3,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 137,
                    left: 0,
                    right: 0,
                    child: Text(
                      island.subtitle,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: kidsUiTextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.surface.withValues(alpha: 0.86),
                      ),
                    ),
                  ),
                  if (island.isLocked)
                    Positioned(
                      top: 10,
                      right: 11,
                      child: _LockBadge(accent: island.accentColor),
                    ),
                  if (island.isRecommended)
                    Positioned(
                      top: 0,
                      left: 7,
                      child: _GoalBadge(done: island.dailyGoalComplete),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IslandEmblem extends StatelessWidget {
  const _IslandEmblem({
    required this.accent,
    required this.fallbackIcon,
    this.iconPath,
  });

  final Color accent;
  final IconData fallbackIcon;
  final String? iconPath;

  @override
  Widget build(BuildContext context) {
    final surface = Color.lerp(accent, Colors.white, 0.83)!;
    return Container(
      width: 56,
      height: 56,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: surface,
        border: Border.all(color: Colors.white.withValues(alpha: 0.72), width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.16),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: iconPath == null
          ? Icon(fallbackIcon, size: 28, color: accent)
          : Image.asset(
              iconPath!,
              fit: BoxFit.cover,
              cacheWidth: (56 * MediaQuery.devicePixelRatioOf(context)).ceil(),
              errorBuilder: (_, _, _) => Icon(fallbackIcon, size: 28, color: accent),
            ),
    );
  }
}

class _StarsRow extends StatelessWidget {
  const _StarsRow({required this.earned, required this.total});

  final int earned;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < total; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1.5),
            child: Icon(
              i < earned ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 17,
              color: i < earned ? AppColors.secondary : Colors.white70,
              shadows: [
                Shadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 2,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _LockBadge extends StatelessWidget {
  const _LockBadge({required this.accent});

  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: accent.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Icon(Icons.lock_rounded, size: 15, color: accent),
    );
  }
}

class _GoalBadge extends StatelessWidget {
  const _GoalBadge({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: done
            ? AppColors.success.withValues(alpha: 0.9)
            : AppColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.62)),
      ),
      child: Text(
        done ? 'Готово!' : 'Цель дня',
        style: kidsUiTextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: done ? AppColors.surface : AppColors.primary,
        ),
      ),
    );
  }
}

enum _IslandKind { alphabet, surahs, stories, dua, godNames, meadow }

class _IslandVisual {
  const _IslandVisual({
    required this.kind,
    required this.sand,
    required this.shore,
    required this.land,
    required this.landDark,
  });

  final _IslandKind kind;
  final Color sand;
  final Color shore;
  final Color land;
  final Color landDark;

  factory _IslandVisual.fromIsland(MapIsland island) {
    final kind = switch (island.id) {
      'alphabet' => _IslandKind.alphabet,
      'surahs' => _IslandKind.surahs,
      'prophets' || 'stories' => _IslandKind.stories,
      'dua' || 'duas' => _IslandKind.dua,
      'god_names' => _IslandKind.godNames,
      _ => _IslandKind.meadow,
    };
    final accent = island.accentColor;
    return _IslandVisual(
      kind: kind,
      sand: Color.lerp(const Color(0xFFF2D69E), accent, 0.08)!,
      shore: const Color(0xFFE4C17B),
      land: Color.lerp(const Color(0xFFA9CF87), accent, 0.26)!,
      landDark: Color.lerp(const Color(0xFF6F9966), accent, 0.34)!,
    );
  }
}

class _IslandTerrainPainter extends CustomPainter {
  const _IslandTerrainPainter({required this.visual, required this.highlighted});

  final _IslandVisual visual;
  final bool highlighted;

  @override
  void paint(Canvas canvas, Size size) {
    final foam = Paint()..color = const Color(0xCFEAF8EF);
    final shadow = Paint()..color = const Color(0x33265060);
    final surf = _islandPath(size, inset: 0);
    final beach = _islandPath(size, inset: 8);
    final land = _landPath();

    canvas.drawPath(surf.shift(const Offset(0, 7)), shadow);
    if (highlighted) {
      canvas.drawPath(
        surf,
        Paint()
          ..color = AppColors.secondary.withValues(alpha: 0.42)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5,
      );
    }
    canvas.drawPath(surf, foam);
    canvas.drawPath(beach, Paint()..color = visual.sand);
    canvas.drawPath(
      beach,
      Paint()
        ..color = visual.shore
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawPath(land, Paint()..color = visual.land);
    canvas.drawPath(
      land,
      Paint()
        ..color = visual.landDark.withValues(alpha: 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    _paintThemeDetail(canvas);
  }

  Path _islandPath(Size size, {required double inset}) {
    final l = inset;
    final r = size.width - inset;
    final t = 10 + inset * 0.38;
    final b = size.height - 13 - inset * 0.38;
    return Path()
      ..moveTo(l + 18, t + 13)
      ..cubicTo(l + 38, t - 8, r - 32, t - 3, r - 16, t + 20)
      ..cubicTo(r + 7, t + 39, r - 6, b - 24, r - 26, b - 9)
      ..cubicTo(r - 50, b + 8, l + 31, b + 5, l + 14, b - 12)
      ..cubicTo(l - 8, b - 34, l - 4, t + 38, l + 18, t + 13)
      ..close();
  }

  Path _landPath() {
    final path = Path();
    switch (visual.kind) {
      case _IslandKind.alphabet:
        path
          ..moveTo(36, 40)
          ..quadraticBezierTo(68, 16, 112, 36)
          ..quadraticBezierTo(123, 58, 108, 78)
          ..quadraticBezierTo(66, 91, 32, 70)
          ..quadraticBezierTo(23, 54, 36, 40);
      case _IslandKind.surahs:
        path
          ..moveTo(29, 52)
          ..quadraticBezierTo(42, 23, 72, 29)
          ..quadraticBezierTo(103, 17, 120, 51)
          ..quadraticBezierTo(115, 78, 72, 83)
          ..quadraticBezierTo(34, 79, 29, 52);
      case _IslandKind.stories:
        path
          ..moveTo(28, 59)
          ..lineTo(52, 28)
          ..lineTo(71, 48)
          ..lineTo(95, 23)
          ..lineTo(122, 60)
          ..quadraticBezierTo(105, 82, 62, 81)
          ..quadraticBezierTo(35, 78, 28, 59);
      case _IslandKind.dua:
        path
          ..moveTo(31, 43)
          ..quadraticBezierTo(55, 21, 89, 30)
          ..quadraticBezierTo(122, 35, 117, 61)
          ..quadraticBezierTo(94, 85, 53, 78)
          ..quadraticBezierTo(23, 65, 31, 43);
      case _IslandKind.godNames:
        path
          ..moveTo(27, 55)
          ..quadraticBezierTo(44, 28, 67, 39)
          ..quadraticBezierTo(91, 17, 119, 46)
          ..quadraticBezierTo(125, 71, 94, 82)
          ..quadraticBezierTo(49, 88, 27, 55);
      case _IslandKind.meadow:
        path.addOval(const Rect.fromLTWH(27, 29, 95, 55));
    }
    return path;
  }

  void _paintThemeDetail(Canvas canvas) {
    final dark = Paint()..color = visual.landDark;
    final light = Paint()..color = Colors.white.withValues(alpha: 0.52);
    switch (visual.kind) {
      case _IslandKind.alphabet:
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(28, 56, 22, 11), const Radius.circular(3)),
          dark,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(33, 48, 22, 11), const Radius.circular(3)),
          dark,
        );
        canvas.drawCircle(const Offset(108, 43), 6, light);
      case _IslandKind.surahs:
        canvas.drawCircle(const Offset(42, 41), 8, dark);
        canvas.drawRect(const Rect.fromLTWH(34, 41, 16, 20), dark);
        canvas.drawCircle(const Offset(108, 38), 5, dark);
        canvas.drawRect(const Rect.fromLTWH(104, 38, 8, 20), dark);
      case _IslandKind.stories:
        final tent = Path()
          ..moveTo(42, 68)
          ..lineTo(61, 44)
          ..lineTo(80, 68)
          ..close();
        canvas.drawPath(tent, dark);
        canvas.drawCircle(const Offset(103, 54), 5, light);
      case _IslandKind.dua:
        canvas.drawOval(const Rect.fromLTWH(54, 53, 42, 18), Paint()..color = const Color(0xFF75BEC1));
        canvas.drawCircle(const Offset(39, 42), 6, dark);
        canvas.drawRect(const Rect.fromLTWH(37, 42, 4, 23), dark);
      case _IslandKind.godNames:
        for (final point in const [Offset(42, 58), Offset(60, 45), Offset(99, 56)]) {
          canvas.drawCircle(point, 7, dark);
          canvas.drawCircle(
            point.translate(0, -4),
            5,
            Paint()..color = visual.landDark.withValues(alpha: 0.74),
          );
        }
      case _IslandKind.meadow:
        canvas.drawCircle(const Offset(76, 52), 10, dark);
    }
  }

  @override
  bool shouldRepaint(covariant _IslandTerrainPainter oldDelegate) =>
      oldDelegate.visual != visual || oldDelegate.highlighted != highlighted;
}
