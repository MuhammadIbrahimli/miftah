import 'package:freezed_annotation/freezed_annotation.dart';

import 'lesson.dart';

part 'module.freezed.dart';
part 'module.g.dart';

/// Образовательный модуль с вложенными уроками (ModuleResource).
@freezed
class Module with _$Module {
  /// Создаёт модель модуля.
  @JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
  const factory Module({
    required String id,
    required String title,
    required int order,
    required String ageGroup,
    required List<Lesson> lessons,
  }) = _Module;

  /// Десериализация из JSON API Resource.
  factory Module.fromJson(Map<String, dynamic> json) => _$ModuleFromJson(json);
}
