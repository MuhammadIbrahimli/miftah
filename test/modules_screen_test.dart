import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/models/module_summary.dart';
import 'package:miftah/features/lessons/presentation/modules_screen.dart';
import 'package:miftah/features/lessons/presentation/providers/modules.dart';
import 'package:miftah/features/onboarding/data/child_learning_preferences.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/features/profiles/presentation/providers/children_list.dart';
import 'package:miftah/shared/widgets/module_card.dart';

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
      ageGroup: '6-9',
      avatarId: 'boy_1',
      currentStreak: 3,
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
        _FakeLearningPreferences(),
      ),
    ];
  }

  testWidgets('ModulesScreen показывает сетку карточек модулей', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1400));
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

    expect(find.text('Разделы'), findsOneWidget);
    expect(find.byTooltip('Сменить профиль'), findsOneWidget);
    expect(find.textContaining('Ахмад!'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);
    expect(find.text('Арабский алфавит'), findsOneWidget);
    expect(find.text('Короткие суры'), findsOneWidget);
    expect(find.text('Истории пророков'), findsOneWidget);
    expect(find.text('Дуа'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('0%'), findsNWidgets(3));
    expect(find.byType(ModuleCard), findsNWidgets(4));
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
  @override
  Future<void> savePreferredModule(String childId, String? moduleId) async {}

  @override
  Future<String?> readPreferredModule(String childId) async => null;

  @override
  Future<void> dismissAgeBanner(String childId) async {}

  @override
  Future<bool> isAgeBannerDismissed(String childId) async => false;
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
