import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/daily_goal.dart';
import 'package:miftah/features/lessons/domain/parent_share_card.dart';
import 'package:miftah/features/onboarding/data/child_learning_preferences.dart';
import 'package:miftah/features/parent/data/reminder_scheduler.dart';
import 'package:miftah/features/parent/domain/models/parent_dashboard.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';

void main() {
  group('shouldShowParentShareCard', () {
    test('цель только что выполнена и карточка ещё не была — показать', () {
      expect(
        shouldShowParentShareCard(
          goalJustCompleted: true,
          alreadyShownToday: false,
        ),
        isTrue,
      );
    });

    test('второй раз в тот же день — не показывать', () {
      expect(
        shouldShowParentShareCard(
          goalJustCompleted: true,
          alreadyShownToday: true,
        ),
        isFalse,
      );
    });

    test('цель ещё не закрыта — не показывать', () {
      expect(
        shouldShowParentShareCard(
          goalJustCompleted: false,
          alreadyShownToday: false,
        ),
        isFalse,
      );
    });
  });

  group('doesLessonCompleteDailyGoal', () {
    test('первый урок в preferred-модуле закрывает цель 1/1', () {
      const before = DailyGoalState(
        targetLessons: 1,
        completedLessons: 0,
        preferredModuleId: 'alphabet',
        isComplete: false,
      );
      expect(
        doesLessonCompleteDailyGoal(
          goalBefore: before,
          completedModuleId: 'alphabet',
        ),
        isTrue,
      );
    });

    test('урок другого модуля не закрывает цель', () {
      const before = DailyGoalState(
        targetLessons: 1,
        completedLessons: 0,
        preferredModuleId: 'alphabet',
        isComplete: false,
      );
      expect(
        doesLessonCompleteDailyGoal(
          goalBefore: before,
          completedModuleId: 'surahs',
        ),
        isFalse,
      );
    });

    test('без preferred-модуля любой урок закрывает цель', () {
      const before = DailyGoalState(
        targetLessons: 1,
        completedLessons: 0,
        preferredModuleId: null,
        isComplete: false,
      );
      expect(
        doesLessonCompleteDailyGoal(
          goalBefore: before,
          completedModuleId: 'surahs',
        ),
        isTrue,
      );
    });
  });

  group('ChildLearningPreferences parent share day', () {
    test('флаг живёт один локальный день', () async {
      final prefs = _MemoryLearningPreferences();
      final day = DateTime(2026, 8, 16, 10);

      expect(
        await prefs.wasParentShareCardShownToday('c1', now: day),
        isFalse,
      );
      await prefs.markParentShareCardShown('c1', now: day);
      expect(
        await prefs.wasParentShareCardShownToday('c1', now: day),
        isTrue,
      );
      expect(
        await prefs.wasParentShareCardShownToday(
          'c1',
          now: day.add(const Duration(days: 1)),
        ),
        isFalse,
      );
    });
  });

  group('buildParentReminderBody', () {
    test('с именем и модулем', () {
      expect(
        buildParentReminderBody(
          childName: 'Амина',
          moduleTitle: 'Арабский алфавит',
        ),
        'У Амина сегодня короткая глава — Арабский алфавит',
      );
    });

    test('только имя, если модуль null', () {
      expect(
        buildParentReminderBody(childName: 'Амина'),
        'У Амина сегодня короткое занятие в книге знаний',
      );
    });

    test('fallback без имени', () {
      expect(
        buildParentReminderBody(),
        'Пора открыть книгу знаний — короткое занятие на сегодня',
      );
    });
  });

  group('resolveReminderCopy', () {
    test('берёт имя ребёнка и title модуля из дашборда', () async {
      final child = Child(
        id: 'c1',
        parentId: 1,
        name: 'Амина',
        age: 7,
        avatarId: 'boy_1',
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
      );
      final dashboardChild = DashboardChild(
        child: child,
        dailyLimitMinutes: null,
        moduleProgress: const [
          ModuleProgress(
            moduleId: 'alphabet',
            title: 'Арабский алфавит',
            completedLessons: 1,
            totalLessons: 28,
            progressPercent: 3,
          ),
        ],
        todayUsedSeconds: 0,
      );

      final copy = await resolveReminderCopy(
        children: [dashboardChild],
        readPreferredModule: (_) async => 'alphabet',
      );

      expect(copy.childName, 'Амина');
      expect(copy.moduleTitle, 'Арабский алфавит');
    });

    test('без детей — пустой copy', () async {
      final copy = await resolveReminderCopy(
        children: const [],
        readPreferredModule: (_) async => null,
      );
      expect(copy.childName, isNull);
      expect(copy.moduleTitle, isNull);
    });
  });

  group('FakeReminderScheduler.sync', () {
    test('сохраняет body с именем', () async {
      final scheduler = FakeReminderScheduler();
      await scheduler.sync(
        const ParentSettings(
          remindersEnabled: true,
          reminderTime: '19:00',
          timezone: 'UTC',
        ),
        copy: const ReminderCopy(
          childName: 'Юсуф',
          moduleTitle: 'Суры',
        ),
      );

      expect(scheduler.lastBody, contains('Юсуф'));
      expect(scheduler.lastBody, contains('Суры'));
    });
  });
}

class _MemoryLearningPreferences implements ChildLearningPreferences {
  final Map<String, String> _store = {};

  @override
  Future<void> savePreferredModule(String childId, String? moduleId) async {
    final key = preferredModuleStorageKey(childId);
    if (moduleId == null || moduleId.isEmpty) {
      _store.remove(key);
    } else {
      _store[key] = moduleId;
    }
  }

  @override
  Future<String?> readPreferredModule(String childId) async =>
      _store[preferredModuleStorageKey(childId)];

  @override
  Future<void> dismissAgeBanner(String childId) async {
    _store[ageBannerDismissedStorageKey(childId)] = 'true';
  }

  @override
  Future<bool> isAgeBannerDismissed(String childId) async =>
      _store[ageBannerDismissedStorageKey(childId)] == 'true';

  @override
  Future<void> markParentShareCardShown(String childId, {DateTime? now}) async {
    _store[parentShareCardShownDayStorageKey(childId)] = localDayKey(
      now ?? DateTime.now(),
    );
  }

  @override
  Future<bool> wasParentShareCardShownToday(
    String childId, {
    DateTime? now,
  }) async {
    return _store[parentShareCardShownDayStorageKey(childId)] ==
        localDayKey(now ?? DateTime.now());
  }
}
