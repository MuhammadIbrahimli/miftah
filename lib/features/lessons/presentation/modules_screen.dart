import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/module_card.dart';
import '../../../shared/widgets/module_icons.dart';
import '../../../shared/widgets/skeletons/module_card_skeleton.dart';
import '../../onboarding/data/child_learning_preferences.dart';
import '../../profiles/domain/avatar_url.dart';
import '../../profiles/presentation/providers/children_list.dart';
import 'modules_greeting.dart';
import 'providers/modules.dart';
import 'providers/modules_screen_hints.dart';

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
    final preferredModuleAsync = ref.watch(preferredModuleProvider(childId));
    final ageBannerDismissedAsync = ref.watch(ageBannerDismissedProvider(childId));
    final child = childrenAsync.maybeWhen(
      data: (children) {
        for (final item in children) {
          if (item.id == childId) {
            return item;
          }
        }
        return null;
      },
      orElse: () => null,
    );

    final canPop = GoRouter.maybeOf(context)?.canPop() ?? false;
    final preferredModule = preferredModuleAsync.valueOrNull;
    final showAgeBanner =
        child != null &&
        child.ageGroup != '6-9' &&
        (ageBannerDismissedAsync.valueOrNull ?? false) == false;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ModulesHeader(
                      childName: child?.name,
                      avatarUrl: resolveAvatarUrl(child?.avatarId),
                      currentStreak: child?.currentStreak ?? 0,
                      totalPoints: child?.totalPoints ?? 0,
                      canPop: canPop,
                      onBack: () => context.pop(),
                      onSwitchProfile: () => context.push('/profiles'),
                    ),
                    const SizedBox(height: 16),
                    if (showAgeBanner) ...[
                      _AgeGroupNoticeBanner(
                        ageGroupLabel: modulesAgeGroupLabel(child.ageGroup),
                        onDismiss: () async {
                          await ref
                              .read(childLearningPreferencesProvider)
                              .dismissAgeBanner(childId);
                          ref.invalidate(ageBannerDismissedProvider(childId));
                        },
                      ),
                      const SizedBox(height: 16),
                    ],
                    const _WelcomeBanner(),
                    const SizedBox(height: 20),
                    Text(
                      modulesGreeting(childName: child?.name),
                      style: GoogleFonts.literata(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Выбери раздел и продолжим спокойное обучение.',
                      style: GoogleFonts.nunito(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Разделы',
                      style: GoogleFonts.literata(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Каждый модуль — как новая глава книги',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),
          ),
          modulesAsync.when(
            loading: () => const SliverPadding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, AppSpacing.xxl),
              sliver: SliverToBoxAdapter(child: ModulesGridSkeleton()),
            ),
            error: (error, _) => SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorView(
                message: ErrorMessageMapper.map(error),
                onRetry: () =>
                    ref.read(modulesProvider(childId).notifier).refresh(),
              ),
            ),
            data: (modules) => SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, AppSpacing.xxl),
              sliver: modules.isEmpty
                  ? SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          'Пока нет доступных модулей',
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  : SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.78,
                          ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final module = modules[index];
                        return ModuleCard(
                          title: module.title,
                          progressPercent: module.progressPercent,
                          icon: ModuleIcons.fallbackIconFor(module.id),
                          iconAsset: ModuleIcons.assetFor(module.id),
                          accentColor: ModuleIcons.accentColorFor(module.id),
                          moduleId: module.id,
                          completedLessons: module.completedLessons,
                          totalLessons: module.totalLessons,
                          isRecommended:
                              preferredModule != null &&
                              preferredModule == module.id,
                          onTap: () => context.push(
                            '/child/$childId/learn/module/${module.id}',
                          ),
                        );
                      }, childCount: modules.length),
                    ),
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
    required this.avatarUrl,
    required this.currentStreak,
    required this.totalPoints,
    required this.canPop,
    required this.onBack,
    required this.onSwitchProfile,
  });

  final String? childName;
  final String? avatarUrl;
  final int currentStreak;
  final int totalPoints;
  final bool canPop;
  final VoidCallback onBack;
  final VoidCallback onSwitchProfile;

  @override
  Widget build(BuildContext context) {
    final initial = (childName != null && childName!.isNotEmpty)
        ? childName![0].toUpperCase()
        : 'م';

    return Row(
      children: [
        if (canPop) ...[
          Material(
            color: AppColors.surface,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onBack,
              customBorder: const CircleBorder(),
              child: Ink(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surface,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
        ClipOval(
          child: SizedBox(
            width: 42,
            height: 42,
            child: avatarUrl != null
                ? Image.network(
                    avatarUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => ColoredBox(
                      color: AppColors.primaryLight,
                      child: Center(
                        child: Text(
                          initial,
                          style: GoogleFonts.literata(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  )
                : ColoredBox(
                    color: AppColors.primaryLight,
                    child: Center(
                      child: Text(
                        initial,
                        style: GoogleFonts.literata(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                childName?.trim().isNotEmpty == true
                    ? childName!.trim()
                    : 'Профиль',
                style: GoogleFonts.literata(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                'Открытая книга знаний',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (currentStreak > 0) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.starBadge,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: AppColors.secondary,
                  size: 16,
                ),
                const SizedBox(width: 3),
                Text(
                  '$currentStreak',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.starBadge,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.star_rounded,
                size: 16,
                color: AppColors.secondary.withValues(alpha: 0.95),
              ),
              const SizedBox(width: 3),
              Text(
                '$totalPoints',
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        Tooltip(
          message: 'Сменить профиль',
          child: Material(
            color: AppColors.surface,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onSwitchProfile,
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 42,
                height: 42,
                child: Icon(
                  Icons.swap_horiz_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AgeGroupNoticeBanner extends StatelessWidget {
  const _AgeGroupNoticeBanner({
    required this.ageGroupLabel,
    required this.onDismiss,
  });

  final String ageGroupLabel;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.inputFill,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Мы готовим уроки специально для возраста $ageGroupLabel — '
                'пока показываем общий курс',
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  height: 1.35,
                ),
              ),
            ),
            IconButton(
              onPressed: onDismiss,
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              tooltip: 'Закрыть',
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.hero),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.hero),
          child: Image.asset(
            'assets/images/ahmad_welcome_alphabet.png',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const ColoredBox(
              color: AppColors.primaryLight,
              child: Center(
                child: Icon(
                  Icons.menu_book_rounded,
                  size: 56,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

