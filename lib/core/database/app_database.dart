import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/lessons/domain/models/letter.dart';
import '../../features/lessons/domain/models/lesson.dart';
import '../../features/lessons/domain/models/lesson_content.dart';
import '../../features/lessons/domain/models/module.dart';
import '../../features/progress/domain/models/progress.dart';
import '../../features/progress/domain/models/progress_lesson.dart';
import 'tables/cached_lessons.dart';
import 'tables/cached_modules.dart';
import 'tables/letters.dart';
import 'tables/pending_progress.dart';
import 'tables/progress_entries.dart';

part 'app_database.g.dart';

/// Локальная SQLite-база (Drift) для кэша уроков и прогресса.
@DriftDatabase(
  tables: [
    Letters,
    ProgressEntries,
    PendingProgressSyncs,
    CachedModules,
    CachedLessons,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Открывает базу в каталоге приложения.
  AppDatabase() : super(_openConnection());

  /// Создаёт базу с произвольным executor (тесты, in-memory).
  AppDatabase.forExecutor(super.executor);

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'miftah_cache',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }

  // --- Letters / Lessons cache ------------------------------------------------

  /// Сохраняет урок и его буквы после успешной загрузки с сервера.
  Future<void> cacheLesson(Lesson lesson) async {
    final now = DateTime.now().toUtc();
    final contentWithoutLetters = LessonContent(
      ayahs: lesson.content.ayahs,
      storyChapters: lesson.content.storyChapters,
      dua: lesson.content.dua,
      quizQuestions: lesson.content.quizQuestions,
    );

    await transaction(() async {
      await into(cachedLessons).insertOnConflictUpdate(
        CachedLessonsCompanion.insert(
          id: lesson.id,
          moduleId: lesson.moduleId,
          title: lesson.title,
          order: lesson.order,
          status: lesson.status,
          contentJson: Value(jsonEncode(contentWithoutLetters.toJson())),
          cachedAt: now,
        ),
      );

      await (delete(letters)..where((t) => t.lessonId.equals(lesson.id))).go();

      final letterRows = lesson.content.letters ?? const <Letter>[];
      for (final letter in letterRows) {
        await into(letters).insertOnConflictUpdate(_letterToCompanion(letter));
      }
    });
  }

  /// Сохраняет список модулей с уроками (метаданные для списка).
  Future<void> cacheModules(List<Module> modules) async {
    final now = DateTime.now().toUtc();

    await transaction(() async {
      await delete(cachedModules).go();

      for (final module in modules) {
        await into(cachedModules).insertOnConflictUpdate(
          CachedModulesCompanion.insert(
            id: module.id,
            title: module.title,
            order: module.order,
            ageGroup: module.ageGroup,
            cachedAt: now,
          ),
        );

        for (final lesson in module.lessons) {
          final existing = await (select(
            cachedLessons,
          )..where((t) => t.id.equals(lesson.id))).getSingleOrNull();

          // Не затираем полный контент урока при обновлении только списка.
          if (existing != null) {
            await (update(
              cachedLessons,
            )..where((t) => t.id.equals(lesson.id))).write(
              CachedLessonsCompanion(
                moduleId: Value(lesson.moduleId),
                title: Value(lesson.title),
                order: Value(lesson.order),
                status: Value(lesson.status),
                cachedAt: Value(now),
              ),
            );
          } else {
            await into(cachedLessons).insert(
              CachedLessonsCompanion.insert(
                id: lesson.id,
                moduleId: lesson.moduleId,
                title: lesson.title,
                order: lesson.order,
                status: lesson.status,
                cachedAt: now,
              ),
            );
          }

          final letterRows = lesson.content.letters;
          if (letterRows != null && letterRows.isNotEmpty) {
            await (delete(
              letters,
            )..where((t) => t.lessonId.equals(lesson.id))).go();
            for (final letter in letterRows) {
              await into(
                letters,
              ).insertOnConflictUpdate(_letterToCompanion(letter));
            }
          }
        }
      }
    });
  }

  /// Возвращает закэшированные модули с уроками или `null`, если кэш пуст.
  Future<List<Module>?> getCachedModules() async {
    final moduleRows = await (select(
      cachedModules,
    )..orderBy([(t) => OrderingTerm.asc(t.order)])).get();
    if (moduleRows.isEmpty) return null;

    final lessonRows = await (select(
      cachedLessons,
    )..orderBy([(t) => OrderingTerm.asc(t.order)])).get();

    return [
      for (final module in moduleRows)
        Module(
          id: module.id,
          title: module.title,
          order: module.order,
          ageGroup: module.ageGroup,
          lessons: [
            for (final lesson in lessonRows.where(
              (l) => l.moduleId == module.id,
            ))
              Lesson(
                id: lesson.id,
                moduleId: lesson.moduleId,
                title: lesson.title,
                order: lesson.order,
                status: lesson.status,
                content: const LessonContent(),
              ),
          ],
        ),
    ];
  }

  /// Возвращает урок из кэша (с буквами) или `null`.
  Future<Lesson?> getCachedLesson(String lessonId) async {
    final row = await (select(
      cachedLessons,
    )..where((t) => t.id.equals(lessonId))).getSingleOrNull();
    if (row == null) return null;

    final letterRows = await (select(
      letters,
    )..where((t) => t.lessonId.equals(lessonId))).get();

    final contentMap =
        jsonDecode(row.contentJson) as Map<String, dynamic>? ?? {};
    final baseContent = LessonContent.fromJson(contentMap);

    return Lesson(
      id: row.id,
      moduleId: row.moduleId,
      title: row.title,
      order: row.order,
      status: row.status,
      content: baseContent.copyWith(
        letters: letterRows.isEmpty
            ? baseContent.letters
            : letterRows.map(_letterFromRow).toList(),
      ),
    );
  }

  // --- Progress cache --------------------------------------------------------

  /// Сохраняет список прогресса ребёнка (полная замена для childId).
  Future<void> cacheProgressList(String childId, List<Progress> items) async {
    await transaction(() async {
      await (delete(
        progressEntries,
      )..where((t) => t.childId.equals(childId))).go();
      for (final item in items) {
        await into(
          progressEntries,
        ).insertOnConflictUpdate(_progressToCompanion(item));
      }
    });
  }

  /// Upsert одной записи прогресса.
  Future<void> upsertProgress(Progress progress) async {
    // Удаляем старую запись по (childId, lessonId), если id изменился.
    await (delete(progressEntries)..where(
          (t) =>
              t.childId.equals(progress.childId) &
              t.lessonId.equals(progress.lessonId),
        ))
        .go();
    await into(
      progressEntries,
    ).insertOnConflictUpdate(_progressToCompanion(progress));
  }

  /// Возвращает закэшированный прогресс ребёнка.
  Future<List<Progress>> getCachedProgress(String childId) async {
    final rows =
        await (select(progressEntries)
              ..where((t) => t.childId.equals(childId))
              ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
            .get();
    return rows.map(_progressFromRow).toList();
  }

  // --- Offline progress queue ------------------------------------------------

  /// Добавляет сохранение прогресса в офлайн-очередь.
  Future<void> enqueuePendingProgress({
    required String childId,
    required String lessonId,
    required int stars,
  }) async {
    // Одна актуальная запись на пару child+lesson.
    await (delete(pendingProgressSyncs)..where(
          (t) => t.childId.equals(childId) & t.lessonId.equals(lessonId),
        ))
        .go();

    await into(pendingProgressSyncs).insert(
      PendingProgressSyncsCompanion.insert(
        childId: childId,
        lessonId: lessonId,
        stars: stars,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  /// Все записи очереди синхронизации (FIFO).
  Future<List<PendingProgressSync>> getPendingProgress() {
    return (select(
      pendingProgressSyncs,
    )..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();
  }

  /// Удаляет запись из очереди после успешной отправки.
  Future<void> removePendingProgress(int id) {
    return (delete(pendingProgressSyncs)..where((t) => t.id.equals(id))).go();
  }

  // --- Mappers ---------------------------------------------------------------

  LettersCompanion _letterToCompanion(Letter letter) {
    return LettersCompanion.insert(
      id: letter.id,
      lessonId: letter.lessonId,
      letter: letter.letter,
      nameRu: letter.nameRu,
      formInitial: letter.formInitial,
      formMedial: letter.formMedial,
      formFinal: letter.formFinal,
      formIsolated: letter.formIsolated,
      audioFile: letter.audioFile,
    );
  }

  Letter _letterFromRow(LetterRow row) {
    return Letter(
      id: row.id,
      lessonId: row.lessonId,
      letter: row.letter,
      nameRu: row.nameRu,
      formInitial: row.formInitial,
      formMedial: row.formMedial,
      formFinal: row.formFinal,
      formIsolated: row.formIsolated,
      audioFile: row.audioFile,
    );
  }

  ProgressEntriesCompanion _progressToCompanion(Progress progress) {
    return ProgressEntriesCompanion.insert(
      id: progress.id,
      childId: progress.childId,
      lessonId: progress.lessonId,
      completed: progress.completed,
      stars: progress.stars,
      completedAt: Value(progress.completedAt),
      lessonTitle: progress.lesson.title,
      lessonModuleId: progress.lesson.moduleId,
      lessonOrder: progress.lesson.order,
      updatedAt: progress.updatedAt,
    );
  }

  Progress _progressFromRow(ProgressEntry row) {
    return Progress(
      id: row.id,
      childId: row.childId,
      lessonId: row.lessonId,
      completed: row.completed,
      stars: row.stars,
      completedAt: row.completedAt,
      lesson: ProgressLesson(
        id: row.lessonId,
        title: row.lessonTitle,
        moduleId: row.lessonModuleId,
        order: row.lessonOrder,
      ),
      updatedAt: row.updatedAt,
    );
  }
}
