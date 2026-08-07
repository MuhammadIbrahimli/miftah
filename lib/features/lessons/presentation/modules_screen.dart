import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/utils/child_age.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/module_card.dart';
import '../../../shared/widgets/module_icons.dart';
import '../../../shared/widgets/skeletons/module_card_skeleton.dart';
import '../../../theme/kids_ui.dart';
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
    final ageBannerDismissedAsync = ref.watch(
      ageBannerDismissedProvider(childId),
    );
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
        !isAgeContentAvailable(child.age) &&
        (ageBannerDismissedAsync.valueOrNull ?? false) == false;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: _ModulesPatternBackground()),
          CustomScrollView(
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
                        const SizedBox(height: 14),
                        if (showAgeBanner) ...[
                          _AgeGroupNoticeBanner(
                            ageLabel: ageLabel(child.age),
                            onDismiss: () async {
                              await ref
                                  .read(childLearningPreferencesProvider)
                                  .dismissAgeBanner(childId);
                              ref.invalidate(
                                ageBannerDismissedProvider(childId),
                              );
                            },
                          ),
                          const SizedBox(height: 14),
                        ],
                        _ModulesHero(
                          childName: child?.name,
                          preferredModuleId: preferredModule,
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
                          style: kidsUiTextStyle(
                            fontSize: 13,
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
                              style: kidsUiTextStyle(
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
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final module = modules[index];
                            return ModuleCard(
                              title: module.title,
                              progressPercent: module.progressPercent,
                              icon: ModuleIcons.fallbackIconFor(module.id),
                              iconAsset: ModuleIcons.assetFor(module.id),
                              accentColor: ModuleIcons.accentColorFor(
                                module.id,
                              ),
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
        ],
      ),
    );
  }
}

/// Мягкий паттерн фона в духе path maps (холмы + точки), не плоский cream.
class _ModulesPatternBackground extends StatelessWidget {
  const _ModulesPatternBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.background),
        Opacity(
          opacity: 0.28,
          child: Image.asset(
            'assets/images/backgrounds/path_bg.png',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
        CustomPaint(painter: _ModulesSoftPatternPainter()),
        ColoredBox(color: AppColors.background.withValues(alpha: 0.55)),
      ],
    );
  }
}

class _ModulesSoftPatternPainter extends CustomPainter {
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

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        // Мягкий тёплый sage — зелёный, но светлее и теплее тёмного hero.
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE4EEDF),
            Color(0xFFD5E4D2),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          const BoxShadow(
            color: Color(0x332F4F3E),
            blurRadius: 0,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          if (canPop) ...[
            KidsIconButton(
              icon: Icons.chevron_left_rounded,
              onPressed: onBack,
              size: 40,
              iconSize: 26,
              color: AppColors.surface,
            ),
            const SizedBox(width: 8),
          ],
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.16),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipOval(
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
                              fontSize: 17,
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
                            fontSize: 17,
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
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Твоя книга знаний',
                  style: kidsUiTextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (currentStreak > 0) ...[
            _GameStatBadge(
              icon: Icons.local_fire_department_rounded,
              iconColor: const Color(0xFFE67E22),
              value: '$currentStreak',
              faceColor: const Color(0xFFFFF0E4),
            ),
            const SizedBox(width: 6),
          ],
          _GameStatBadge(
            icon: Icons.monetization_on_rounded,
            iconColor: AppColors.secondary,
            value: '$totalPoints',
            faceColor: AppColors.starBadge,
          ),
          const SizedBox(width: 6),
          Tooltip(
            message: 'Сменить профиль',
            child: KidsIconButton(
              icon: Icons.swap_horiz_rounded,
              onPressed: onSwitchProfile,
              size: 40,
              iconSize: 20,
              color: AppColors.surface,
            ),
          ),
        ],
      ),
    );
  }
}

/// Игровой бейдж streak / очков (огонёк / монетка).
class _GameStatBadge extends StatelessWidget {
  const _GameStatBadge({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.faceColor,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final Color faceColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 10, 6),
      decoration: BoxDecoration(
        color: faceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x332F4F3E),
            blurRadius: 0,
            offset: Offset(0, 3),
          ),
          BoxShadow(
            color: Color(0x142F4F3E),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 4),
          Text(
            value,
            style: kidsUiTextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Живой hero: объёмная «сцена» с маскотом, приветствием и целью.
class _ModulesHero extends StatelessWidget {
  const _ModulesHero({
    required this.childName,
    required this.preferredModuleId,
  });

  final String? childName;
  final String? preferredModuleId;

  static const _depth = 6.0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: _depth),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Подошва 3D.
          Positioned(
            left: 0,
            right: 0,
            top: _depth,
            bottom: -_depth,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF2A4536),
                borderRadius: BorderRadius.circular(AppRadius.hero),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.hero),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF3D6B52),
                  Color(0xFF2F4F3E),
                  Color(0xFF254034),
                ],
              ),
              border: Border.all(color: const Color(0xFF5A8A6C), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.22),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned(
                  right: -40,
                  top: -30,
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                ),
                Positioned(
                  left: -50,
                  bottom: -60,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.secondary.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                Positioned(
                  right: 70,
                  bottom: -20,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                        width: 2,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 10, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              modulesGreeting(childName: childName),
                              style: GoogleFonts.literata(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.22),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.flag_rounded,
                                    size: 16,
                                    color: AppColors.secondary.withValues(
                                      alpha: 0.95,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      modulesTodayGoal(
                                        preferredModuleId: preferredModuleId,
                                      ),
                                      style: kidsUiTextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white.withValues(
                                          alpha: 0.92,
                                        ),
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      Image.asset(
                        'assets/images/mascot/mascot_happy.png',
                        width: 108,
                        height: 108,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.menu_book_rounded,
                          size: 64,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AgeGroupNoticeBanner extends StatelessWidget {
  const _AgeGroupNoticeBanner({
    required this.ageLabel,
    required this.onDismiss,
  });

  final String ageLabel;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return KidsCard(
      color: AppColors.inputFill,
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      shadows: const [],
      border: Border.all(color: AppColors.border),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Мы готовим уроки специально для возраста $ageLabel — '
              'пока показываем общий курс',
              style: kidsUiTextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                height: 1.35,
              ),
            ),
          ),
          KidsIconButton(
            icon: Icons.close_rounded,
            onPressed: onDismiss,
            size: 34,
            iconSize: 16,
            color: AppColors.surface,
            iconColor: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
