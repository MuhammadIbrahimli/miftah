import 'package:drift/drift.dart';

/// Локальная таблица прогресса — зеркало доменной модели [Progress].
///
/// Вложенный [ProgressLesson] денормализован в поля `lesson*`.
class ProgressEntries extends Table {
  /// Идентификатор записи прогресса.
  TextColumn get id => text()();

  /// ID профиля ребёнка.
  TextColumn get childId => text()();

  /// ID урока.
  TextColumn get lessonId => text()();

  /// Урок завершён.
  BoolColumn get completed => boolean()();

  /// Число звёзд (0–3).
  IntColumn get stars => integer()();

  /// Когда урок был завершён.
  DateTimeColumn get completedAt => dateTime().nullable()();

  /// Название урока (из вложенного ProgressLesson).
  TextColumn get lessonTitle => text()();

  /// module_id урока.
  TextColumn get lessonModuleId => text()();

  /// Порядок урока в модуле.
  IntColumn get lessonOrder => integer()();

  /// Время последнего обновления на сервере.
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
