import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/features/profiles/presentation/child_profile_tab_screen.dart';
import 'package:miftah/features/profiles/presentation/providers/children_list.dart';

void main() {
  final sampleChildren = [
    Child(
      id: 'child-1',
      parentId: 1,
      name: 'Ахмад',
      age: 7,
      avatarId: 'default',
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    ),
  ];

  testWidgets('ChildProfileTabScreen показывает имя и действия', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          childrenListProvider.overrideWith(
            () => _FakeChildrenList(sampleChildren),
          ),
        ],
        child: const MaterialApp(
          home: ChildProfileTabScreen(childId: 'child-1'),
        ),
      ),
    );

    await tester.pump();
    await tester.pump();

    expect(find.text('Профиль'), findsOneWidget);
    expect(find.text('Ахмад'), findsOneWidget);
    expect(find.text('7 лет'), findsOneWidget);
    expect(find.text('Мой стиль'), findsOneWidget);
    expect(find.text('Сменить профиль'), findsOneWidget);
    expect(find.text('Для мамы и папы'), findsOneWidget);
  });
}

class _FakeChildrenList extends ChildrenList {
  _FakeChildrenList(this.children);

  final List<Child> children;

  @override
  Future<List<Child>> build() async => children;
}
