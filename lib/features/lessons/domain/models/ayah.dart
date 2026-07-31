import 'package:freezed_annotation/freezed_annotation.dart';

part 'ayah.freezed.dart';
part 'ayah.g.dart';

/// Аят суры в контенте урока.
@freezed
class Ayah with _$Ayah {
  /// Создаёт модель аята.
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Ayah({
    required String id,
    required String lessonId,
    required int ayahNumber,
    @Default('') String arabicText,
    @Default('') String transliteration,
    @Default('') String translationRu,
    @Default('') String audioFile,
    @Default(0) int audioStartMs,
    @Default(0) int audioEndMs,
  }) = _Ayah;

  /// Десериализация из JSON API Resource.
  factory Ayah.fromJson(Map<String, dynamic> json) => _$AyahFromJson(json);
}
