import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/progress_repository.dart';
import '../../data/progress_sync.dart';
import '../../domain/models/progress.dart' as models;

part 'progress.g.dart';

/// Прогресс ребёнка по урокам (`GET /children/{childId}/progress`).
///
/// Stale-while-revalidate через локальный кэш Drift.
@riverpod
class Progress extends _$Progress {
  @override
  Future<List<models.Progress>> build(String childId) {
    // Запускает слушатель офлайн-очереди при первом обращении к прогрессу.
    ref.watch(progressSyncServiceProvider);

    var disposed = false;
    ref.onDispose(() => disposed = true);

    return ref
        .watch(progressRepositoryProvider)
        .getProgress(
          childId,
          onRevalidated: (fresh) {
            if (disposed) return;
            state = AsyncData(fresh);
          },
        );
  }

  /// Перезагружает прогресс с сервера.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(progressRepositoryProvider).getProgress(childId),
    );
  }
}
