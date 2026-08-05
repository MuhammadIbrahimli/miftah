import 'package:drift/drift.dart';

/// Кэш метаданных и не-letter контента урока.
///
/// Буквы хранятся отдельно в [Letters]; остальные типы контента —
/// в [contentJson] (ayahs / story_chapters / dua).
class CachedLessons extends Table {
  /// Идентификатор урока.
  TextColumn get id => text()();

  /// ID модуля.
  TextColumn get moduleId => text()();

  /// Название урока.
  TextColumn get title => text()();

  /// Порядок в модуле.
  IntColumn get order => integer()();

  /// Статус модерации (`approved` и т.д.).
  TextColumn get status => text()();

  /// JSON контента без letters (`ayahs`, `story_chapters`, `dua`, `quiz_questions`).
  TextColumn get contentJson => text().withDefault(const Constant('{}'))();

  /// Когда урок был закэширован.
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
