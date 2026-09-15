import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/achievements/domain/models/badge.dart';
import 'package:miftah/features/achievements/presentation/achievements_screen.dart';
import 'package:miftah/features/achievements/presentation/badge_icons.dart';
import 'package:miftah/features/achievements/presentation/providers/badges.dart';
import 'package:miftah/features/lessons/domain/models/module_summary.dart';
import 'package:miftah/features/lessons/presentation/providers/modules.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/features/profiles/presentation/providers/children_list.dart';
import 'package:miftah/features/progress/domain/models/progress.dart' as models;
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/features/progress/presentation/providers/progress.dart';
import 'package:miftah/shared/widgets/streak_calendar_strip.dart';

void main() {
  test('новые печати используют собственные иконки', () {
    expect(badgeIconData('menu_book'), Icons.menu_book_rounded);
    expect(badgeIconData('library_books'), Icons.library_books_rounded);
    expect(badgeIconData('date_range'), Icons.date_range_rounded);
    expect(badgeIconData('workspace_premium'), Icons.workspace_premium_rounded);
    expect(badgeIconData('fact_check'), Icons.fact_check_rounded);
    expect(badgeIconData('stars'), Icons.stars_rounded);
    expect(badgeIconData('auto_stories'), Icons.auto_stories_rounded);
    expect(badgeIconData('history_edu'), Icons.history_edu_rounded);
    expect(
      badgeIconData('volunteer_activism'),
      Icons.volunteer_activism_rounded,
    );
  });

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

    expect(find.text('Полка печатей'), findsOneWidget);
    expect(find.text('Открыто 1 из 6'), findsOneWidget);
    expect(find.text('Глава 3'), findsOneWidget);
    expect(find.text('В книге: 250'), findsOneWidget);
    expect(find.textContaining('50/100'), findsOneWidget);
    expect(find.textContaining('до следующей главы'), findsOneWidget);
    expect(find.text('5'), findsWidgets);
    expect(find.text('5 дней подряд'), findsOneWidget);
    expect(find.text('Цепочка дней'), findsOneWidget);
    expect(find.byKey(kStreakCalendarStripKey), findsOneWidget);
    expect(find.byIcon(Icons.auto_stories_rounded), findsWidgets);
    expect(find.text('25%'), findsOneWidget);
    expect(find.textContaining('2 уроков'), findsOneWidget);
    expect(find.textContaining('5 отметок'), findsOneWidget);
    expect(find.text('Ты открыл 1 печать'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('Печати книги'),
      find.byType(CustomScrollView),
      const Offset(0, -120),
    );
    await tester.pump();

    expect(find.text('Печати книги'), findsOneWidget);
    expect(find.text('Первый шаг'), findsOneWidget);
    expect(find.text('01.01.2026'), findsOneWidget);
    expect(find.byIcon(Icons.directions_walk_rounded), findsWidgets);
    expect(find.byType(ErrorWidget), findsNothing);
    expect(find.text('Знаток алфавита'), findsOneWidget);
    expect(find.text('Ещё не открыта'), findsWidgets);
    expect(find.byIcon(Icons.lock_rounded), findsWidgets);

    // SliverGrid создаёт дальние карточки лениво — проверяем последнюю после
    // прокрутки вместо требования держать всю сетку в памяти.
    await tester.scrollUntilVisible(
      find.text('Пять уроков позади'),
      280,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Пять уроков позади'), findsOneWidget);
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
      find.text('Первая печать уже близко — открой страницу урока!'),
      find.byType(ListView),
      const Offset(0, -120),
    );
    await tester.pump();

    expect(
      find.text('Первая печать уже близко — открой страницу урока!'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.workspace_premium_rounded), findsWidgets);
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
