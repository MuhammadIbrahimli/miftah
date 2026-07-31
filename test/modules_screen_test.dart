import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/models/module_summary.dart';
import 'package:miftah/features/lessons/presentation/modules_screen.dart';
import 'package:miftah/features/lessons/presentation/providers/modules.dart';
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
      name: 'Амина',
      ageGroup: '6-9',
      avatarId: 'default',
      currentStreak: 3,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    ),
  ];

  testWidgets('ModulesScreen показывает сетку карточек модулей', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          modulesProvider(
            'child-42',
          ).overrideWith(() => _FakeModules(sampleModules)),
          childrenListProvider.overrideWith(
            () => _FakeChildrenList(sampleChildren),
          ),
        ],
        child: const MaterialApp(home: ModulesScreen(childId: 'child-42')),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Разделы'), findsOneWidget);
    expect(find.byTooltip('Сменить профиль'), findsOneWidget);
    expect(find.textContaining('Амина!'), findsOneWidget);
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
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          modulesProvider('child-1').overrideWith(() => _FakeModules(const [])),
        ],
        child: const MaterialApp(home: ModulesScreen(childId: 'child-1')),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Пока нет доступных модулей'), findsOneWidget);
  });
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
