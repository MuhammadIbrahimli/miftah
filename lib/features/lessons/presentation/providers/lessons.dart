import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/lessons_repository.dart';
import '../../domain/models/module.dart';

part 'lessons.g.dart';

/// Список модулей с уроками для профиля ребёнка.
///
/// Контент общий (`GET /lessons`); [childId] — ключ family для будущего
/// прогресса и кэша на экране уроков.
///
/// Stale-while-revalidate: сначала кэш Drift, затем фоновое обновление.
@riverpod
class Lessons extends _$Lessons {
  @override
  Future<List<Module>> build(String childId) {
    var disposed = false;
    ref.onDispose(() => disposed = true);

    return ref
        .watch(lessonsRepositoryProvider)
        .getLessons(
          onRevalidated: (fresh) {
            if (disposed) return;
            state = AsyncData(fresh);
          },
        );
  }

  /// Перезагружает модули и уроки с сервера.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(lessonsRepositoryProvider).getLessons(),
    );
  }
}
