import 'package:freezed_annotation/freezed_annotation.dart';

part 'progress_lesson.freezed.dart';
part 'progress_lesson.g.dart';

/// Краткое представление урока, вложенное в ProgressResource.
@freezed
class ProgressLesson with _$ProgressLesson {
  /// Создаёт краткую модель урока для прогресса.
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProgressLesson({
    required String id,
    required String title,
    required String moduleId,
    required int order,
  }) = _ProgressLesson;

  /// Десериализация из JSON API Resource.
  factory ProgressLesson.fromJson(Map<String, dynamic> json) =>
      _$ProgressLessonFromJson(json);
}
