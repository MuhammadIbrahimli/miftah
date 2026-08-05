import 'dart:math' as math;

import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../../../shared/widgets/skeletons/badge_card_skeleton.dart';
import '../../lessons/domain/models/module_summary.dart';
import '../../lessons/presentation/providers/modules.dart';
import '../../profiles/presentation/providers/children_list.dart';
import '../../progress/domain/models/progress.dart' as models;
import '../../progress/presentation/providers/progress.dart';
import '../domain/models/badge.dart';
import 'badge_icons.dart';
import 'providers/badges.dart';

/// Экран достижений: общий прогресс, звёзды и бейджи с сервера.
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
    final childrenAsync = ref.watch(childrenListProvider);
    final childStats = childrenAsync.maybeWhen(
      data: (children) {
        for (final child in children) {
          if (child.id == childId) {
            return (streak: child.currentStreak, points: child.totalPoints);
          }
        }
        return (streak: 0, points: 0);
      },
      orElse: () => (streak: 0, points: 0),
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
            title: 'Достижения',
            subtitle: totalBadges > 0
                ? '$unlockedCount из $totalBadges получено'
                : 'Звёзды и награды за старание',
            showBack: canPop,
            onBack: canPop ? () => context.pop() : null,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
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
                  const SizedBox(width: 4),
                  Text(
                    '${childStats.points}',
                    style: GoogleFonts.nunito(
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
  });

  final List<ModuleSummary> modules;
  final List<models.Progress> progress;
  final List<Badge> badges;
  final int currentStreak;
  final int totalPoints;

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

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 80),
      children: [
        _LevelPointsCard(totalPoints: totalPoints),
        const SizedBox(height: 12),
        _StreakCard(currentStreak: currentStreak),
        const SizedBox(height: 12),
        _ProgressSummaryCard(
          overallPercent: overallPercent,
          completedLessons: completedLessons,
          totalStars: totalStars,
          modules: modules,
        ),
        const SizedBox(height: 24),
        Text(
          'Бейджи',
          style: GoogleFonts.literata(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Награды за добрые успехи',
          style: GoogleFonts.nunito(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 14),
        if (badges.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: EmptyState(
              icon: Icons.emoji_events_rounded,
              title: 'Первая награда уже близко — пройдите урок!',
              subtitle: 'За старание появляются звёзды и бейджи.',
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.92,
            ),
            itemCount: badges.length,
            itemBuilder: (context, index) {
              return _BadgeCard(badge: badges[index]);
            },
          ),
      ],
    );
  }
}

class _LevelPointsCard extends StatelessWidget {
  const _LevelPointsCard({required this.totalPoints});

  final int totalPoints;

  static const _pointsPerLevel = 100;

  @override
  Widget build(BuildContext context) {
    final level = (totalPoints / _pointsPerLevel).floor() + 1;
    final pointsIntoLevel = totalPoints % _pointsPerLevel;
    final progress = pointsIntoLevel / _pointsPerLevel;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryLight,
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Уровень $level',
                      style: GoogleFonts.literata(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Всего очков: $totalPoints',
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$pointsIntoLevel/$_pointsPerLevel',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.secondary,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'До уровня ${level + 1}',
            style: GoogleFonts.nunito(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.currentStreak});

  final int currentStreak;

  @override
  Widget build(BuildContext context) {
    final daysLabel = _streakDaysLabel(currentStreak);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.starBadge,
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              color: AppColors.secondary,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$currentStreak',
                  style: GoogleFonts.literata(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    color: AppColors.secondary,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$daysLabel подряд',
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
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

/// Подпись «N день/дня/дней» для стрика.
String _streakDaysLabel(int days) {
  final mod100 = days % 100;
  final mod10 = days % 10;
  if (mod100 >= 11 && mod100 <= 14) {
    return '$days дней';
  }
  if (mod10 == 1) {
    return '$days день';
  }
  if (mod10 >= 2 && mod10 <= 4) {
    return '$days дня';
  }
  return '$days дней';
}

class _ProgressSummaryCard extends StatelessWidget {
  const _ProgressSummaryCard({
    required this.overallPercent,
    required this.completedLessons,
    required this.totalStars,
    required this.modules,
  });

  final int overallPercent;
  final int completedLessons;
  final int totalStars;
  final List<ModuleSummary> modules;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _ProgressCardArcsPainter()),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CircularProgressRing(percent: overallPercent),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Общий прогресс',
                        style: GoogleFonts.literata(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$completedLessons уроков завершено',
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$totalStars звёзд заработано',
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final module in modules)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${module.title}: '
                                '${module.completedLessons}/'
                                '${module.totalLessons}',
                                style: GoogleFonts.nunito(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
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

class _CircularProgressRing extends StatelessWidget {
  const _CircularProgressRing({required this.percent});

  final int percent;

  static const _radius = 34.0;
  static const _strokeWidth = 6.0;
  static const _size = 80.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(_size, _size),
            painter: _RingProgressPainter(
              progress: percent / 100,
              trackColor: Colors.white.withValues(alpha: 0.2),
              progressColor: AppColors.secondary,
              strokeWidth: _strokeWidth,
              radius: _radius,
            ),
          ),
          Text(
            '$percent%',
            style: GoogleFonts.nunito(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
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

class _ProgressCardArcsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void drawArc(double left, double right, double peakY, double stroke) {
      final paint = Paint()
        ..color = Colors.white.withValues(alpha: 0.1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke;
      final path = Path()
        ..moveTo(left, h)
        ..cubicTo(
          left + (w / 2 - left) * 0.35,
          peakY,
          right - (right - w / 2) * 0.35,
          peakY,
          right,
          h,
        );
      canvas.drawPath(path, paint);
    }

    drawArc(-10, w + 10, h * 0.25, 1.5);
    drawArc(20, w - 20, h * 0.42, 0.8);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({required this.badge});

  final Badge badge;

  @override
  Widget build(BuildContext context) {
    final unlocked = badge.earned;
    final earnedLabel = badge.earnedAt != null
        ? formatBadgeEarnedAt(badge.earnedAt!)
        : 'Получено';

    return Opacity(
      opacity: unlocked ? 1 : 0.72,
      child: Container(
        decoration: BoxDecoration(
          color: unlocked ? AppColors.surface : AppColors.primaryLight.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(AppRadius.card),
          boxShadow: unlocked
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: unlocked
                          ? AppColors.starBadge
                          : AppColors.letterLocked.withValues(alpha: 0.35),
                    ),
                    child: Icon(
                      unlocked
                          ? badgeIconData(badge.iconName)
                          : Icons.lock_rounded,
                      size: unlocked ? 26 : 20,
                      color: unlocked
                          ? AppColors.secondary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    badge.title,
                    style: GoogleFonts.nunito(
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
                    unlocked ? earnedLabel : 'Ещё не получено',
                    style: GoogleFonts.nunito(
                      fontSize: 10,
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
                top: 8,
                right: 8,
                child: Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: AppColors.secondary.withValues(alpha: 0.85),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
