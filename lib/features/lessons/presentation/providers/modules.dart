import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../progress/presentation/providers/progress.dart';
import '../../data/lessons_repository.dart';
import '../../domain/models/module_summary.dart';

part 'modules.g.dart';

/// Список модулей с агрегированным прогрессом для профиля ребёнка.
///
/// Контент — `GET /lessons`; прогресс — [progressProvider].
@riverpod
class Modules extends _$Modules {
  @override
  Future<List<ModuleSummary>> build(String childId) async {
    var disposed = false;
    ref.onDispose(() => disposed = true);

    final progress =
        ref.watch(progressProvider(childId)).valueOrNull ?? const [];

    return ref
        .watch(lessonsRepositoryProvider)
        .getModules(
          childId,
          progress: progress,
          onRevalidated: (fresh) {
            if (disposed) return;
            state = AsyncData(fresh);
          },
        );
  }

  /// Перезагружает модули с сервера.
  Future<void> refresh() async {
    state = const AsyncLoading();
    final progress =
        ref.read(progressProvider(childId)).valueOrNull ?? const [];
    state = await AsyncValue.guard(
      () => ref
          .read(lessonsRepositoryProvider)
          .getModules(childId, progress: progress),
    );
  }
}
