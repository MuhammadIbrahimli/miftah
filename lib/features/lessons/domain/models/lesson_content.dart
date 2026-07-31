import 'package:freezed_annotation/freezed_annotation.dart';

import 'ayah.dart';
import 'dua.dart';
import 'letter.dart';
import 'quiz_question.dart';
import 'story_scene.dart';

part 'lesson_content.freezed.dart';
part 'lesson_content.g.dart';

/// Контент урока: один из ключей по типу модуля
/// (`letters` / `ayahs` / `story_scenes` / `dua`) плюс опциональные
/// `quiz_questions`.
@freezed
class LessonContent with _$LessonContent {
  /// Создаёт контейнер контента урока.
  @JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
  const factory LessonContent({
    List<Letter>? letters,
    List<Ayah>? ayahs,
    List<StoryScene>? storyScenes,
    List<Dua>? dua,
    List<QuizQuestion>? quizQuestions,
  }) = _LessonContent;

  /// Десериализация из JSON API Resource.
  factory LessonContent.fromJson(Map<String, dynamic> json) =>
      _$LessonContentFromJson(json);
}
