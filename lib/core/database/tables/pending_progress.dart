import 'package:drift/drift.dart';

/// Очередь прогресса, сохранённого офлайн, для отправки при появлении сети.
class PendingProgressSyncs extends Table {
  /// Автоинкрементный ID записи очереди.
  IntColumn get id => integer().autoIncrement()();

  /// ID профиля ребёнка.
  TextColumn get childId => text()();

  /// ID урока.
  TextColumn get lessonId => text()();

  /// Звёзды для отправки на сервер.
  IntColumn get stars => integer()();

  /// Когда запись попала в очередь.
  DateTimeColumn get createdAt => dateTime()();
}
