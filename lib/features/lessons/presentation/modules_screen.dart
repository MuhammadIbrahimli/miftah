import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/module_card.dart';
import '../../../shared/widgets/skeletons/module_card_skeleton.dart';
import '../../profiles/presentation/providers/children_list.dart';
import '../domain/models/module_summary.dart';
import 'modules_greeting.dart';
import 'providers/modules.dart';

/// Экран сетки модулей для выбранного профиля ребёнка.
class ModulesScreen extends ConsumerWidget {
  /// Создаёт экран модулей для [childId].
  const ModulesScreen({required this.childId, super.key});

  /// Идентификатор профиля ребёнка из маршрута.
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modulesAsync = ref.watch(modulesProvider(childId));
    final childrenAsync = ref.watch(childrenListProvider);
    final childName = childrenAsync.maybeWhen(
      data: (children) {
        for (final child in children) {
          if (child.id == childId) {
            return child.name;
          }
        }
        return null;
      },
      orElse: () => null,
    );
    final currentStreak = childrenAsync.maybeWhen(
      data: (children) {
        for (final child in children) {
          if (child.id == childId) {
            return child.currentStreak;
          }
        }
        return 0;
      },
      orElse: () => 0,
    );

    final canPop = GoRouter.maybeOf(context)?.canPop() ?? false;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _ModulesHeader(
            childName: childName,
            currentStreak: currentStreak,
            canPop: canPop,
            onBack: () => context.pop(),
            onSwitchProfile: () => context.push('/profiles'),
          ),
          Expanded(
            child: modulesAsync.when(
              loading: () => const ModulesGridSkeleton(),
              error: (error, _) => ErrorView(
                message: ErrorMessageMapper.map(error),
                onRetry: () =>
                    ref.read(modulesProvider(childId).notifier).refresh(),
              ),
              data: (modules) =>
                  _ModulesGrid(childId: childId, modules: modules),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModulesHeader extends StatelessWidget {
  const _ModulesHeader({
    required this.childName,
    required this.currentStreak,
    required this.canPop,
    required this.onBack,
    required this.onSwitchProfile,
  });

  final String? childName;
  final int currentStreak;
  final bool canPop;
  final VoidCallback onBack;
  final VoidCallback onSwitchProfile;

  @override
  Widget build(BuildContext context) {
    final greeting = modulesGreeting(childName: childName);
    final initial = (childName != null && childName!.isNotEmpty)
        ? childName![0].toUpperCase()
        : 'م';

    return ColoredBox(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 12, 18),
              child: Row(
                children: [
                  if (canPop)
                    IconButton(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                    child: Text(
                      initial,
                      style: GoogleFonts.nunito(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          greeting,
                          style: GoogleFonts.nunito(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Продолжим учёбу',
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (currentStreak > 0) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            color: AppColors.secondary,
                            size: 18,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '$currentStreak',
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  IconButton(
                    tooltip: 'Сменить профиль',
                    onPressed: onSwitchProfile,
                    icon: const Icon(
                      Icons.swap_horiz_rounded,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 24,
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModulesGrid extends StatelessWidget {
  const _ModulesGrid({required this.childId, required this.modules});

  final String childId;
  final List<ModuleSummary> modules;

  @override
  Widget build(BuildContext context) {
    if (modules.isEmpty) {
      return Center(
        child: Text(
          'Пока нет доступных модулей',
          style: GoogleFonts.nunito(
            fontSize: 16,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, AppSpacing.l),
      children: [
        Text(
          'Разделы',
          style: GoogleFonts.nunito(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.78,
          ),
          itemCount: modules.length,
          itemBuilder: (context, index) {
            final module = modules[index];
            final visual = _moduleVisual(module.id);
            return ModuleCard(
              title: module.title,
              progressPercent: module.progressPercent,
              icon: visual.icon,
              accentColor: visual.color,
              moduleId: module.id,
              completedLessons: module.completedLessons,
              totalLessons: module.totalLessons,
              onTap: () =>
                  context.push('/child/$childId/learn/module/${module.id}'),
            );
          },
        ),
      ],
    );
  }
}

/// Иконка и акцентный цвет модуля по его идентификатору.
({IconData icon, Color color}) _moduleVisual(String moduleId) {
  return switch (moduleId) {
    'alphabet' => (icon: Icons.abc_rounded, color: AppColors.primary),
    'surahs' => (icon: Icons.menu_book_rounded, color: const Color(0xFF8B6000)),
    'prophets' => (
      icon: Icons.auto_stories_rounded,
      color: const Color(0xFF1A4080),
    ),
    'dua' => (
      icon: Icons.volunteer_activism_rounded,
      color: const Color(0xFF5A2080),
    ),
    _ => (icon: Icons.school_rounded, color: AppColors.primary),
  };
}
