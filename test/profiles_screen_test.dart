import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/features/profiles/presentation/profiles_screen.dart';
import 'package:miftah/features/profiles/presentation/providers/children_list.dart';

void main() {
  final sampleChildren = [
    Child(
      id: '1',
      parentId: 1,
      name: 'Амина',
      ageGroup: '6-9',
      avatarId: 'default',
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    ),
  ];

  testWidgets('ProfilesScreen показывает список и кнопку добавления', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          childrenListProvider.overrideWith(
            () => _FakeChildrenList(sampleChildren),
          ),
        ],
        child: const MaterialApp(home: ProfilesScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Кто учится сегодня?'), findsOneWidget);
    expect(find.text('Амина'), findsOneWidget);
    expect(find.text('6–9 лет'), findsOneWidget);
    expect(find.text('Добавить'), findsOneWidget);
    expect(find.text('Панель родителя'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);
  });

  testWidgets('ProfilesScreen показывает назад при открытии поверх стека', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          childrenListProvider.overrideWith(
            () => _FakeChildrenList(sampleChildren),
          ),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProfilesScreen(),
                    ),
                  );
                },
                child: const Text('Открыть'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();

    expect(find.text('Управление профилями'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
    expect(find.text('Панель родителя'), findsNothing);

    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Открыть'), findsOneWidget);
  });

  testWidgets('ProfilesScreen открывает форму создания профиля', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          childrenListProvider.overrideWith(() => _FakeChildrenList(const [])),
        ],
        child: const MaterialApp(home: ProfilesScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Здесь пока тихо'), findsOneWidget);
    expect(
      find.text('Добавьте первый профиль — и учёба начнётся!'),
      findsOneWidget,
    );
    await tester.tap(find.text('Добавить').first);
    await tester.pumpAndSettle();

    expect(find.text('Имя ребёнка'), findsOneWidget);
    expect(find.text('Например: Амина'), findsOneWidget);
    expect(find.text('Возраст'), findsOneWidget);
    expect(find.text('Далее'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Амина');
    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();

    expect(find.text('Установить PIN для этого профиля'), findsOneWidget);
    expect(find.text('Пропустить'), findsOneWidget);
    expect(find.text('Сохранить PIN'), findsOneWidget);
  });

  testWidgets('ProfilesScreen показывает замок для профиля с PIN', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          childrenListProvider.overrideWith(
            () => _FakeChildrenList([
              Child(
                id: '1',
                parentId: 1,
                name: 'Амина',
                ageGroup: '6-9',
                avatarId: 'default',
                hasPin: true,
                createdAt: DateTime.utc(2026, 1, 1),
                updatedAt: DateTime.utc(2026, 1, 1),
              ),
            ]),
          ),
        ],
        child: const MaterialApp(home: ProfilesScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
  });
}

class _FakeChildrenList extends ChildrenList {
  _FakeChildrenList(this.children);

  final List<Child> children;

  @override
  Future<List<Child>> build() async => children;
}
