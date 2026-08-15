import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/models/module_summary.dart';
import 'package:miftah/features/lessons/presentation/modules_map_screen.dart';
import 'package:miftah/features/lessons/presentation/modules_screen.dart';
import 'package:miftah/features/lessons/presentation/providers/modules.dart';
import 'package:miftah/features/lessons/presentation/widgets/modules_map/module_island_node.dart';
import 'package:miftah/features/onboarding/data/child_learning_preferences.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/features/profiles/domain/style/child_themes.dart';
import 'package:miftah/features/profiles/presentation/providers/children_list.dart';
import 'package:miftah/features/profiles/presentation/widgets/child_chrome_background.dart';
import 'package:miftah/features/progress/domain/models/progress.dart' as models;
import 'package:miftah/features/progress/presentation/providers/progress.dart';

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
      title: 'Дуа',
      order: 4,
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
    expect(find.text('Твоя книга знаний'), findsOneWidget);
    expect(find.textContaining('Ахмад!'), findsOneWidget);
    expect(find.text('0 из 1 урок сегодня'), findsOneWidget);
    expect(
      find.text('Сегодня откроем главу «Арабский алфавит»'),
      findsOneWidget,
    );
    expect(find.text('Твоя карта'), findsOneWidget);
    expect(find.text('Выбери остров и отправляйся в путь'), findsOneWidget);
    expect(find.byType(ModulesMapScreen), findsOneWidget);
    expect(find.text('Остров Букв'), findsOneWidget);
    expect(find.text('Сад Корана'), findsOneWidget);
    expect(find.text('Оазис Историй'), findsOneWidget);
    expect(find.text('Родник Молитв'), findsOneWidget);
    expect(find.text('Цель дня'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.byType(ModuleIslandNode), findsNWidgets(4));
    final map = tester.widget<ModulesMapScreen>(find.byType(ModulesMapScreen));
    expect(map.blendTopColor, chromeThemeSurface(ChildThemeId.stars));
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
