import 'package:freezed_annotation/freezed_annotation.dart';

part 'story_block.freezed.dart';
part 'story_block.g.dart';

/// Тип блока главы истории.
enum StoryBlockType {
  /// Текстовый абзац.
  @JsonValue('text')
  text,

  /// Иллюстрация PNG.
  @JsonValue('image')
  image,
}

/// Выравнивание картинки в блоке.
enum StoryImagePosition {
  /// Слева.
  @JsonValue('left')
  left,

  /// Справа.
  @JsonValue('right')
  right,

  /// По центру.
  @JsonValue('center')
  center,
}

/// Блок контента внутри главы истории.
@freezed
class StoryBlock with _$StoryBlock {
  /// Создаёт блок главы.
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory StoryBlock({
    required String id,
    required String chapterId,
    required int order,
    required StoryBlockType blockType,
    String? textContent,
    @Default('') String imageRef,
    StoryImagePosition? imagePosition,
  }) = _StoryBlock;

  /// Десериализация из JSON API Resource.
  factory StoryBlock.fromJson(Map<String, dynamic> json) =>
      _$StoryBlockFromJson(json);
}
