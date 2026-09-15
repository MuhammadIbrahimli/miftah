import '../../progress/domain/models/progress.dart';
import 'daily_goal.dart';
import 'models/lesson.dart';

/// Цель CTA «сегодняшняя глава»: модуль и опционально конкретный урок.
class TodayChapterTarget {
  /// Создаёт цель дня для навигации с главной.
  const TodayChapterTarget({
    required this.moduleId,
    this.lessonId,
    this.isRetry = false,
  });

  /// Модуль из preferred / онбординга.
  final String moduleId;

  /// Урок для прямого перехода; `null` — открыть карту модуля.
  final String? lessonId;

  /// Повтор после слабого результата (1★).
  final bool isRetry;
}

/// Решает, какой урок предложить CTA «сегодняшняя глава».
///
/// Правила (без ML):
/// - нет preferred → `null` (ребёнок выбирает раздел);
/// - последний завершённый урок preferred-модуля с 1★ → повтор этого урока;
/// - иначе → первый незавершённый по `order` (как `current` в [buildLessonPathNodes]);
/// - все уроки пройдены → только [moduleId] без lessonId.
TodayChapterTarget? resolveTodayChapter({
  required String? preferredModuleId,
  required List<Progress> progress,
  required List<Lesson> lessonsInPreferredModule,
}) {
  if (preferredModuleId == null || preferredModuleId.isEmpty) {
    return null;
  }

  final sorted = [...lessonsInPreferredModule]
    ..sort((a, b) => a.order.compareTo(b.order));

  final inPreferred =
      progress.where((item) {
        if (!item.completed) {
          return false;
        }
        return moduleIdsMatch(item.lesson.moduleId, preferredModuleId);
      }).toList()..sort((a, b) {
        final aAt = a.completedAt ?? a.updatedAt;
        final bAt = b.completedAt ?? b.updatedAt;
        return bAt.compareTo(aAt);
      });

  if (inPreferred.isNotEmpty && inPreferred.first.stars == 1) {
    return TodayChapterTarget(
      moduleId: preferredModuleId,
      lessonId: inPreferred.first.lessonId,
      isRetry: true,
    );
  }

  final completedIds = {
    for (final item in progress)
      if (item.completed &&
          moduleIdsMatch(item.lesson.moduleId, preferredModuleId))
        item.lessonId,
  };

  for (final lesson in sorted) {
    if (!completedIds.contains(lesson.id)) {
      return TodayChapterTarget(
        moduleId: preferredModuleId,
        lessonId: lesson.id,
      );
    }
  }

  return TodayChapterTarget(moduleId: preferredModuleId);
}
