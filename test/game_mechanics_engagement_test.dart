import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/streak_calendar.dart';
import 'package:miftah/features/progress/domain/models/progress.dart';
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/features/profiles/domain/family_chapter_activity.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/shared/widgets/family_chapter_strip.dart';
import 'package:miftah/shared/widgets/streak_calendar_strip.dart';

void main() {
  group('buildStreakCalendarDays', () {
    test('заполняет только известный хвост стрика, остальное пусто', () {
      final now = DateTime(2026, 8, 16);
      final days = buildStreakCalendarDays(
        currentStreak: 3,
        lastActivityDate: DateTime(2026, 8, 16),
        now: now,
        dayCount: 7,
      );

      expect(days, hasLength(7));
      expect(days.last.isToday, isTrue);
      expect(days.last.isActive, isTrue);
      expect(days[days.length - 2].isActive, isTrue);
      expect(days[days.length - 3].isActive, isTrue);
      expect(days[days.length - 4].isActive, isFalse);
      expect(days.first.kind, StreakDayKind.unknown);
    });

    test('без lastActivityDate не выдумывает дни из одного числа стрика', () {
      final days = buildStreakCalendarDays(
        currentStreak: 5,
        lastActivityDate: null,
        now: DateTime(2026, 8, 16),
        dayCount: 7,
      );

      expect(days.every((d) => d.kind == StreakDayKind.unknown), isTrue);
    });

    test('учитывает completedAt из прогресса', () {
      final days = buildStreakCalendarDays(
        currentStreak: 0,
        lastActivityDate: null,
        now: DateTime(2026, 8, 16),
        dayCount: 7,
        progress: [
          Progress(
            id: 'p1',
            childId: 'c1',
            lessonId: 'l1',
            completed: true,
            stars: 2,
            completedAt: DateTime(2026, 8, 14),
            lesson: const ProgressLesson(
              id: 'l1',
              moduleId: 'alphabet',
              title: 'Алиф',
              order: 1,
            ),
            updatedAt: DateTime(2026, 8, 14),
          ),
        ],
      );

      final august14 = days.firstWhere(
        (d) => d.date.year == 2026 && d.date.month == 8 && d.date.day == 14,
      );
      expect(august14.isActive, isTrue);
    });
  });

  group('family chapter activity', () {
    final created = DateTime.utc(2026, 1, 1);

    Child child({
      required String id,
      required String name,
      DateTime? lastActivityDate,
    }) {
      return Child(
        id: id,
        parentId: 1,
        name: name,
        age: 7,
        avatarId: 'default',
        lastActivityDate: lastActivityDate,
        createdAt: created,
        updatedAt: created,
      );
    }

    test('один ребёнок — null (плашки нет)', () {
      final activity = computeFamilyChapterActivity(
        children: [child(id: '1', name: 'Амина')],
        now: DateTime(2026, 8, 16),
      );
      expect(activity, isNull);
    });

    test('два ребёнка — открыли / ещё нет', () {
      final activity = computeFamilyChapterActivity(
        children: [
          child(
            id: '1',
            name: 'Амина',
            lastActivityDate: DateTime(2026, 8, 16, 10),
          ),
          child(
            id: '2',
            name: 'Юсуф',
            lastActivityDate: DateTime(2026, 8, 15),
          ),
        ],
        now: DateTime(2026, 8, 16),
      );

      expect(activity, isNotNull);
      expect(activity!.openedToday, ['Амина']);
      expect(activity.notOpenedToday, ['Юсуф']);
      expect(
        familyChapterBannerText(activity),
        'Сегодня главу открыли: Амина, ещё нет: Юсуф',
      );
    });
  });

  testWidgets('StreakCalendarStrip показывает серию и цепочку', (tester) async {
    final days = buildStreakCalendarDays(
      currentStreak: 2,
      lastActivityDate: DateTime(2026, 8, 16),
      now: DateTime(2026, 8, 16),
      dayCount: 7,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StreakCalendarStrip(
            key: kStreakCalendarStripKey,
            currentStreak: 2,
            days: days,
          ),
        ),
      ),
    );

    expect(find.byKey(kStreakCalendarStripKey), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('2 дня подряд'), findsOneWidget);
    expect(find.text('Цепочка дней'), findsOneWidget);
  });

  testWidgets('FamilyChapterStrip: 1 ребёнок — нет, 2 — есть', (tester) async {
    final created = DateTime.utc(2026, 1, 1);
    final one = [
      Child(
        id: '1',
        parentId: 1,
        name: 'Амина',
        age: 7,
        avatarId: 'default',
        lastActivityDate: DateTime(2026, 8, 16),
        createdAt: created,
        updatedAt: created,
      ),
    ];
    final two = [
      ...one,
      Child(
        id: '2',
        parentId: 1,
        name: 'Юсуф',
        age: 8,
        avatarId: 'default',
        createdAt: created,
        updatedAt: created,
      ),
    ];

    Widget app(List<Child> children) {
      final activity = computeFamilyChapterActivity(
        children: children,
        now: DateTime(2026, 8, 16),
      );
      return MaterialApp(
        home: Scaffold(
          body: activity == null
              ? const SizedBox.shrink()
              : FamilyChapterStrip(activity: activity),
        ),
      );
    }

    await tester.pumpWidget(app(one));
    expect(find.byKey(kFamilyChapterStripKey), findsNothing);

    await tester.pumpWidget(app(two));
    expect(find.byKey(kFamilyChapterStripKey), findsOneWidget);
    expect(
      find.text('Сегодня главу открыли: Амина, ещё нет: Юсуф'),
      findsOneWidget,
    );
  });
}
