import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/models/lesson.dart';
import 'package:miftah/features/lessons/domain/models/lesson_content.dart';
import 'package:miftah/features/lessons/domain/models/map_island.dart';
import 'package:miftah/features/lessons/domain/models/module_summary.dart';
import 'package:miftah/features/lessons/domain/today_chapter.dart';
import 'package:miftah/features/onboarding/presentation/widgets/goal_question_screen.dart';
import 'package:miftah/features/progress/domain/models/progress.dart';
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';

void main() {
  Lesson lesson({
    required String id,
    required String moduleId,
    required int order,
  }) {
    return Lesson(
      id: id,
      moduleId: moduleId,
      title: id,
      order: order,
      status: 'approved',
      content: const LessonContent(),
    );
  }

  Progress progressItem({
    required ProgressLesson lessonRef,
    required int stars,
    required DateTime at,
  }) {
    return Progress(
      id: 'p-${lessonRef.id}',
      childId: 'child-1',
      lessonId: lessonRef.id,
      completed: true,
      stars: stars,
      completedAt: at,
      lesson: lessonRef,
      updatedAt: at,
    );
  }

  group('GoalQuestionScreen.options', () {
    test('включает имена Аллаха и скрывает истории пророков', () {
      final godNames = GoalQuestionScreen.options.where(
        (o) => o.moduleId == 'god_names',
      );
      expect(godNames, hasLength(1));
      expect(godNames.single.label, 'Имена Аллаха');
      expect(
        GoalQuestionScreen.options.where((o) => o.moduleId == 'prophets'),
        isEmpty,
      );
      expect(
        GoalQuestionScreen.options.where((o) => o.moduleId == 'dua'),
        hasLength(1),
      );
    });
  });

  group('resolveTodayChapter', () {
    final lessons = [
      lesson(id: 'a1', moduleId: 'alphabet', order: 1),
      lesson(id: 'a2', moduleId: 'alphabet', order: 2),
      lesson(id: 'a3', moduleId: 'alphabet', order: 3),
    ];

    test('без preferred — null', () {
      expect(
        resolveTodayChapter(
          preferredModuleId: null,
          progress: const [],
          lessonsInPreferredModule: lessons,
        ),
        isNull,
      );
    });

    test('1★ у последнего завершённого → повтор этого урока', () {
      final at = DateTime(2026, 8, 16, 12);
      final target = resolveTodayChapter(
        preferredModuleId: 'alphabet',
        progress: [
          progressItem(
            lessonRef: const ProgressLesson(
              id: 'a1',
              title: 'Алиф',
              moduleId: 'alphabet',
              order: 1,
            ),
            stars: 1,
            at: at,
          ),
        ],
        lessonsInPreferredModule: lessons,
      );

      expect(target?.lessonId, 'a1');
      expect(target?.isRetry, isTrue);
    });

    test('3★ → следующий незавершённый по order', () {
      final at = DateTime(2026, 8, 16, 12);
      final target = resolveTodayChapter(
        preferredModuleId: 'alphabet',
        progress: [
          progressItem(
            lessonRef: const ProgressLesson(
              id: 'a1',
              title: 'Алиф',
              moduleId: 'alphabet',
              order: 1,
            ),
            stars: 3,
            at: at,
          ),
        ],
        lessonsInPreferredModule: lessons,
      );

      expect(target?.lessonId, 'a2');
      expect(target?.isRetry, isFalse);
    });

    test('stories алиас совпадает с prophets-уроками через progress', () {
      final at = DateTime(2026, 8, 16, 10);
      final prophetsLessons = [
        lesson(id: 'p1', moduleId: 'prophets', order: 1),
        lesson(id: 'p2', moduleId: 'prophets', order: 2),
      ];
      final target = resolveTodayChapter(
        preferredModuleId: 'stories',
        progress: [
          progressItem(
            lessonRef: const ProgressLesson(
              id: 'p1',
              title: 'Адам',
              moduleId: 'prophets',
              order: 1,
            ),
            stars: 3,
            at: at,
          ),
        ],
        lessonsInPreferredModule: prophetsLessons,
      );

      expect(target?.lessonId, 'p2');
    });
  });

  group('MapIsland.fromSummaries', () {
    test('preferred не локает другие острова с контентом', () {
      const modules = [
        ModuleSummary(
          id: 'alphabet',
          title: 'Алфавит',
          order: 1,
          ageGroup: '6-9',
          totalLessons: 5,
          completedLessons: 1,
        ),
        ModuleSummary(
          id: 'god_names',
          title: 'Имена Аллаха',
          order: 2,
          ageGroup: '6-9',
          totalLessons: 3,
          completedLessons: 0,
        ),
        ModuleSummary(
          id: 'surahs',
          title: 'Суры',
          order: 3,
          ageGroup: '6-9',
          totalLessons: 0,
          completedLessons: 0,
        ),
      ];

      final islands = MapIsland.fromSummaries(
        modules,
        preferredModuleId: 'god_names',
      );

      expect(islands.where((i) => i.id == 'alphabet').single.isLocked, isFalse);
      expect(islands.where((i) => i.id == 'god_names').single.isLocked, isFalse);
      expect(
        islands.where((i) => i.id == 'god_names').single.isRecommended,
        isTrue,
      );
      expect(islands.where((i) => i.id == 'surahs').single.isLocked, isTrue);
    });

    test('prophets скрыт с карты, Сад Имён открыт даже без уроков', () {
      const modules = [
        ModuleSummary(
          id: 'prophets',
          title: 'Пророки',
          order: 1,
          ageGroup: '6-9',
          totalLessons: 2,
          completedLessons: 0,
        ),
        ModuleSummary(
          id: 'dua',
          title: 'Азкары',
          order: 3,
          ageGroup: '6-9',
          totalLessons: 1,
          completedLessons: 0,
        ),
        ModuleSummary(
          id: 'god_names',
          title: 'Имена Аллаха',
          order: 4,
          ageGroup: '6-9',
          totalLessons: 0,
          completedLessons: 0,
        ),
      ];
      final islands = MapIsland.fromSummaries(
        modules,
        preferredModuleId: 'god_names',
      );
      expect(islands.where((i) => i.id == 'prophets'), isEmpty);
      expect(islands.where((i) => i.id == 'dua'), hasLength(1));
      expect(islands.singleWhere((i) => i.id == 'god_names').isLocked, isFalse);
      expect(islands.singleWhere((i) => i.id == 'god_names').isRecommended, isTrue);
    });
  });
}
