import 'package:freezed_annotation/freezed_annotation.dart';

part 'letter.freezed.dart';
part 'letter.g.dart';

/// Буква арабского алфавита в контенте урока.
@freezed
class Letter with _$Letter {
  /// Создаёт модель буквы.
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Letter({
    required String id,
    required String lessonId,
    required String letter,
    required String nameRu,
    required String formInitial,
    required String formMedial,
    required String formFinal,
    required String formIsolated,
    @Default('') String audioFile,
  }) = _Letter;

  /// Десериализация из JSON API Resource.
  factory Letter.fromJson(Map<String, dynamic> json) => _$LetterFromJson(json);
}
