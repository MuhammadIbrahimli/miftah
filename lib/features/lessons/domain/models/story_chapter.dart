import 'package:freezed_annotation/freezed_annotation.dart';

import 'story_block.dart';

part 'story_chapter.freezed.dart';
part 'story_chapter.g.dart';

/// Глава истории пророка в контенте урока.
@freezed
class StoryChapter with _$StoryChapter {
  /// Создаёт модель главы истории.
  @JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
  const factory StoryChapter({
    required String id,
    required String lessonId,
    required String title,
    required int order,
    @Default('') String audioFile,
    @Default(<StoryBlock>[]) List<StoryBlock> blocks,
  }) = _StoryChapter;

  /// Десериализация из JSON API Resource.
  factory StoryChapter.fromJson(Map<String, dynamic> json) =>
      _$StoryChapterFromJson(json);
}
