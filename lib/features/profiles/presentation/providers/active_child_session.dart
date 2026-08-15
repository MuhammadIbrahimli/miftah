import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/style/child_palettes.dart';
import '../../domain/style/child_style_prefs.dart';
import 'children_list.dart';

part 'active_child_session.g.dart';

/// Id активного детского профиля (после выбора на /profiles).
///
/// `null` — снаружи детской сессии (логин, список профилей, кабинет родителя).
@Riverpod(keepAlive: true)
class ActiveChildId extends _$ActiveChildId {
  @override
  String? build() => null;

  /// Запоминает выбранный профиль [id].
  void select(String id) {
    state = id;
  }

  /// Сбрасывает сессию (выход к списку профилей).
  void clear() {
    state = null;
  }
}

/// Палитра активного ребёнка; без сессии — [ChildPalette.olive].
@riverpod
ChildPalette activeAppPalette(ActiveAppPaletteRef ref) {
  final childId = ref.watch(activeChildIdProvider);
  if (childId == null) {
    return ChildPalette.olive;
  }

  final children = ref.watch(childrenListProvider).valueOrNull;
  if (children == null) {
    return ChildPalette.olive;
  }

  for (final child in children) {
    if (child.id == childId) {
      return ChildStylePrefs.fromChild(child).palette;
    }
  }

  return ChildPalette.olive;
}
