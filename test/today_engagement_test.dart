import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/parent/domain/models/parent_dashboard.dart';
import 'package:miftah/features/parent/domain/today_engagement.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';

DashboardChild _child({
  required String id,
  required String name,
  int todayUsedSeconds = 0,
  DateTime? lastActivityDate,
  int currentStreak = 0,
}) {
  return DashboardChild(
    child: Child(
      id: id,
      parentId: 1,
      name: name,
      age: 7,
      avatarId: 'boy_1',
      currentStreak: currentStreak,
      lastActivityDate: lastActivityDate,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    ),
    dailyLimitMinutes: 30,
    moduleProgress: const [],
    todayUsedSeconds: todayUsedSeconds,
  );
}

void main() {
  final now = DateTime(2026, 8, 12, 10);

  group('childStudiedToday', () {
    test('true при todayUsedSeconds > 0', () {
      final child = _child(id: '1', name: 'Ахмад', todayUsedSeconds: 90);
      expect(childStudiedToday(child, now), isTrue);
    });

    test('true при lastActivityDate в локальный день', () {
      final child = _child(
        id: '1',
        name: 'Ахмад',
        lastActivityDate: DateTime(2026, 8, 12, 8),
      );
      expect(childStudiedToday(child, now), isTrue);
    });

    test('false без времени и без активности сегодня', () {
      final child = _child(
        id: '1',
        name: 'Ахмад',
        lastActivityDate: DateTime(2026, 8, 11),
      );
      expect(childStudiedToday(child, now), isFalse);
    });
    test('true при today_completed_lessons', () {
      final child = DashboardChild(
        child: Child(
          id: '1',
          parentId: 1,
          name: 'Ахмад',
          age: 7,
          avatarId: 'boy_1',
          createdAt: DateTime.utc(2026, 1, 1),
          updatedAt: DateTime.utc(2026, 1, 1),
        ),
        dailyLimitMinutes: 30,
        moduleProgress: const [],
        todayUsedSeconds: 0,
        todayCompletedLessons: const [
          TodayCompletedLesson(title: 'Буква Алиф', moduleId: 'alphabet'),
        ],
      );
      expect(childStudiedToday(child, now), isTrue);
      expect(
        todaySuccessSummary(child, now),
        'Сегодня: Буква Алиф',
      );
    });
  });

  group('todaySuccessSummary', () {
    test('честная формулировка без названий уроков', () {
      final child = _child(
        id: '1',
        name: 'Ахмад',
        todayUsedSeconds: 180,
        currentStreak: 3,
      );
      expect(
        todaySuccessSummary(child, now),
        'Сегодня занимался · 3 мин · серия 3 дня',
      );
    });
  });

  group('buildFamilyTodayGoal', () {
    test('null при одном ребёнке', () {
      expect(
        buildFamilyTodayGoal([
          _child(id: '1', name: 'Ахмад', todayUsedSeconds: 60),
        ], now),
        isNull,
      );
    });

    test('incomplete когда один из двух не учился', () {
      final goal = buildFamilyTodayGoal([
        _child(id: '1', name: 'Ахмад', todayUsedSeconds: 60),
        _child(id: '2', name: 'Юсуф'),
      ], now)!;
      expect(goal.isComplete, isFalse);
      expect(goal.doneCount, 1);
      expect(goal.entries.map((e) => e.done).toList(), [true, false]);
    });

    test('complete когда оба учились', () {
      final goal = buildFamilyTodayGoal([
        _child(id: '1', name: 'Ахмад', todayUsedSeconds: 60),
        _child(
          id: '2',
          name: 'Юсуф',
          lastActivityDate: DateTime(2026, 8, 12),
        ),
      ], now)!;
      expect(goal.isComplete, isTrue);
      expect(goal.doneCount, 2);
    });
  });
}
