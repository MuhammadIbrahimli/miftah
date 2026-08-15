import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/entities.dart';

class PendingProgress {
  const PendingProgress({
    required this.childId,
    required this.lessonId,
    required this.stars,
  });
  final String childId;
  final String lessonId;
  final int stars;
}

class LocalStore {
  Database? _database;

  Future<Database> get _db async {
    if (_database != null) return _database!;
    final path = p.join(await getDatabasesPath(), 'miftah_cache.db');
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE records (cache_key TEXT PRIMARY KEY, value TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE pending_progress (child_id TEXT NOT NULL, lesson_id TEXT NOT NULL, stars INTEGER NOT NULL, updated_at INTEGER NOT NULL, PRIMARY KEY (child_id, lesson_id))',
        );
      },
    );
    return _database!;
  }

  Future<void> writeJson(String key, dynamic value) async {
    final db = await _db;
    await db.insert('records', {
      'cache_key': key,
      'value': jsonEncode(value),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<dynamic> readJson(String key) async {
    try {
      final rows = await (await _db).query(
        'records',
        where: 'cache_key = ?',
        whereArgs: [key],
        limit: 1,
      );
      return rows.isEmpty ? null : jsonDecode(rows.first['value']! as String);
    } catch (_) {
      await delete(key);
      return null;
    }
  }

  Future<void> delete(String key) async =>
      (await _db).delete('records', where: 'cache_key = ?', whereArgs: [key]);

  Future<void> cacheModules(List<LearningModule> modules) =>
      writeJson('modules', modules.map((e) => e.toJson()).toList());
  Future<List<LearningModule>> cachedModules() async {
    final json = await readJson('modules');
    return json is List
        ? json
              .whereType<Map>()
              .map((e) => LearningModule.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : const [];
  }

  Future<void> cacheLesson(Lesson lesson) =>
      writeJson('lesson:${lesson.id}', lesson.toJson());
  Future<Lesson?> cachedLesson(String id) async {
    final json = await readJson('lesson:$id');
    return json is Map
        ? Lesson.fromJson(Map<String, dynamic>.from(json))
        : null;
  }

  Future<void> cacheChildren(List<Child> children) =>
      writeJson('children', children.map((e) => e.toJson()).toList());
  Future<List<Child>> cachedChildren() async {
    final json = await readJson('children');
    return json is List
        ? json
              .whereType<Map>()
              .map((e) => Child.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : const [];
  }

  Future<void> cacheProgress(String childId, List<Progress> progress) =>
      writeJson('progress:$childId', progress.map((e) => e.toJson()).toList());
  Future<List<Progress>> cachedProgress(String childId) async {
    final json = await readJson('progress:$childId');
    return json is List
        ? json
              .whereType<Map>()
              .map((e) => Progress.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : const [];
  }

  Future<void> queueProgress(String childId, String lessonId, int stars) async {
    await (await _db).insert('pending_progress', {
      'child_id': childId,
      'lesson_id': lessonId,
      'stars': stars.clamp(0, 3),
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<PendingProgress>> pendingProgress() async {
    final rows = await (await _db).query(
      'pending_progress',
      orderBy: 'updated_at ASC',
    );
    return rows
        .map(
          (row) => PendingProgress(
            childId: row['child_id']! as String,
            lessonId: row['lesson_id']! as String,
            stars: row['stars']! as int,
          ),
        )
        .toList();
  }

  Future<void> removePending(String childId, String lessonId) async =>
      (await _db).delete(
        'pending_progress',
        where: 'child_id = ? AND lesson_id = ?',
        whereArgs: [childId, lessonId],
      );

  Future<void> clear() async {
    final db = await _db;
    await db.delete('records');
    await db.delete('pending_progress');
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
