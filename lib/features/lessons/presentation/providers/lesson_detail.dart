import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/lessons_repository.dart';
import '../../domain/models/lesson.dart';

part 'lesson_detail.g.dart';

/// Детали одного урока (`GET /lessons/{id}`) для экрана прохождения.
///
/// Stale-while-revalidate: сначала кэш Drift, затем фоновое обновление.
@riverpod
class LessonDetail extends _$LessonDetail {
  @override
  Future<Lesson> build(String lessonId) {
    var disposed = false;
    ref.onDispose(() => disposed = true);

    return ref
        .watch(lessonsRepositoryProvider)
        .getLessonDetail(
          lessonId,
          onRevalidated: (fresh) {
            if (disposed) return;
            state = AsyncData(fresh);
          },
        );
  }

  /// Перезагружает урок с сервера.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(lessonsRepositoryProvider).getLessonDetail(lessonId),
    );
  }
}
