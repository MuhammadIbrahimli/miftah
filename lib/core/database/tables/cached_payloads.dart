import 'package:drift/drift.dart';

/// Небольшие JSON-кэши API, которым нужен stale-while-revalidate.
class CachedPayloads extends Table {
  /// Стабильный ключ (`children`, `badges:<childId>`).
  TextColumn get cacheKey => text()();

  /// JSON-массив моделей.
  TextColumn get payloadJson => text()();

  /// Время последнего успешного обновления.
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {cacheKey};
}
