import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/achievements/domain/models/badge.dart';
import 'package:miftah/features/achievements/presentation/achievements_screen.dart';
import 'package:miftah/features/achievements/presentation/providers/badges.dart';
import 'package:miftah/features/lessons/domain/models/module_summary.dart';
import 'package:miftah/features/lessons/presentation/providers/modules.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/features/profiles/presentation/providers/children_list.dart';
import 'package:miftah/features/progress/domain/models/progress.dart' as models;
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/features/progress/presentation/providers/progress.dart';

void main() {
  final sampleModules = [
    const ModuleSummary(
      id: 'alphabet',
      title: 'Арабский алфавит',
      order: 1,
      ageGroup: '6-9',
      totalLessons: 4,
      completedLessons: 2,
    ),
    const ModuleSummary(
      id: 'surahs',
      title: 'Короткие суры',
      order: 2,
      ageGroup: '6-9',
      totalLessons: 4,
      completedLessons: 0,
    ),
  ];

  final sampleProgress = [
    models.Progress(
      id: 'p1',
      childId: 'child-1',
      lessonId: 'l1',
      completed: true,
      stars: 3,
      completedAt: DateTime(2026, 1, 1),
      lesson: const ProgressLesson(
        id: 'l1',
        moduleId: 'alphabet',
        title: 'Алиф',
        order: 1,
      ),
      updatedAt: DateTime(2026, 1, 1),
    ),
    models.Progress(
      id: 'p2',
      childId: 'child-1',
      lessonId: 'l2',
      completed: true,
      stars: 2,
      completedAt: DateTime(2026, 1, 2),
      lesson: const ProgressLesson(
        id: 'l2',
        moduleId: 'alphabet',
        title: 'Ба',
        order: 2,
      ),
      updatedAt: DateTime(2026, 1, 2),
    ),
  ];

  final sampleBadges = [
    Badge(
      id: 1,
      code: 'first_lesson',
      title: 'Первый шаг',
      description: 'Прошёл первый урок',
      iconName: 'directions_walk',
      earned: true,
      earnedAt: DateTime(2026, 1, 1),
    ),
    const Badge(
      id: 2,
      code: 'module_alphabet_complete',
      title: 'Знаток алфавита',
      description: 'Прошёл все уроки модуля Алфавит',
      iconName: 'abc',
    ),
    const Badge(
      id: 3,
      code: 'streak_3_days',
      title: 'Три дня подряд',
      description: 'Учился три дня подряд',
      iconName: 'local_fire_department',
    ),
    const Badge(
      id: 4,
      code: 'streak_7_days',
      title: 'Неделя усердия',
      description: 'Учился семь дней подряд',
      iconName: 'calendar_month',
    ),
    const Badge(
      id: 5,
      code: 'perfect_quiz',
      title: 'Идеальный ответ',
      description: '100% в квизе',
      iconName: 'quiz',
    ),
    const Badge(
      id: 6,
      code: 'five_lessons',
      title: 'Пять уроков позади',
      description: 'Прошёл пять уроков',
      iconName: 'military_tech',
    ),
  ];

  final sampleChildren = [
    Child(
      id: 'child-1',
      parentId: 1,
      name: 'Ахмад',
      age: 7,
      avatarId: 'default',
      currentStreak: 5,
      totalPoints: 250,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    ),
  ];

  testWidgets('AchievementsScreen показывает прогресс, звёзды и бейджи', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          modulesProvider(
            'child-1',
          ).overrideWith(() => _FakeModules(sampleModules)),
          progressProvider(
            'child-1',
          ).overrideWith(() => _FakeProgress(sampleProgress)),
          badgesProvider(
            'child-1',
          ).overrideWith(() => _FakeBadges(sampleBadges)),
          childrenListProvider.overrideWith(
            () => _FakeChildrenList(sampleChildren),
          ),
        ],
        child: const MaterialApp(home: AchievementsScreen(childId: 'child-1')),
      ),
    );

    await tester.pump();
    await tester.pump(); // async providers
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Достижения'), findsOneWidget);
    expect(find.text('1 из 6 получено'), findsOneWidget);
    expect(find.text('Уровень 3'), findsOneWidget);
    expect(find.text('Всего очков: 250'), findsOneWidget);
    expect(find.text('50/100'), findsOneWidget);
    expect(find.text('До уровня 4'), findsOneWidget);
    expect(find.text('5'), findsWidgets);
    expect(find.text('5 дней подряд'), findsOneWidget);
    expect(find.text('Цепочка дней'), findsOneWidget);
    expect(find.byIcon(Icons.local_fire_department_rounded), findsWidgets);
    expect(find.text('Общий прогресс'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    expect(find.text('2 уроков завершено'), findsOneWidget);
    expect(find.text('5 звёзд заработано'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('Бейджи'),
      find.byType(ListView),
      const Offset(0, -120),
    );
    await tester.pump();

    expect(find.text('Бейджи'), findsOneWidget);
    expect(find.text('Первый шаг'), findsOneWidget);
    expect(find.text('01.01.2026'), findsOneWidget);
    expect(find.text('Знаток алфавита'), findsOneWidget);
    expect(find.text('Ещё не получено'), findsNWidgets(5));
    expect(find.byIcon(Icons.lock_rounded), findsNWidgets(5));
  });

  testWidgets('AchievementsScreen показывает пустое состояние бейджей', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          modulesProvider(
            'child-1',
          ).overrideWith(() => _FakeModules(sampleModules)),
          progressProvider(
            'child-1',
          ).overrideWith(() => _FakeProgress(sampleProgress)),
          badgesProvider('child-1').overrideWith(() => _FakeBadges(const [])),
          childrenListProvider.overrideWith(
            () => _FakeChildrenList(sampleChildren),
          ),
        ],
        child: const MaterialApp(home: AchievementsScreen(childId: 'child-1')),
      ),
    );

    await tester.pump();
    await tester.pump(); // async providers
    await tester.pump(const Duration(milliseconds: 50));

    await tester.dragUntilVisible(
      find.text('Первая награда уже близко — пройдите урок!'),
      find.byType(ListView),
      const Offset(0, -120),
    );
    await tester.pump();

    expect(
      find.text('Первая награда уже близко — пройдите урок!'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.emoji_events_rounded), findsOneWidget);
  });
}

class _FakeModules extends Modules {
  _FakeModules(this.modules);

  final List<ModuleSummary> modules;

  @override
  Future<List<ModuleSummary>> build(String childId) async => modules;
}

class _FakeProgress extends Progress {
  _FakeProgress(this.items);

  final List<models.Progress> items;

  @override
  Future<List<models.Progress>> build(String childId) async => items;
}

class _FakeBadges extends Badges {
  _FakeBadges(this.items);

  final List<Badge> items;

  @override
  Future<List<Badge>> build(String childId) async => items;
}

class _FakeChildrenList extends ChildrenList {
  _FakeChildrenList(this.children);

  final List<Child> children;

  @override
  Future<List<Child>> build() async => children;
}
