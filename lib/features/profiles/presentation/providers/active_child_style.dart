import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/style/child_style_prefs.dart';
import 'children_list.dart';

part 'active_child_style.g.dart';

/// Активный стиль профиля [childId] (палитра / тема / рамка).
///
/// Пока список грузится или ребёнок не найден — [ChildStylePrefs.defaults].
@riverpod
ChildStylePrefs activeChildStyle(ActiveChildStyleRef ref, String childId) {
  final children = ref.watch(childrenListProvider).valueOrNull;
  if (children == null) {
    return ChildStylePrefs.defaults;
  }

  for (final child in children) {
    if (child.id == childId) {
      return ChildStylePrefs.fromChild(child);
    }
  }

  return ChildStylePrefs.defaults;
}
