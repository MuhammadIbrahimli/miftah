import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/profiles/domain/child_edit_scope.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/features/profiles/domain/models/profile_avatar.dart';
import 'package:miftah/features/profiles/presentation/my_style_screen.dart';
import 'package:miftah/features/profiles/presentation/providers/avatars_catalog.dart';
import 'package:miftah/features/profiles/presentation/providers/children_list.dart';

void main() {
  final sampleChild = Child(
    id: 'child-1',
    parentId: 1,
    name: 'Ахмад',
    age: 7,
    avatarId: 'boy_1',
    paletteId: 'olive',
    themeId: 'book',
    avatarFrameId: 'plain',
    totalPoints: 50,
    currentStreak: 2,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
  );

  final lockedChild = Child(
    id: 'child-2',
    parentId: 1,
    name: 'Аиша',
    age: 8,
    avatarId: 'girl_1',
    paletteId: 'olive',
    themeId: 'book',
    avatarFrameId: 'plain',
    totalPoints: 0,
    currentStreak: 0,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
  );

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

  testWidgets('MyStyleScreen показывает секции и сохраняет палитру', (
    tester,
  ) async {
    final list = _FakeChildrenList([sampleChild]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          childrenListProvider.overrideWith(() => list),
          avatarsCatalogProvider.overrideWith(
            () => _FakeAvatarsCatalog(sampleAvatars),
          ),
        ],
        child: const MaterialApp(
          home: MyStyleScreen(childId: 'child-1'),
        ),
      ),
    );

    await tester.pump();
    await tester.pump();

    expect(find.text('Мой стиль'), findsOneWidget);
    expect(find.text(ChildEditScope.childStyleSubtitle), findsOneWidget);
    expect(find.text('Аватар'), findsOneWidget);
    expect(find.text('Палитра'), findsOneWidget);
    expect(find.text('Олива'), findsOneWidget);
    expect(find.text('Небо'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Тема'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(find.text('Тема'), findsOneWidget);
    expect(find.text('Книга'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Рамка'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(find.text('Рамка'), findsOneWidget);
    expect(find.text('Простая'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Звук'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(find.text('Звук'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Небо'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();

    await tester.tap(find.text('Небо'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(list.lastPaletteId, 'sky');
    expect(find.text('Сохранено'), findsOneWidget);
  });

  testWidgets('MyStyleScreen блокирует закрытую палитру', (tester) async {
    final list = _FakeChildrenList([lockedChild]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          childrenListProvider.overrideWith(() => list),
          avatarsCatalogProvider.overrideWith(
            () => _FakeAvatarsCatalog(sampleAvatars),
          ),
        ],
        child: const MaterialApp(
          home: MyStyleScreen(childId: 'child-2'),
        ),
      ),
    );

    await tester.pump();
    await tester.pump();

    expect(find.text('25 очков или 2 дня подряд'), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsWidgets);

    await tester.tap(find.text('Небо'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(list.lastPaletteId, isNull);
    expect(find.text('Пока закрыто'), findsOneWidget);
    expect(find.textContaining('«Небо»'), findsWidgets);
    expect(find.text('Понятно!'), findsOneWidget);
    expect(find.text('Сохранено'), findsNothing);
  });
}

class _FakeChildrenList extends ChildrenList {
  _FakeChildrenList(this.children);

  List<Child> children;
  String? lastPaletteId;

  @override
  Future<List<Child>> build() async => children;

  @override
  Future<Child> updateStyle({
    required String id,
    String? paletteId,
    String? themeId,
    String? avatarFrameId,
    String? avatarId,
  }) async {
    lastPaletteId = paletteId;
    final updated = children.first.copyWith(
      paletteId: paletteId ?? children.first.paletteId,
      themeId: themeId ?? children.first.themeId,
      avatarFrameId: avatarFrameId ?? children.first.avatarFrameId,
      avatarId: avatarId ?? children.first.avatarId,
    );
    children = [updated];
    state = AsyncData(children);
    return updated;
  }
}

class _FakeAvatarsCatalog extends AvatarsCatalog {
  _FakeAvatarsCatalog(this.avatars);

  final List<ProfileAvatar> avatars;

  @override
  Future<List<ProfileAvatar>> build() async => avatars;
}
