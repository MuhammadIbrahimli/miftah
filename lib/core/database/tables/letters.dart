import 'package:drift/drift.dart';

/// Локальная таблица букв — зеркало доменной модели [Letter].
@DataClassName('LetterRow')
class Letters extends Table {
  /// Идентификатор буквы.
  TextColumn get id => text()();

  /// ID урока, к которому относится буква.
  TextColumn get lessonId => text()();

  /// Символ буквы.
  TextColumn get letter => text()();

  /// Русское название.
  TextColumn get nameRu => text()();

  /// Начальная форма.
  TextColumn get formInitial => text()();

  /// Срединная форма.
  TextColumn get formMedial => text()();

  /// Конечная форма.
  TextColumn get formFinal => text()();

  /// Изолированная форма.
  TextColumn get formIsolated => text()();

  /// Путь к аудиофайлу.
  TextColumn get audioFile => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
