import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app_database.dart';

part 'providers.g.dart';

/// Провайдер локальной SQLite-базы (кэш уроков и прогресса).
@Riverpod(keepAlive: true)
AppDatabase appDatabase(AppDatabaseRef ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}
