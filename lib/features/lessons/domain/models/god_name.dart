import 'package:freezed_annotation/freezed_annotation.dart';

part 'god_name.freezed.dart';
part 'god_name.g.dart';

/// Имя Бога в контенте урока модуля `god_names`.
@freezed
class GodName with _$GodName {
  /// Создаёт модель имени.
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory GodName({
    required String id,
    required String lessonId,
    required String title,
    @Default(1) int order,
    @Default('') String arabicText,
    @Default('') String transliteration,
    @Default('') String translationRu,
    @Default('') String literalTranslationRu,
    @Default('') String explanationRu,
    @Default('') String audioFile,
    @Default('') String translationAudioFile,
  }) = _GodName;

  /// Десериализация из JSON API Resource.
  factory GodName.fromJson(Map<String, dynamic> json) =>
      _$GodNameFromJson(json);
}
