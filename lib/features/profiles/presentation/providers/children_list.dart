import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/children_repository.dart';
import '../../domain/models/child.dart';

part 'children_list.g.dart';

/// Список профилей детей текущего родителя.
@riverpod
class ChildrenList extends _$ChildrenList {
  @override
  Future<List<Child>> build() {
    var disposed = false;
    ref.onDispose(() => disposed = true);
    return ref
        .watch(childrenRepositoryProvider)
        .watchChildren(
          onRevalidated: (fresh) {
            if (!disposed) {
              state = AsyncData(fresh);
            }
          },
        );
  }

  /// Перезагружает список профилей с сервера.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(childrenRepositoryProvider).getChildren(),
    );
  }

  /// Обновляет стиль профиля и патчит локальный список.
  Future<Child> updateStyle({
    required String id,
    String? paletteId,
    String? themeId,
    String? avatarFrameId,
    String? avatarId,
  }) async {
    final updated = await ref
        .read(childrenRepositoryProvider)
        .updateChildStyle(
          id: id,
          paletteId: paletteId,
          themeId: themeId,
          avatarFrameId: avatarFrameId,
          avatarId: avatarId,
        );

    _patchLocal(updated);
    return updated;
  }

  /// Обновляет идентичность (имя / возраст / аватар) — родительский edit.
  ///
  /// Не отправляет поля стиля (`palette_id` / `theme_id` / `avatar_frame_id`).
  Future<Child> updateIdentity({
    required String id,
    required String name,
    required int age,
    String? avatarId,
  }) async {
    final updated = await ref
        .read(childrenRepositoryProvider)
        .updateChild(id: id, name: name, age: age, avatarId: avatarId);

    _patchLocal(updated);
    return updated;
  }

  void _patchLocal(Child updated) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData([
      for (final child in current)
        if (child.id == updated.id) updated else child,
    ]);
  }
}
