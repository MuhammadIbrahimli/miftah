import 'package:drift/drift.dart';

/// Кэш модуля для stale-while-revalidate списка уроков.
class CachedModules extends Table {
  /// Идентификатор модуля.
  TextColumn get id => text()();

  /// Название модуля.
  TextColumn get title => text()();

  /// Порядок отображения.
  IntColumn get order => integer()();

  /// Возрастная группа.
  TextColumn get ageGroup => text()();

  /// Когда модуль был закэширован.
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
