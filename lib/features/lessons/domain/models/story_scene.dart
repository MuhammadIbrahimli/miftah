import 'package:freezed_annotation/freezed_annotation.dart';

part 'story_scene.freezed.dart';
part 'story_scene.g.dart';

/// Сцена истории пророка в контенте урока.
@freezed
class StoryScene with _$StoryScene {
  /// Создаёт модель сцены истории.
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory StoryScene({
    required String id,
    required String lessonId,
    required int sceneOrder,
    required String textRu,
    @Default('') String illustrationRef,
    @Default('') String audioFile,
  }) = _StoryScene;

  /// Десериализация из JSON API Resource.
  factory StoryScene.fromJson(Map<String, dynamic> json) =>
      _$StorySceneFromJson(json);
}
