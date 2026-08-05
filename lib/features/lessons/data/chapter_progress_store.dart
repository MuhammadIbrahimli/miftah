import 'package:flutter_riverpod/flutter_riverpod.dart';

/// In-memory хранилище прочитанных глав (per child + lesson).
///
/// Без `dart:io` — работает на web и мобильных. Прогресс урока
/// (звёзды) по-прежнему сохраняется на сервере при завершении.
class ChapterProgressStore {
  ChapterProgressStore();

  final Map<String, Set<String>> _cache = {};

  String _key(String childId, String lessonId) => '$childId|$lessonId';

  /// Возвращает id прочитанных глав для урока.
  Future<Set<String>> readChapters({
    required String childId,
    required String lessonId,
  }) async {
    return Set<String>.from(_cache[_key(childId, lessonId)] ?? const {});
  }

  /// Отмечает главу как прочитанную.
  Future<Set<String>> markRead({
    required String childId,
    required String lessonId,
    required String chapterId,
  }) async {
    final key = _key(childId, lessonId);
    final set = _cache.putIfAbsent(key, () => <String>{});
    set.add(chapterId);
    return Set<String>.from(set);
  }
}

/// Провайдер хранилища прогресса глав.
final chapterProgressStoreProvider = Provider<ChapterProgressStore>((ref) {
  return ChapterProgressStore();
});

/// Прочитанные главы для пары child+lesson.
final readChaptersProvider =
    FutureProvider.family<Set<String>, ({String childId, String lessonId})>((
      ref,
      args,
    ) async {
      return ref
          .read(chapterProgressStoreProvider)
          .readChapters(childId: args.childId, lessonId: args.lessonId);
    });
