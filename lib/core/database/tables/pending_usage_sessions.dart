import 'package:drift/drift.dart';

/// Офлайн-очередь сессий использования приложения ребёнком.
class PendingUsageSessions extends Table {
  /// Стабильный клиентский ID, делающий повторную отправку идемпотентной.
  TextColumn get sessionId => text()();

  /// ID профиля ребёнка.
  TextColumn get childId => text()();

  /// Локальная календарная дата использования в формате YYYY-MM-DD.
  TextColumn get usageDate => text()();

  /// Время начала сессии.
  DateTimeColumn get startedAt => dateTime()();

  /// Максимальная известная длительность сессии.
  IntColumn get durationSeconds => integer()();

  /// Когда запись впервые попала в очередь.
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {sessionId};
}
