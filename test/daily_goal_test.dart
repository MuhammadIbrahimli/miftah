import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/daily_goal.dart';
import 'package:miftah/features/progress/domain/models/progress.dart';
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';

void main() {
  final lessonAlphabet = const ProgressLesson(
    id: 'l1',
    title: 'Алиф',
    moduleId: 'alphabet',
    order: 1,
  );

  final lessonSurah = const ProgressLesson(
    id: 'l2',
    title: 'Ихлас',
    moduleId: 'surahs',
    order: 1,
  );

  Progress progressItem({
    required ProgressLesson lesson,
    required DateTime at,
    bool completed = true,
  }) {
    return Progress(
      id: 'p-${lesson.id}',
      childId: 'child-1',
      lessonId: lesson.id,
      completed: completed,
      stars: 3,
      completedAt: at,
      lesson: lesson,
      updatedAt: at,
    );
  }

  group('countTodayCompletions', () {
    final today = DateTime(2026, 8, 11, 15);

    test('считает только сегодняшние завершения', () {
      final progress = [
        progressItem(lesson: lessonAlphabet, at: today),
        progressItem(
          lesson: lessonSurah,
          at: today.subtract(const Duration(days: 1)),
        ),
      ];

      expect(countTodayCompletions(progress, now: today), 1);
    });

    test('фильтрует по модулю с алиасами', () {
      final prophetsLesson = lessonSurah.copyWith(
        id: 'l3',
        moduleId: 'stories',
      );
      final progress = [
        progressItem(lesson: lessonAlphabet, at: today),
        progressItem(lesson: prophetsLesson, at: today),
      ];

      expect(
        countTodayCompletions(progress, moduleId: 'prophets', now: today),
        1,
      );
    });
  });

  group('computeDailyGoal', () {
    final today = DateTime(2026, 8, 11, 10);

    test('не выполнена — 0 из 1', () {
      final goal = computeDailyGoal(
        preferredModuleId: 'alphabet',
        progress: const [],
        now: today,
      );

      expect(goal.isComplete, isFalse);
      expect(goal.completedLessons, 0);
      expect(goal.targetLessons, kDailyGoalLessonsTarget);
    });

    test('выполнена после урока в целевом модуле', () {
      final goal = computeDailyGoal(
        preferredModuleId: 'alphabet',
        progress: [progressItem(lesson: lessonAlphabet, at: today)],
        now: today,
      );

      expect(goal.isComplete, isTrue);
      expect(goal.progressFraction, 1);
    });

    test('без модуля — любой урок сегодня', () {
      final goal = computeDailyGoal(
        preferredModuleId: null,
        progress: [progressItem(lesson: lessonSurah, at: today)],
        now: today,
      );

      expect(goal.isComplete, isTrue);
    });
  });
}
