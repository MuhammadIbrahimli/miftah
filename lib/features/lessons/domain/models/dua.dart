import 'package:freezed_annotation/freezed_annotation.dart';

part 'dua.freezed.dart';
part 'dua.g.dart';

/// Азкар (дуа или зикр) в контенте урока.
@freezed
class Dua with _$Dua {
  /// Создаёт модель азкара.
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Dua({
    required String id,
    required String lessonId,
    required String title,
    @Default('') String arabicText,
    @Default('') String transliteration,
    @Default('') String translationRu,
    @Default('') String audioFile,
  }) = _Dua;

  /// Десериализация из JSON API Resource.
  factory Dua.fromJson(Map<String, dynamic> json) => _$DuaFromJson(json);
}
