import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';

/// Оболочка с нижней навигацией после выбора детского профиля.
class MainShellScaffold extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.primary.withValues(alpha: 0.1)),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.06),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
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
    );
  }
}

class _NavItem extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : MainShellScaffold._muted;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 40,
              height: 32,
              decoration: BoxDecoration(
                color: selected ? AppColors.primaryLight : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                selected ? selectedIcon : icon,
                size: 18,
                color: color,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
