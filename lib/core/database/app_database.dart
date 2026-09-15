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
import 'tables/cached_payloads.dart';
import 'tables/letters.dart';
import 'tables/pending_progress.dart';
import 'tables/pending_usage_sessions.dart';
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
    CachedPayloads,
    PendingUsageSessions,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Открывает базу в каталоге приложения.
  AppDatabase() : super(_openConnection());

  /// Создаёт базу с произвольным executor (тесты, in-memory).
  AppDatabase.forExecutor(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(cachedPayloads);
      }
      if (from < 3) {
        await migrator.createTable(pendingUsageSessions);
      }
    },
  );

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
      godNames: lesson.content.godNames,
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
    final moduleRows = <CachedModulesCompanion>[];
    final lessonRows = <CachedLessonsCompanion>[];
    final letterLessonIds = <String>[];
    final letterRows = <LettersCompanion>[];

    for (final module in modules) {
      moduleRows.add(
        CachedModulesCompanion.insert(
          id: module.id,
          title: module.title,
          order: module.order,
          ageGroup: module.ageGroup,
          cachedAt: now,
        ),
      );

      for (final lesson in module.lessons) {
        lessonRows.add(
          CachedLessonsCompanion(
            id: Value(lesson.id),
            moduleId: Value(lesson.moduleId),
            title: Value(lesson.title),
            order: Value(lesson.order),
            status: Value(lesson.status),
            cachedAt: Value(now),
          ),
        );
        final lessonLetters = lesson.content.letters;
        if (lessonLetters != null && lessonLetters.isNotEmpty) {
          letterLessonIds.add(lesson.id);
          letterRows.addAll(lessonLetters.map(_letterToCompanion));
        }
      }
    }

    await transaction(() async {
      await batch((batch) {
        batch.deleteAll(cachedModules);
        if (moduleRows.isNotEmpty) {
          batch.insertAllOnConflictUpdate(cachedModules, moduleRows);
        }
        // Companion без contentJson обновляет только метаданные и сохраняет
        // ранее загруженный полный контент урока.
        if (lessonRows.isNotEmpty) {
          batch.insertAllOnConflictUpdate(cachedLessons, lessonRows);
        }
        for (final lessonId in letterLessonIds) {
          batch.deleteWhere(letters, (row) => row.lessonId.equals(lessonId));
        }
        if (letterRows.isNotEmpty) {
          batch.insertAllOnConflictUpdate(letters, letterRows);
        }
      });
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
    final lessonsByModule = <String, List<CachedLesson>>{};
    for (final lesson in lessonRows) {
      (lessonsByModule[lesson.moduleId] ??= <CachedLesson>[]).add(lesson);
    }

    return [
      for (final module in moduleRows)
        Module(
          id: module.id,
          title: module.title,
          order: module.order,
          ageGroup: module.ageGroup,
          lessons: [
            for (final lesson
                in lessonsByModule[module.id] ?? const <CachedLesson>[])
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
      await batch((batch) {
        batch.deleteWhere(
          progressEntries,
          (row) => row.childId.equals(childId),
        );
        if (items.isNotEmpty) {
          batch.insertAllOnConflictUpdate(
            progressEntries,
            items.map(_progressToCompanion).toList(growable: false),
          );
        }
      });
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

  // --- Offline usage queue ---------------------------------------------------

  /// Добавляет или обновляет сессию в очереди, не уменьшая её длительность.
  Future<void> enqueuePendingUsageSession({
    required String sessionId,
    required String childId,
    required String usageDate,
    required DateTime startedAt,
    required int durationSeconds,
  }) {
    return transaction(() async {
      final existing = await (select(
        pendingUsageSessions,
      )..where((row) => row.sessionId.equals(sessionId))).getSingleOrNull();
      final maxDuration =
          existing != null && existing.durationSeconds > durationSeconds
          ? existing.durationSeconds
          : durationSeconds;

      await into(pendingUsageSessions).insertOnConflictUpdate(
        PendingUsageSessionsCompanion.insert(
          sessionId: sessionId,
          childId: childId,
          usageDate: usageDate,
          startedAt: startedAt.toUtc(),
          durationSeconds: maxDuration,
          createdAt: existing?.createdAt ?? DateTime.now().toUtc(),
        ),
      );
    });
  }

  /// Возвращает ожидающие сессии в порядке постановки в очередь.
  Future<List<PendingUsageSession>> getPendingUsageSessions() {
    return (select(
      pendingUsageSessions,
    )..orderBy([(row) => OrderingTerm.asc(row.createdAt)])).get();
  }

  /// Удаляет успешно отправленную или невалидную сессию.
  Future<void> removePendingUsageSession(String sessionId) {
    return (delete(
      pendingUsageSessions,
    )..where((row) => row.sessionId.equals(sessionId))).go();
  }

  /// Полностью очищает очередь сессий.
  Future<void> clearPendingUsageSessions() => delete(pendingUsageSessions).go();

  // --- Generic SWR payloads -------------------------------------------------

  /// Сохраняет небольшой JSON payload по стабильному [cacheKey].
  Future<void> cachePayload(String cacheKey, String payloadJson) {
    return into(cachedPayloads).insertOnConflictUpdate(
      CachedPayloadsCompanion.insert(
        cacheKey: cacheKey,
        payloadJson: payloadJson,
        cachedAt: DateTime.now().toUtc(),
      ),
    );
  }

  /// Возвращает JSON payload или `null`, если он ещё не кэшировался.
  Future<String?> getCachedPayload(String cacheKey) async {
    final row = await (select(
      cachedPayloads,
    )..where((table) => table.cacheKey.equals(cacheKey))).getSingleOrNull();
    return row?.payloadJson;
  }

  /// Очищает профильные payload при выходе из родительской сессии.
  Future<void> clearCachedPayloads() => delete(cachedPayloads).go();

  /// Очищает данные аккаунта, которые нельзя переносить в другую сессию.
  Future<void> clearProfileData() {
    return transaction(() async {
      await delete(cachedPayloads).go();
      await delete(pendingUsageSessions).go();
      await delete(pendingProgressSyncs).go();
      await delete(progressEntries).go();
    });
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
