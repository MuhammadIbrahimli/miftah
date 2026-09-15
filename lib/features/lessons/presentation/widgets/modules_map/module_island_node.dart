import 'package:flutter/material.dart';

import '../../../../../core/feedback/ui_feedback.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../shared/widgets/presentation_scope.dart';
import '../../../../../theme/kids_ui.dart';
import '../../../domain/models/map_island.dart';

/// Интерактивный остров модуля с bounce и [Hero].
class ModuleIslandNode extends StatefulWidget {
  /// Создаёт остров для [island].
  const ModuleIslandNode({
    required this.island,
    this.onTap,
    this.onLongPress,
    super.key,
  });

  /// Данные локации.
  final MapIsland island;

  /// Короткое нажатие (открыть модуль).
  final VoidCallback? onTap;

  /// Долгое нажатие (например, цель дня).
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

  Animation<double> _scaleFor(double end) {
    return Tween<double>(
      begin: 1,
      end: end,
    ).animate(CurvedAnimation(parent: _bounce, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  void _pressDown() {
    if (!_enabled) {
      return;
    }
    _bounce.forward();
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
    final accent = island.accentColor;
    final softBg = Color.lerp(accent, Colors.white, 0.82)!;
    final softBorder = Color.lerp(accent, Colors.white, 0.45)!;

    return Opacity(
      opacity: island.isLocked ? 0.55 : 1,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) {
          return Transform.scale(scale: _scale.value, child: child);
        },
        child: GestureDetector(
          onTapDown: (_) => _pressDown(),
          onTapUp: (_) => _pressUp(invoke: true),
          onTapCancel: () => _pressUp(invoke: false),
          onLongPress: island.isLocked ? null : widget.onLongPress,
          behavior: HitTestBehavior.opaque,
          child: SizedBox(
            width: 156,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 148,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: island.isRecommended
                          ? Color.lerp(softBorder, accent, 0.35)!
                          : softBorder,
                      width: island.isRecommended ? 2.2 : 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.16),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.06),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Hero(
                        tag: island.heroTag,
                        child: Material(
                          color: Colors.transparent,
                          child: _IslandIcon(
                            accent: accent,
                            softBg: softBg,
                            softBorder: softBorder,
                            iconPath: island.iconPath,
                            fallbackIcon: island.fallbackIcon,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        island.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Literata',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        island.subtitle,
                        textAlign: TextAlign.center,
                        style: kidsUiTextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _StarsRow(
                        earned: island.earnedStars,
                        total: island.totalStars,
                      ),
                    ],
                  ),
                ),
                if (island.isLocked)
                  Positioned(
                    top: -4,
                    right: 8,
                    child: _LockBadge(accent: accent),
                  ),
                if (island.isRecommended)
                  Positioned(
                    top: -6,
                    left: 6,
                    child: _GoalBadge(done: island.dailyGoalComplete),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IslandIcon extends StatelessWidget {
  const _IslandIcon({
    required this.accent,
    required this.softBg,
    required this.softBorder,
    required this.fallbackIcon,
    this.iconPath,
  });

  final Color accent;
  final Color softBg;
  final Color softBorder;
  final IconData fallbackIcon;
  final String? iconPath;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: softBg,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: softBorder),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: iconPath != null
          ? Image.asset(
              iconPath!,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              cacheWidth: (64 * MediaQuery.devicePixelRatioOf(context)).ceil(),
              errorBuilder: (_, _, _) =>
                  Icon(fallbackIcon, size: 30, color: accent),
            )
          : Icon(fallbackIcon, size: 30, color: accent),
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
              size: 18,
              color: i < earned ? AppColors.secondary : AppColors.border,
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
        border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.12),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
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
            ? AppColors.success.withValues(alpha: 0.14)
            : AppColors.secondary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: done
              ? AppColors.success.withValues(alpha: 0.4)
              : AppColors.secondary.withValues(alpha: 0.45),
        ),
      ),
      child: Text(
        done ? 'Готово!' : 'Цель дня',
        style: kidsUiTextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: done ? AppColors.success : AppColors.primary,
        ),
      ),
    );
  }
}
