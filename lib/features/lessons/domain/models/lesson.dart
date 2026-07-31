import 'package:freezed_annotation/freezed_annotation.dart';

import 'lesson_content.dart';

part 'lesson.freezed.dart';
part 'lesson.g.dart';

/// Урок модуля (LessonResource).
@freezed
class Lesson with _$Lesson {
  /// Создаёт модель урока.
  @JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
  const factory Lesson({
    required String id,
    required String moduleId,
    required String title,
    required int order,
    required String status,
    required LessonContent content,
  }) = _Lesson;

  /// Десериализация из JSON API Resource.
  factory Lesson.fromJson(Map<String, dynamic> json) => _$LessonFromJson(json);
}
