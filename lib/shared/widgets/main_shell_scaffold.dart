import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../features/parent/presentation/providers/parent_services.dart';
import '../../features/parent/presentation/widgets/time_limit_gate.dart';
import '../../features/profiles/presentation/providers/active_child_session.dart';
import '../../features/profiles/presentation/providers/children_list.dart';
import '../../theme/kids_ui.dart';

/// Оболочка с нижней навигацией после выбора детского профиля.
class MainShellScaffold extends ConsumerWidget {
  /// Создаёт оболочку с [navigationShell] и [childId] текущего профиля.
  const MainShellScaffold({
    required this.navigationShell,
    required this.childId,
    super.key,
  });

  /// Состояние ветвей [StatefulShellRoute].
  final StatefulNavigationShell navigationShell;

  /// Идентификатор выбранного ребёнка.
  final String childId;

  static const _muted = Color(0xFF8FAE9A);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(activeChildIdProvider);
    if (current != childId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(activeChildIdProvider.notifier).select(childId);
      });
    }

    final timeController = ref.watch(
      childScreenTimeControllerProvider(childId),
    );
    final snapshot = timeController.snapshot;
    ref.listen(childScreenTimeControllerProvider(childId), (previous, next) {
      if (next.snapshot.shouldWarn && previous?.snapshot.shouldWarn != true) {
        final remaining = next.snapshot.remainingSeconds ?? 0;
        final minutes = (remaining / 60).ceil();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              minutes <= 1
                  ? 'Осталась примерно минута занятий'
                  : 'Осталось примерно $minutes мин занятий',
            ),
          ),
        );
        next.markWarningShown();
      }
    });

    final children = ref.watch(childrenListProvider).valueOrNull;
    var childName = 'Ребёнок';
    if (children != null) {
      for (final child in children) {
        if (child.id == childId) {
          childName = child.name;
          break;
        }
      }
    }

    return Scaffold(
      body: Stack(
        children: [
          navigationShell,
          if (snapshot.isBlocked) TimeLimitGate(childName: childName),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.primary.withValues(alpha: 0.1)),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 76,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
              child: Row(
                children: [
                  _NavItem(
                    label: 'Модули',
                    icon: Icons.menu_book_outlined,
                    selectedIcon: Icons.menu_book_rounded,
                    selected: navigationShell.currentIndex == 0,
                    onTap: () => context.go('/child/$childId/learn'),
                  ),
                  _NavItem(
                    label: 'Награды',
                    icon: Icons.star_outline_rounded,
                    selectedIcon: Icons.star_rounded,
                    selected: navigationShell.currentIndex == 1,
                    onTap: () => context.go('/child/$childId/achievements'),
                  ),
                  _NavItem(
                    label: 'Профиль',
                    icon: Icons.person_outline_rounded,
                    selectedIcon: Icons.person_rounded,
                    selected: navigationShell.currentIndex == 2,
                    onTap: () => context.go('/child/$childId/profile'),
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

/// Пункт нижней навигации: elevated pill + haptic + bounce иконки.
class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem>
    with SingleTickerProviderStateMixin {
  static const double _depth = 3;

  late final AnimationController _bounce;
  late final Animation<double> _iconScale;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _iconScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.28), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 1.28, end: 1), weight: 55),
    ]).animate(CurvedAnimation(parent: _bounce, curve: Curves.easeOut));
  }

  @override
  void didUpdateWidget(covariant _NavItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) {
      _bounce.forward(from: 0);
    } else if (!widget.selected && oldWidget.selected) {
      _bounce.value = 0;
    }
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_pressed == value) {
      return;
    }
    setState(() => _pressed = value);
  }

  void _handleTap() {
    HapticFeedback.selectionClick();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final color = selected ? AppColors.primary : MainShellScaffold._muted;
    final sunk = selected && _pressed;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) {
          _setPressed(false);
          _handleTap();
        },
        onTapCancel: () => _setPressed(false),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 34 + _depth,
              child: Align(
                alignment: Alignment.topCenter,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 70),
                  curve: Curves.easeOut,
                  transform: Matrix4.translationValues(0, sunk ? _depth : 0, 0),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      if (selected)
                        Positioned(
                          left: 0,
                          right: 0,
                          top: _depth,
                          child: Container(
                            height: 34,
                            decoration: BoxDecoration(
                              color: Color.lerp(
                                AppColors.primaryLight,
                                Colors.black,
                                0.14,
                              ),
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOut,
                        height: 34,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primaryLight
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                          border: selected
                              ? Border.all(color: Colors.white, width: 2)
                              : null,
                          boxShadow: selected && !sunk
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.14,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: ScaleTransition(
                          scale: _iconScale,
                          child: Icon(
                            selected ? widget.selectedIcon : widget.icon,
                            size: 22,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 180),
              style: kidsUiTextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: color,
              ),
              child: Text(widget.label),
            ),
          ],
        ),
      ),
    );
  }
}
