import 'package:freezed_annotation/freezed_annotation.dart';

part 'parent.freezed.dart';
part 'parent.g.dart';

/// Профиль родителя из ответа auth (ParentResource).
@freezed
class Parent with _$Parent {
  /// Создаёт модель родителя.
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Parent({
    required int id,
    required String subscriptionStatus,
    required String name,
    required String email,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Parent;

  /// Десериализация из JSON API Resource.
  factory Parent.fromJson(Map<String, dynamic> json) => _$ParentFromJson(json);
}
