import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/lesson_card.dart';
import '../../../shared/widgets/skeletons/lesson_card_skeleton.dart';
import '../../../theme/kids_ui.dart';
import '../../profiles/domain/avatar_url.dart';
import '../../profiles/presentation/providers/children_list.dart';
import '../../progress/domain/models/progress.dart';
import '../../progress/presentation/providers/progress.dart'
    show progressProvider;
import '../domain/models/module.dart';
import 'alphabet_module_body.dart';
import 'dua_module_body.dart';
import 'god_names_module_body.dart';
import 'prophets_module_body.dart';
import 'providers/lessons.dart';
import 'surahs_module_body.dart';

/// Экран списка уроков выбранного модуля.
class ModuleLessonsScreen extends ConsumerWidget {
  /// Создаёт экран уроков модуля [moduleId] для [childId].
  const ModuleLessonsScreen({
    required this.childId,
    required this.moduleId,
    super.key,
  });

  /// Идентификатор профиля ребёнка из маршрута.
  final String childId;

  /// Идентификатор модуля из маршрута.
  final String moduleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lessonsAsync = ref.watch(lessonsProvider(childId));
    final progressAsync = ref.watch(progressProvider(childId));
    final childrenAsync = ref.watch(childrenListProvider);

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
    final totalPoints = child?.totalPoints ?? 0;
    final avatarUrl = resolveAvatarUrl(child?.avatarId);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: lessonsAsync.when(
        loading: () => const Column(
          children: [
            SizedBox(height: 72),
            Expanded(child: LessonsListSkeleton()),
          ],
        ),
        error: (error, _) => ErrorView(
          message: ErrorMessageMapper.map(error),
          onRetry: () => ref.read(lessonsProvider(childId).notifier).refresh(),
        ),
        data: (modules) {
          final match = modules.where((m) => m.id == moduleId);
          if (match.isEmpty) {
            return Center(
              child: Text(
                'Модуль не найден',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
            );
          }
          final module = match.first;
          final progressByLessonId = {
            for (final item in progressAsync.valueOrNull ?? const <Progress>[])
              item.lessonId: item,
          };

          if (module.id == 'alphabet') {
            return AlphabetModuleBody(
              childId: childId,
              module: module,
              progressByLessonId: progressByLessonId,
              totalPoints: totalPoints,
              avatarUrl: avatarUrl,
            );
          }

          if (module.id == 'surahs') {
            return SurahsModuleBody(
              childId: childId,
              module: module,
              progressByLessonId: progressByLessonId,
              totalPoints: totalPoints,
              avatarUrl: avatarUrl,
            );
          }

          if (module.id == 'prophets') {
            return ProphetsModuleBody(
              childId: childId,
              module: module,
              progressByLessonId: progressByLessonId,
              totalPoints: totalPoints,
              avatarUrl: avatarUrl,
            );
          }

          if (module.id == 'dua') {
            return DuaModuleBody(
              childId: childId,
              module: module,
              progressByLessonId: progressByLessonId,
              totalPoints: totalPoints,
              avatarUrl: avatarUrl,
            );
          }

          if (module.id == 'god_names') {
            return GodNamesModuleBody(
              childId: childId,
              module: module,
              progressByLessonId: progressByLessonId,
              totalPoints: totalPoints,
              avatarUrl: avatarUrl,
            );
          }

          return _ModuleLessonsBody(
            childId: childId,
            module: module,
            progressByLessonId: progressByLessonId,
          );
        },
      ),
    );
  }
}

class _ModuleLessonsBody extends StatelessWidget {
  const _ModuleLessonsBody({
    required this.childId,
    required this.module,
    required this.progressByLessonId,
  });

  final String childId;
  final Module module;
  final Map<String, Progress> progressByLessonId;

  @override
  Widget build(BuildContext context) {
    final completedCount = module.lessons
        .where((l) => progressByLessonId[l.id]?.completed ?? false)
        .length;
    final total = module.lessons.length;
    final percent = total == 0 ? 0 : ((completedCount / total) * 100).round();

    // Первый незавершённый открытый урок — «текущий».
    String? currentLessonId;
    for (final lesson in module.lessons) {
      final route = _lessonRoute(module.id, childId, lesson.id);
      final done = progressByLessonId[lesson.id]?.completed ?? false;
      if (route != null && !done) {
        currentLessonId = lesson.id;
        break;
      }
    }

    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                bottom: BorderSide(
                  color: AppColors.primary.withValues(alpha: 0.08),
                ),
              ),
            ),
            child: Row(
              children: [
                KidsIconButton(
                  icon: Icons.chevron_left_rounded,
                  onPressed: () => context.pop(),
                  size: 40,
                  iconSize: 28,
                  color: AppColors.primaryLight,
                  iconColor: AppColors.primary,
                  borderColor: AppColors.primaryLight,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module.title,
                        style: TextStyle(
                          fontFamily: 'Literata',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '$completedCount из $total завершено',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _ProgressRing(percent: percent),
              ],
            ),
          ),
        ),
        Expanded(
          child: module.lessons.isEmpty
              ? Center(
                  child: Text(
                    'В этом модуле пока нет уроков',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, AppSpacing.l),
                  itemCount: module.lessons.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final lesson = module.lessons[index];
                    final progress = progressByLessonId[lesson.id];
                    final completed = progress?.completed ?? false;
                    final stars = progress?.stars ?? 0;
                    final route = _lessonRoute(module.id, childId, lesson.id);
                    final canOpen = route != null;
                    final isCurrent = canOpen && lesson.id == currentLessonId;

                    final status = !canOpen
                        ? LessonCardStatus.locked
                        : completed
                        ? LessonCardStatus.completed
                        : isCurrent
                        ? LessonCardStatus.current
                        : LessonCardStatus.available;

                    return LessonCard(
                      title: '${index + 1}. ${lesson.title}',
                      stars: stars,
                      progress: completed ? 1.0 : 0.0,
                      isLocked: !canOpen,
                      status: status,
                      showContinueBadge: isCurrent,
                      onTap: canOpen ? () => context.push(route) : null,
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: CustomPaint(
        painter: _RingPainter(percent: percent / 100),
        child: Center(
          child: Text(
            '$percent%',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.percent});

  final double percent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const stroke = 3.0;
    final radius = (size.width - stroke) / 2;
    final bg = Paint()
      ..color = AppColors.primaryLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final fg = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bg);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * percent,
      false,
      fg,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.percent != percent;
}

/// Маршрут экрана урока по типу модуля или `null`, если модуль ещё не открыт.
String? _lessonRoute(String moduleId, String childId, String lessonId) {
  return switch (moduleId) {
    'alphabet' => '/letter-lesson/$childId/$lessonId',
    'surahs' => '/surah-lesson/$childId/$lessonId',
    'prophets' => '/story-lesson/$childId/$lessonId',
    'dua' => '/dua-lesson/$childId/$lessonId',
    'god_names' => '/god-names-lesson/$childId/$lessonId',
    _ => null,
  };
}
