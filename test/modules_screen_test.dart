import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:miftah/features/lessons/data/srs_queue_store.dart';
import 'package:miftah/features/lessons/domain/models/module_summary.dart';
import 'package:miftah/features/lessons/domain/today_chapter.dart';
import 'package:miftah/features/lessons/presentation/modules_map_screen.dart';
import 'package:miftah/features/lessons/presentation/modules_screen.dart';
import 'package:miftah/features/lessons/presentation/providers/daily_goal.dart';
import 'package:miftah/features/lessons/presentation/providers/modules.dart';
import 'package:miftah/features/lessons/presentation/widgets/modules_map/module_island_node.dart';
import 'package:miftah/features/onboarding/data/child_learning_preferences.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/features/profiles/domain/style/child_themes.dart';
import 'package:miftah/features/profiles/presentation/providers/children_list.dart';
import 'package:miftah/features/profiles/presentation/widgets/child_chrome_background.dart';
import 'package:miftah/features/progress/domain/models/progress.dart' as models;
import 'package:miftah/features/progress/presentation/providers/progress.dart';
import 'package:miftah/shared/widgets/family_chapter_strip.dart';
import 'package:miftah/shared/widgets/mascot_speech_bubble.dart';
import 'package:miftah/shared/widgets/streak_calendar_strip.dart';

void main() {
  final sampleModules = [
    const ModuleSummary(
      id: 'alphabet',
      title: 'Арабский алфавит',
      order: 1,
      ageGroup: '6-9',
      totalLessons: 2,
      completedLessons: 1,
    ),
    const ModuleSummary(
      id: 'surahs',
      title: 'Короткие суры',
      order: 2,
      ageGroup: '6-9',
      totalLessons: 1,
      completedLessons: 0,
    ),
    const ModuleSummary(
      id: 'prophets',
      title: 'Истории пророков',
      order: 3,
      ageGroup: '6-9',
      totalLessons: 1,
      completedLessons: 0,
    ),
    const ModuleSummary(
      id: 'dua',
      title: 'Азкары',
      order: 4,
      ageGroup: '6-9',
      totalLessons: 1,
      completedLessons: 0,
    ),
    const ModuleSummary(
      id: 'god_names',
      title: 'Имена Аллаха',
      order: 5,
      ageGroup: '6-9',
      totalLessons: 1,
      completedLessons: 0,
    ),
  ];

  final sampleChildren = [
    Child(
      id: 'child-42',
      parentId: 1,
      name: 'Ахмад',
      age: 7,
      avatarId: 'boy_1',
      themeId: 'stars',
      currentStreak: 3,
      totalPoints: 12,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    ),
  ];

  List<Override> baseOverrides({
    required String childId,
    required List<ModuleSummary> modules,
    List<Child> children = const [],
  }) {
    return [
      modulesProvider(childId).overrideWith(() => _FakeModules(modules)),
      childrenListProvider.overrideWith(() => _FakeChildrenList(children)),
      childLearningPreferencesProvider.overrideWithValue(
        _FakeLearningPreferences(preferredModuleId: 'alphabet'),
      ),
      progressProvider(childId).overrideWith(() => _FakeProgress([])),
      dueSrsCardProvider(childId).overrideWith((ref) async => null),
      todayChapterTargetProvider(childId).overrideWithValue(
        const TodayChapterTarget(moduleId: 'alphabet'),
      ),
    ];
  }

  testWidgets('ModulesScreen показывает шапку, приветствие и карту островов', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1800));
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          childId: 'child-42',
          modules: sampleModules,
          children: sampleChildren,
        ),
        child: const MaterialApp(home: ModulesScreen(childId: 'child-42')),
      ),
    );

    await tester.pump();
    await tester.pump();

    expect(find.byTooltip('Сменить профиль'), findsOneWidget);
    expect(find.byTooltip('Мой стиль'), findsOneWidget);
    expect(find.byKey(kModulesHeaderProfileKey), findsOneWidget);
    expect(find.text('Твоя книга знаний'), findsOneWidget);
    expect(find.textContaining('Ахмад!'), findsOneWidget);
    expect(find.byType(MascotSpeechBubble), findsOneWidget);
    expect(find.byKey(const ValueKey('mascot_happy')), findsOneWidget);
    expect(find.text('0 из 1 урок сегодня'), findsOneWidget);
    expect(
      find.text('Сегодня откроем главу «Арабский алфавит»'),
      findsOneWidget,
    );
    expect(find.text('Твоя карта'), findsOneWidget);
    expect(find.text('Выбери остров и отправляйся в путь'), findsOneWidget);
    expect(find.byType(ModulesMapScreen), findsOneWidget);
    expect(find.byKey(kStreakCalendarStripKey), findsOneWidget);
    expect(find.byKey(kFamilyChapterStripKey), findsNothing);
    expect(find.text('Остров Букв'), findsOneWidget);
    expect(find.text('Сад Корана'), findsOneWidget);
    expect(find.text('Оазис Историй'), findsNothing);
    expect(find.text('Родник Азкар'), findsOneWidget);
    expect(find.text('Сад Имён'), findsOneWidget);
    expect(find.text('Цель дня'), findsOneWidget);
    expect(find.text('3'), findsWidgets);
    expect(find.byType(ModuleIslandNode), findsNWidgets(4));
    expect(find.byKey(kOpenTodayChapterCtaKey), findsOneWidget);
    expect(find.text('Открыть сегодняшнюю главу'), findsOneWidget);
    expect(find.text('Не пропусти сегодня'), findsOneWidget);
    final map = tester.widget<ModulesMapScreen>(find.byType(ModulesMapScreen));
    expect(map.blendTopColor, chromeThemeSurface(ChildThemeId.stars));
  });

  testWidgets('тап по профилю в шапке открывает Мой стиль', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1800));
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    final router = GoRouter(
      initialLocation: '/child/child-42/learn',
      routes: [
        GoRoute(
          path: '/child/:childId/learn',
          builder: (_, _) => const ModulesScreen(childId: 'child-42'),
        ),
        GoRoute(
          path: '/child/:childId/profile/style',
          builder: (_, _) => const Text('Мой стиль'),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          childId: 'child-42',
          modules: sampleModules,
          children: sampleChildren,
        ),
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.tap(find.byKey(kModulesHeaderProfileKey));
    await tester.pump();
    await tester.pump();

    expect(find.text('Мой стиль'), findsOneWidget);
  });

  testWidgets('баннер возраста для 4 и 12 лет, если контент не готов', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1800));
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    Future<void> pumpAge(int age) async {
      final child = Child(
        id: 'child-$age',
        parentId: 1,
        name: 'Нур',
        age: age,
        avatarId: 'boy_1',
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
      );
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey('age-$age'),
          overrides: baseOverrides(
            childId: child.id,
            modules: sampleModules,
            children: [child],
          ),
          child: MaterialApp(home: ModulesScreen(childId: child.id)),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    await pumpAge(4);
    expect(find.textContaining('для возраста 4 года'), findsOneWidget);

    await pumpAge(12);
    expect(find.textContaining('для возраста 12 лет'), findsOneWidget);

    await pumpAge(7);
    expect(find.textContaining('Мы готовим уроки'), findsNothing);
  });

  testWidgets('профиль 11 лет — спокойнее chrome, маскот на месте', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1800));
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    final older = Child(
      id: 'child-42',
      parentId: 1,
      name: 'Ахмад',
      age: 11,
      avatarId: 'boy_1',
      themeId: 'stars',
      currentStreak: 3,
      totalPoints: 12,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          childId: 'child-42',
          modules: sampleModules,
          children: [older],
        ),
        child: const MaterialApp(home: ModulesScreen(childId: 'child-42')),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Карта'), findsOneWidget);
    expect(find.text('Выбери раздел'), findsOneWidget);
    expect(find.text('Книга знаний'), findsOneWidget);
    expect(find.text('Твоя карта'), findsNothing);
    expect(find.textContaining('Ахмад!'), findsNothing);
    expect(find.textContaining('Ассаляму алейкум, Ахмад'), findsOneWidget);
    expect(find.byType(MascotSpeechBubble), findsOneWidget);
    expect(find.text('Сегодня — глава «Арабский алфавит»'), findsOneWidget);
  });

  testWidgets('ModulesScreen показывает пустое состояние', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(childId: 'child-1', modules: const []),
        child: const MaterialApp(home: ModulesScreen(childId: 'child-1')),
      ),
    );

    await tester.pump();
    await tester.pump();

    expect(find.text('Пока нет доступных модулей'), findsOneWidget);
  });

  testWidgets('семейная плашка только при ≥2 детях', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1800));
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    final today = DateTime.now();
    final siblings = [
      Child(
        id: 'child-42',
        parentId: 1,
        name: 'Амина',
        age: 7,
        avatarId: 'boy_1',
        themeId: 'stars',
        currentStreak: 2,
        lastActivityDate: today,
        totalPoints: 12,
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
      ),
      Child(
        id: 'child-43',
        parentId: 1,
        name: 'Юсуф',
        age: 8,
        avatarId: 'boy_1',
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          childId: 'child-42',
          modules: sampleModules,
          children: siblings,
        ),
        child: const MaterialApp(home: ModulesScreen(childId: 'child-42')),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byKey(kFamilyChapterStripKey), findsOneWidget);
    expect(find.textContaining('Сегодня главу открыли: Амина'), findsOneWidget);
    expect(find.textContaining('ещё нет: Юсуф'), findsOneWidget);
  });
}

class _FakeLearningPreferences implements ChildLearningPreferences {
  _FakeLearningPreferences({this.preferredModuleId});

  final String? preferredModuleId;

  @override
  Future<void> savePreferredModule(String childId, String? moduleId) async {}

  @override
  Future<String?> readPreferredModule(String childId) async =>
      preferredModuleId;

  @override
  Future<void> dismissAgeBanner(String childId) async {}

  @override
  Future<bool> isAgeBannerDismissed(String childId) async => false;

  @override
  Future<void> markParentShareCardShown(String childId, {DateTime? now}) async {}

  @override
  Future<bool> wasParentShareCardShownToday(
    String childId, {
    DateTime? now,
  }) async => false;
}

class _FakeProgress extends Progress {
  _FakeProgress(this.items);

  final List<models.Progress> items;

  @override
  Future<List<models.Progress>> build(String childId) async => items;
}

class _FakeModules extends Modules {
  _FakeModules(this.modules);

  final List<ModuleSummary> modules;

  @override
  Future<List<ModuleSummary>> build(String childId) async => modules;
}

class _FakeChildrenList extends ChildrenList {
  _FakeChildrenList(this.children);

  final List<Child> children;

  @override
  Future<List<Child>> build() async => children;
}
