import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/network/api_client.dart';
import 'package:miftah/features/profiles/data/children_repository.dart';
import 'package:miftah/features/profiles/domain/child_edit_scope.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/features/profiles/domain/models/profile_avatar.dart';
import 'package:miftah/features/profiles/presentation/profiles_screen.dart';
import 'package:miftah/features/profiles/presentation/providers/avatars_catalog.dart';
import 'package:miftah/features/profiles/presentation/providers/children_list.dart';

void main() {
  final sampleChildren = [
    Child(
      id: '1',
      parentId: 1,
      name: 'Ахмад',
      age: 7,
      avatarId: 'boy_1',
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    ),
  ];

  final sampleAvatars = [
    const ProfileAvatar(
      id: 'boy_1',
      label: 'Мальчик 1',
      gender: 'boy',
      path: 'avatars/boy_1.png',
    ),
    const ProfileAvatar(
      id: 'girl_1',
      label: 'Девочка 1',
      gender: 'girl',
      path: 'avatars/girl_1.png',
    ),
  ];

  List<Override> baseOverrides({
    List<Child> children = const [],
    ChildrenRepository? repository,
  }) {
    return [
      childrenListProvider.overrideWith(() => _FakeChildrenList(children)),
      avatarsCatalogProvider.overrideWith(
        () => _FakeAvatarsCatalog(sampleAvatars),
      ),
      if (repository != null)
        childrenRepositoryProvider.overrideWithValue(repository),
    ];
  }

  testWidgets('ProfilesScreen показывает список и кнопку добавления', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(children: sampleChildren),
        child: const MaterialApp(home: ProfilesScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Кто учится сегодня?'), findsOneWidget);
    expect(find.text('Ахмад'), findsOneWidget);
    expect(find.text('7 лет'), findsOneWidget);
    expect(find.text('Добавить'), findsOneWidget);
    expect(find.text('Панель родителя'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);
    expect(find.byIcon(Icons.more_horiz_rounded), findsOneWidget);
  });

  testWidgets('ProfilesScreen показывает назад при открытии поверх стека', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(children: sampleChildren),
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
    expect(find.byTooltip('Назад'), findsOneWidget);
    expect(find.text('Панель родителя'), findsNothing);

    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();

    expect(find.text('Открыть'), findsOneWidget);
  });

  testWidgets('ProfilesScreen открывает форму создания профиля', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(),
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

    expect(find.text('Новый профиль'), findsOneWidget);
    expect(find.text('Имя ребёнка'), findsOneWidget);
    expect(find.text('Например: Ахмад'), findsOneWidget);
    expect(find.text('Возраст'), findsOneWidget);
    expect(find.text('7 лет'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('Аватар'), findsOneWidget);
    expect(find.text('Создать'), findsOneWidget);
    expect(find.text('Отмена'), findsOneWidget);
  });

  testWidgets('ProfilesScreen открывает форму редактирования профиля', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          children: sampleChildren,
          repository: _FakeChildrenRepository(),
        ),
        child: const MaterialApp(home: ProfilesScreen()),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Изменить'));
    await tester.pumpAndSettle();

    expect(find.text('Изменить профиль'), findsOneWidget);
    expect(find.text(ChildEditScope.parentEditHint), findsOneWidget);
    expect(find.text(ChildEditScope.parentAvatarHint), findsOneWidget);
    expect(find.text('Сохранить'), findsOneWidget);
    expect(find.text('Аватар'), findsOneWidget);
    expect(find.text('Ахмад'), findsWidgets);
  });

  testWidgets('ProfilesScreen показывает подтверждение удаления', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: baseOverrides(
          children: sampleChildren,
          repository: _FakeChildrenRepository(),
        ),
        child: const MaterialApp(home: ProfilesScreen()),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();

    expect(find.text('Удалить профиль?'), findsOneWidget);
    expect(
      find.textContaining('Профиль «Ахмад» и весь прогресс'),
      findsOneWidget,
    );
  });
}

class _FakeChildrenList extends ChildrenList {
  _FakeChildrenList(this.children);

  final List<Child> children;

  @override
  Future<List<Child>> build() async => children;
}

class _FakeAvatarsCatalog extends AvatarsCatalog {
  _FakeAvatarsCatalog(this.avatars);

  final List<ProfileAvatar> avatars;

  @override
  Future<List<ProfileAvatar>> build() async => avatars;
}

class _FakeChildrenRepository extends ChildrenRepository {
  _FakeChildrenRepository() : super(apiClient: _UnusedApiClient());

  @override
  Future<Child> updateChild({
    required String id,
    required String name,
    required int age,
    String? avatarId,
  }) async {
    return Child(
      id: id,
      parentId: 1,
      name: name,
      age: age,
      avatarId: avatarId ?? 'boy_1',
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 2),
    );
  }

  @override
  Future<void> deleteChild(String id) async {}
}

class _UnusedApiClient extends ApiClient {
  _UnusedApiClient() : super(secureStorage: const FlutterSecureStorage());
}
