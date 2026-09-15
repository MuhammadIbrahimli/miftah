import 'dart:math' as math;

import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../../../shared/widgets/seal_key_icon.dart';
import '../../../shared/widgets/skeletons/badge_card_skeleton.dart';
import '../../../shared/widgets/streak_calendar_strip.dart';
import '../../../theme/kids_ui.dart';
import '../../lessons/domain/models/module_summary.dart';
import '../../lessons/domain/streak_calendar.dart';
import '../../lessons/presentation/providers/modules.dart';
import '../../profiles/presentation/providers/children_list.dart';
import '../../progress/domain/models/progress.dart' as models;
import '../../progress/presentation/providers/progress.dart';
import '../domain/models/badge.dart';
import 'badge_icons.dart';
import 'providers/badges.dart';

/// Экран достижений: общий прогресс, отметки и печати с сервера.
class AchievementsScreen extends ConsumerWidget {
  /// Создаёт экран достижений для [childId].
  const AchievementsScreen({required this.childId, super.key});

  /// Идентификатор профиля ребёнка.
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modulesAsync = ref.watch(modulesProvider(childId));
    final progressAsync = ref.watch(progressProvider(childId));
    final badgesAsync = ref.watch(badgesProvider(childId));
    final childStats = ref.watch(
      childrenListProvider.select((childrenAsync) {
        final children = childrenAsync.valueOrNull;
        if (children == null) {
          return (streak: 0, points: 0, lastActivityDate: null as DateTime?);
        }
        for (final child in children) {
          if (child.id == childId) {
            return (
              streak: child.currentStreak,
              points: child.totalPoints,
              lastActivityDate: child.lastActivityDate,
            );
          }
        }
        return (streak: 0, points: 0, lastActivityDate: null as DateTime?);
      }),
    );
    final canPop = GoRouter.maybeOf(context)?.canPop() ?? false;

    final unlockedCount = badgesAsync.maybeWhen(
      data: (badges) => badges.where((b) => b.earned).length,
      orElse: () => 0,
    );
    final totalBadges = badgesAsync.maybeWhen(
      data: (badges) => badges.length,
      orElse: () => 0,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          LessonTopBar(
            title: 'Полка печатей',
            subtitle: totalBadges > 0
                ? 'Открыто $unlockedCount из $totalBadges'
                : 'Печати и отметки за старание',
            showBack: canPop,
            onBack: canPop ? () => context.pop() : null,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.starBadge,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SealKeyIcon(size: 18),
                  const SizedBox(width: 4),
                  Text(
                    '${childStats.points}',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: modulesAsync.when(
              loading: () => const AchievementsSkeleton(),
              error: (error, _) => ErrorView(
                message: ErrorMessageMapper.map(error),
                onRetry: () {
                  ref.read(modulesProvider(childId).notifier).refresh();
                  ref.read(progressProvider(childId).notifier).refresh();
                  ref.read(badgesProvider(childId).notifier).refresh();
                },
              ),
              data: (modules) {
                return badgesAsync.when(
                  loading: () => const AchievementsSkeleton(),
                  error: (error, _) => ErrorView(
                    message: ErrorMessageMapper.map(error),
                    onRetry: () {
                      ref.read(badgesProvider(childId).notifier).refresh();
                    },
                  ),
                  data: (badges) {
                    final progress =
                        progressAsync.valueOrNull ?? const <models.Progress>[];
                    return _AchievementsBody(
                      modules: modules,
                      progress: progress,
                      badges: badges,
                      currentStreak: childStats.streak,
                      totalPoints: childStats.points,
                      lastActivityDate: childStats.lastActivityDate,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AchievementsBody extends StatelessWidget {
  const _AchievementsBody({
    required this.modules,
    required this.progress,
    required this.badges,
    required this.currentStreak,
    required this.totalPoints,
    this.lastActivityDate,
  });

  final List<ModuleSummary> modules;
  final List<models.Progress> progress;
  final List<Badge> badges;
  final int currentStreak;
  final int totalPoints;
  final DateTime? lastActivityDate;

  @override
  Widget build(BuildContext context) {
    final totalLessons = modules.fold<int>(0, (sum, m) => sum + m.totalLessons);
    final completedLessons = modules.fold<int>(
      0,
      (sum, m) => sum + m.completedLessons,
    );
    final overallPercent = totalLessons == 0
        ? 0
        : ((completedLessons / totalLessons) * 100).round();
    final totalStars = progress.fold<int>(0, (sum, item) => sum + item.stars);

    final unlockedSeals = badges.where((b) => b.earned).length;

    final headerChildren = <Widget>[
      _BookShelfHero(
        totalPoints: totalPoints,
        overallPercent: overallPercent,
        completedLessons: completedLessons,
        totalStars: totalStars,
        unlockedSeals: unlockedSeals,
        totalSeals: badges.length,
        modules: modules,
      ),
      const SizedBox(height: 12),
      StreakCalendarStrip(
        key: kStreakCalendarStripKey,
        currentStreak: currentStreak,
        days: buildStreakCalendarDays(
          currentStreak: currentStreak,
          lastActivityDate: lastActivityDate,
          progress: progress,
        ),
      ),
      const SizedBox(height: 22),
      Text(
        'Печати книги',
        style: TextStyle(
          fontFamily: 'Literata',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'Каждая печать — след доброго успеха',
        style: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      ),
    ];

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          sliver: SliverList.list(children: headerChildren),
        ),
        if (badges.isEmpty)
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 80),
            sliver: SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.workspace_premium_rounded,
                title: 'Первая печать уже близко — открой страницу урока!',
                subtitle: 'За старание появляются отметки и печати.',
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 80),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.88,
              ),
              itemCount: badges.length,
              itemBuilder: (context, index) {
                return RepaintBoundary(child: _BadgeCard(badge: badges[index]));
              },
            ),
          ),
      ],
    );
  }
}

/// Один hero: глава пути, отметки и печати — без дашборда из трёх карточек.
class _BookShelfHero extends StatelessWidget {
  const _BookShelfHero({
    required this.totalPoints,
    required this.overallPercent,
    required this.completedLessons,
    required this.totalStars,
    required this.unlockedSeals,
    required this.totalSeals,
    required this.modules,
  });

  final int totalPoints;
  final int overallPercent;
  final int completedLessons;
  final int totalStars;
  final int unlockedSeals;
  final int totalSeals;
  final List<ModuleSummary> modules;

  static const _pointsPerLevel = 100;

  @override
  Widget build(BuildContext context) {
    final level = (totalPoints / _pointsPerLevel).floor() + 1;
    final pointsIntoLevel = totalPoints % _pointsPerLevel;
    final progress = pointsIntoLevel / _pointsPerLevel;
    final sealsPhrase = totalSeals == 0
        ? 'Книга только открывается'
        : unlockedSeals == 0
        ? 'Пока ни одной печати — впереди открытия'
        : 'Ты открыл $unlockedSeals ${_sealWord(unlockedSeals)}';

    return KidsCard(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SealKeyIcon(size: 44, semanticLabel: 'Печать Miftah'),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Глава $level',
                      style: TextStyle(
                        fontFamily: 'Literata',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      sealsPhrase,
                      style: kidsUiTextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              _MiniRing(percent: overallPercent),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.small),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.secondary),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                'В книге: $totalPoints',
                style: kidsUiTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                '$pointsIntoLevel/$_pointsPerLevel · до следующей главы',
                style: kidsUiTextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HeroStatChip(
                icon: Icons.auto_stories_rounded,
                iconColor: AppColors.secondary,
                label: '$totalStars отметок',
              ),
              _HeroStatChip(
                icon: Icons.auto_stories_rounded,
                iconColor: AppColors.primary,
                label: '$completedLessons уроков',
              ),
              _HeroStatChip(
                icon: Icons.workspace_premium_rounded,
                iconColor: AppColors.streak,
                label: '$unlockedSeals/$totalSeals печатей',
              ),
            ],
          ),
          if (modules.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final module in modules)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softChip,
                      borderRadius: BorderRadius.circular(AppRadius.small),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      '${module.title}: '
                      '${module.completedLessons}/'
                      '${module.totalLessons}',
                      style: kidsUiTextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _sealWord(int n) {
    final mod10 = n % 10;
    final mod100 = n % 100;
    if (mod10 == 1 && mod100 != 11) {
      return 'печать';
    }
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return 'печати';
    }
    return 'печатей';
  }
}

class _HeroStatChip extends StatelessWidget {
  const _HeroStatChip({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.softChip,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: iconColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: kidsUiTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniRing extends StatelessWidget {
  const _MiniRing({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(56, 56),
            painter: _RingProgressPainter(
              progress: percent / 100,
              trackColor: AppColors.primary.withValues(alpha: 0.12),
              progressColor: AppColors.secondary,
              strokeWidth: 5,
              radius: 22,
            ),
          ),
          Text(
            '$percent%',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _RingProgressPainter extends CustomPainter {
  _RingProgressPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
    required this.radius,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, 2 * math.pi, false, trackPaint);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingProgressPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _BadgeCard extends StatefulWidget {
  const _BadgeCard({required this.badge});

  final Badge badge;

  @override
  State<_BadgeCard> createState() => _BadgeCardState();
}

class _BadgeCardState extends State<_BadgeCard>
    with SingleTickerProviderStateMixin {
  AnimationController? _shineController;

  @override
  void initState() {
    super.initState();
    if (widget.badge.earned) {
      _shineController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2400),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _shineController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final badge = widget.badge;
    final unlocked = badge.earned;
    final iconData = badgeIconData(badge.iconName);
    final earnedLabel = badge.earnedAt != null
        ? formatBadgeEarnedAt(badge.earnedAt!)
        : 'Получено';

    return KidsCard(
      color: unlocked
          ? AppColors.surface
          : AppColors.primaryLight.withValues(alpha: 0.28),
      shadows: unlocked ? null : const [],
      border: Border.all(
        color: unlocked
            ? Colors.white
            : AppColors.border.withValues(alpha: 0.7),
        width: unlocked ? 2 : 1.5,
      ),
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      if (unlocked && _shineController != null)
                        AnimatedBuilder(
                          animation: _shineController!,
                          builder: (context, _) {
                            final t = _shineController!.value;
                            return Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.secondary.withValues(
                                      alpha:
                                          0.18 +
                                          0.22 *
                                              math.sin(t * math.pi * 2).abs(),
                                    ),
                                    blurRadius: 14,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      if (unlocked)
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.starBadge,
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                          child: Icon(
                            iconData,
                            size: 28,
                            color: AppColors.secondary,
                          ),
                        )
                      else
                        _LockedSealSlot(icon: iconData),
                      if (!unlocked)
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.surface,
                              border: Border.all(
                                color: AppColors.border,
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.10,
                                  ),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.lock_rounded,
                              size: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  badge.title,
                  style: kidsUiTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: unlocked
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  unlocked ? earnedLabel : 'Ещё не открыта',
                  style: kidsUiTextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          if (unlocked)
            Positioned(
              top: 6,
              right: 6,
              child: const SealKeyIcon(
                size: 22,
                semanticLabel: 'Открытая печать',
              ),
            ),
        ],
      ),
    );
  }
}

/// Силуэт пустого слота печати на полке.
class _LockedSealSlot extends StatelessWidget {
  const _LockedSealSlot({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedCirclePainter(color: AppColors.border, strokeWidth: 1.8),
      child: Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFE8E2D8).withValues(alpha: 0.85),
        ),
        child: Opacity(
          opacity: 0.38,
          child: Icon(icon, size: 28, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  _DashedCirclePainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) - strokeWidth;
    const dashCount = 18;
    const dashSweep = (2 * math.pi) / dashCount * 0.45;
    const gapSweep = (2 * math.pi) / dashCount * 0.55;

    var start = -math.pi / 2;
    for (var i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        dashSweep,
        false,
        paint,
      );
      start += dashSweep + gapSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

