import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/utils/child_age.dart';
import '../../domain/child_presentation_mode.dart';
import 'children_list.dart';

part 'presentation_mode.g.dart';

/// Режим подачи UI для профиля [childId], выведенный из [Child.age].
///
/// Не хранится отдельно: пока список грузится или ребёнок не найден —
/// возраст по умолчанию ([kChildAgeDefault] → junior).
@riverpod
ChildPresentationMode presentationMode(
  PresentationModeRef ref,
  String childId,
) {
  final children = ref.watch(childrenListProvider).valueOrNull;
  if (children != null) {
    for (final child in children) {
      if (child.id == childId) {
        return presentationModeFromAge(child.age);
      }
    }
  }
  return presentationModeFromAge(kChildAgeDefault);
}
