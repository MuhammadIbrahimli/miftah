import 'package:freezed_annotation/freezed_annotation.dart';

import 'progress_lesson.dart';

part 'progress.freezed.dart';
part 'progress.g.dart';

/// Запись прогресса ребёнка по уроку (ProgressResource).
@freezed
class Progress with _$Progress {
  /// Создаёт модель прогресса.
  @JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
  const factory Progress({
    required String id,
    required String childId,
    required String lessonId,
    required bool completed,
    required int stars,
    DateTime? completedAt,
    required ProgressLesson lesson,
    required DateTime updatedAt,
  }) = _Progress;

  /// Десериализация из JSON API Resource.
  factory Progress.fromJson(Map<String, dynamic> json) =>
      _$ProgressFromJson(json);
}
