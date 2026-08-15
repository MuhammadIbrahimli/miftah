import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/utils/child_age.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/skeletons/shimmer_box.dart';
import '../../../theme/kids_ui.dart';
import '../../onboarding/data/child_learning_preferences.dart';
import '../../profiles/domain/avatar_url.dart';
import '../../profiles/domain/models/child.dart';
import '../../profiles/domain/style/avatar_frames.dart';
import '../../profiles/domain/style/child_style_prefs.dart';
import '../../profiles/domain/style/child_themes.dart';
import '../../profiles/presentation/providers/active_child_session.dart';
import '../../profiles/presentation/providers/children_list.dart';
import '../../profiles/presentation/widgets/avatar_with_frame.dart';
import '../../profiles/presentation/widgets/child_chrome_background.dart';
import '../domain/daily_goal.dart';
import '../domain/models/map_island.dart';
import '../domain/models/module_summary.dart';
import 'modules_greeting.dart';
import 'modules_map_screen.dart';
import 'providers/daily_goal.dart';
import 'providers/modules.dart';
import 'providers/modules_screen_hints.dart';
import 'widgets/daily_goal_picker_sheet.dart';
import 'widgets/module_path_palette.dart';

/// Экран модулей: шапка профиля + приветствие + карта островов.
class ModulesScreen extends ConsumerWidget {
  /// Создаёт экран модулей для [childId].
  const ModulesScreen({required this.childId, super.key});

  /// Идентификатор профиля ребёнка из маршрута.
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modulesAsync = ref.watch(modulesProvider(childId));
    final child = ref.watch(
      childrenListProvider.select((childrenAsync) {
        final children = childrenAsync.valueOrNull;
        if (children == null) {
          return null;
        }
        for (final item in children) {
          if (item.id == childId) {
            return item;
          }
        }
        return null;
      }),
    );
    final preferredModuleAsync = ref.watch(preferredModuleProvider(childId));
    final dailyGoal = ref.watch(dailyGoalProvider(childId));
    final ageBannerDismissedAsync = ref.watch(
      ageBannerDismissedProvider(childId),
    );
    final canPop = GoRouter.maybeOf(context)?.canPop() ?? false;
    final preferredModule = preferredModuleAsync.valueOrNull;
    final showAgeBanner =
        child != null &&
        !isAgeContentAvailable(child.age) &&
        (ageBannerDismissedAsync.valueOrNull ?? false) == false;
    final style = child != null
        ? ChildStylePrefs.fromChild(child)
        : ChildStylePrefs.defaults;
    final chromeSurface = chromeThemeSurface(style.themeId);

    return Scaffold(
      backgroundColor: chromeSurface,
      body: Stack(
        children: [
          Positioned.fill(child: ColoredBox(color: chromeSurface)),
          if (modulesAsync.hasValue)
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 280,
              child: ColoredBox(color: ModulePathPalette.groundDeep),
            ),
          modulesAsync.when(
            skipLoadingOnReload: true,
            skipLoadingOnRefresh: true,
            loading: () => _ModulesShell(
              backgroundColor: chromeSurface,
              header: _buildHeader(
                context: context,
                ref: ref,
                child: child,
                style: style,
                canPop: canPop,
                showAgeBanner: showAgeBanner,
                dailyGoal: dailyGoal,
                modules: const [],
                mapTitle: true,
              ),
              body: const _ModulesMapSkeleton(),
            ),
            error: (error, _) => ErrorView(
              message: ErrorMessageMapper.map(error),
              onRetry: () =>
                  ref.read(modulesProvider(childId).notifier).refresh(),
            ),
            data: (modules) {
              final islands = MapIsland.fromSummaries(
                modules,
                preferredModuleId: preferredModule,
                dailyGoalComplete: dailyGoal.isComplete,
              );

              return ModulesMapScreen(
                islands: islands,
                blendTopColor: chromeSurface,
                header: _buildHeader(
                  context: context,
                  ref: ref,
                  child: child,
                  style: style,
                  canPop: canPop,
                  showAgeBanner: showAgeBanner,
                  dailyGoal: dailyGoal,
                  modules: modules,
                  mapTitle: true,
                ),
                onIslandTap: (island) =>
                    context.push('/child/$childId/learn/module/${island.id}'),
                onIslandLongPress: (island) async {
                  await setDailyGoalModule(
                    ref,
                    childId: childId,
                    moduleId: island.id,
                  );
                  if (!context.mounted) {
                    return;
                  }
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          '«${island.title}» — цель на сегодня',
                          style: kidsUiTextStyle(
                            fontSize: 14,
                            color: AppColors.surface,
                          ),
                        ),
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(milliseconds: 1200),
                      ),
                    );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeader({
    required BuildContext context,
    required WidgetRef ref,
    required Child? child,
    required ChildStylePrefs style,
    required bool canPop,
    required bool showAgeBanner,
    required DailyGoalState dailyGoal,
    required List<ModuleSummary> modules,
    required bool mapTitle,
  }) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ModulesHeader(
              childName: child?.name,
              avatarUrl: resolveAvatarUrl(child?.avatarId),
              frameId: style.avatarFrameId,
              currentStreak: child?.currentStreak ?? 0,
              totalPoints: child?.totalPoints ?? 0,
              canPop: canPop,
              onBack: () => context.pop(),
              onSwitchProfile: () {
                ref.read(activeChildIdProvider.notifier).clear();
                context.push('/profiles');
              },
            ),
            const SizedBox(height: 14),
            if (showAgeBanner && child != null) ...[
              _AgeGroupNoticeBanner(
                ageLabel: ageLabel(child.age),
                onDismiss: () async {
                  await ref
                      .read(childLearningPreferencesProvider)
                      .dismissAgeBanner(childId);
                  ref.invalidate(ageBannerDismissedProvider(childId));
                },
              ),
              const SizedBox(height: 14),
            ],
            _ModulesGreetingBand(
              childName: child?.name,
              goal: dailyGoal,
              themeId: style.themeId,
              onTap: modules.isEmpty
                  ? null
                  : () => DailyGoalPickerSheet.show(
                      context,
                      childId: childId,
                      modules: modules,
                      selectedModuleId: dailyGoal.preferredModuleId,
                    ),
            ),
            const SizedBox(height: 16),
            if (mapTitle) ...[
              Text(
                'Твоя карта',
                style: TextStyle(
                  fontFamily: 'Literata',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Выбери остров и отправляйся в путь',
                style: kidsUiTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
            ],
          ],
        ),
      ),
    );
  }
}

class _ModulesHeader extends StatelessWidget {
  const _ModulesHeader({
    required this.childName,
    required this.avatarUrl,
    required this.frameId,
    required this.currentStreak,
    required this.totalPoints,
    required this.canPop,
    required this.onBack,
    required this.onSwitchProfile,
  });

  final String? childName;
  final String? avatarUrl;
  final AvatarFrameId frameId;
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
        color: chromeHeaderSurface(),
        borderRadius: AppRadius.kidsCardBorderRadius,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.22),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.16),
            blurRadius: 16,
            offset: const Offset(0, 6),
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
          AvatarWithFrame(
            avatarUrl: avatarUrl,
            initial: initial,
            frameId: frameId,
            size: 44,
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
                  style: TextStyle(
                    fontFamily: 'Literata',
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
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          _JourneyStatsChip(
            currentStreak: currentStreak,
            totalPoints: totalPoints,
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

class _JourneyStatsChip extends StatelessWidget {
  const _JourneyStatsChip({
    required this.currentStreak,
    required this.totalPoints,
  });

  final int currentStreak;
  final int totalPoints;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.softChip,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (currentStreak > 0) ...[
            Icon(Icons.auto_stories_rounded, size: 15, color: AppColors.streak),
            const SizedBox(width: 4),
            Text(
              '$currentStreak',
              style: kidsUiTextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Container(width: 1, height: 12, color: AppColors.border),
            ),
          ],
          Icon(Icons.star_rounded, size: 15, color: AppColors.secondary),
          const SizedBox(width: 4),
          Text(
            '$totalPoints',
            style: kidsUiTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModulesGreetingBand extends StatelessWidget {
  const _ModulesGreetingBand({
    required this.childName,
    required this.goal,
    required this.themeId,
    this.onTap,
  });

  final String? childName;
  final DailyGoalState goal;
  final ChildThemeId themeId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final gradient = chromeGreetingGradient(themeId);
    final complete = goal.isComplete;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.kidsCardBorderRadius,
        child: Ink(
          padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradient,
            ),
            borderRadius: AppRadius.kidsCardBorderRadius,
            border: Border.all(
              color: complete
                  ? AppColors.success.withValues(alpha: 0.5)
                  : AppColors.secondary.withValues(alpha: 0.45),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.secondary.withValues(alpha: 0.18),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text.rich(
                      TextSpan(
                        style: TextStyle(
                          fontFamily: 'Literata',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                        children: [
                          TextSpan(
                            text: modulesGreetingPrefix(),
                            style: TextStyle(
                              color: Color.lerp(
                                AppColors.primary,
                                AppColors.success,
                                0.35,
                              ),
                            ),
                          ),
                          TextSpan(
                            text: modulesGreetingNameSuffix(
                              childName: childName,
                            )!,
                            style: TextStyle(color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      modulesTodayGoal(
                        preferredModuleId: goal.preferredModuleId,
                        goal: goal,
                      ),
                      style: kidsUiTextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: complete
                            ? AppColors.success
                            : AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      modulesTodayGoalProgress(goal),
                      style: kidsUiTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (!complete) ...[
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: goal.progressFraction,
                          minHeight: 6,
                          backgroundColor: AppColors.surface.withValues(
                            alpha: 0.55,
                          ),
                          valueColor: AlwaysStoppedAnimation(
                            AppColors.secondary,
                          ),
                        ),
                      ),
                    ],
                    if (onTap != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Нажми, чтобы сменить цель',
                        style: kidsUiTextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary.withValues(
                            alpha: 0.85,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 4),
              if (complete)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 52,
                    color: AppColors.success.withValues(alpha: 0.9),
                  ),
                )
              else
                Image.asset(
                  'assets/images/mascot/mascot_happy.png',
                  width: 88,
                  height: 88,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.menu_book_rounded,
                    size: 56,
                    color: AppColors.primary.withValues(alpha: 0.55),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModulesShell extends StatelessWidget {
  const _ModulesShell({
    required this.backgroundColor,
    required this.header,
    required this.body,
  });

  final Color backgroundColor;
  final Widget header;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: ColoredBox(color: backgroundColor, child: header),
        ),
        SliverToBoxAdapter(child: body),
      ],
    );
  }
}

/// Плейсхолдер карты: тот же фон, без «вспышки» чужих цветов.
class _ModulesMapSkeleton extends StatelessWidget {
  const _ModulesMapSkeleton();

  static const _spots = <(double, double)>[
    (0.22, 0.06),
    (0.72, 0.30),
    (0.28, 0.54),
    (0.70, 0.78),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    const height = 720.0;
    return ShimmerGroup(
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.background,
                      ModulePathPalette.groundLight,
                      ModulePathPalette.groundMid,
                    ],
                    stops: const [0, 0.14, 1],
                  ),
                ),
              ),
            ),
            for (var i = 0; i < _spots.length; i++)
              Positioned(
                left: width * _spots[i].$1 - 74,
                top: height * _spots[i].$2,
                child: const _IslandShimmerCard(),
              ),
          ],
        ),
      ),
    );
  }
}

class _IslandShimmerCard extends StatelessWidget {
  const _IslandShimmerCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 148,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          ShimmerBox(width: 64, height: 64, borderRadius: 16),
          SizedBox(height: 12),
          ShimmerBox(width: 100, height: 14, borderRadius: 8),
          SizedBox(height: 8),
          ShimmerBox(width: 64, height: 10, borderRadius: 8),
          SizedBox(height: 12),
          ShimmerBox(width: 72, height: 14, borderRadius: 8),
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
          Padding(
            padding: const EdgeInsets.only(top: 2),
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
