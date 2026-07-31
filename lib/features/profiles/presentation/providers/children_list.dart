import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/children_repository.dart';
import '../../domain/models/child.dart';

part 'children_list.g.dart';

/// Список профилей детей текущего родителя.
@riverpod
class ChildrenList extends _$ChildrenList {
  @override
  Future<List<Child>> build() {
    return ref.watch(childrenRepositoryProvider).getChildren();
  }

  /// Перезагружает список профилей с сервера.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(childrenRepositoryProvider).getChildren(),
    );
  }
}
