import 'package:freezed_annotation/freezed_annotation.dart';

part 'child.freezed.dart';
part 'child.g.dart';

/// Профиль ребёнка (ChildResource).
@freezed
class Child with _$Child {
  /// Создаёт модель профиля ребёнка.
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Child({
    required String id,
    required int parentId,
    required String name,
    required int age,
    required String avatarId,
    @Default('olive') String paletteId,
    @Default('book') String themeId,
    @Default('plain') String avatarFrameId,
    @Default(false) bool hasPin,
    @Default(0) int currentStreak,
    @Default(0) int longestStreak,
    DateTime? lastActivityDate,
    @Default(0) int totalPoints,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Child;

  /// Десериализация из JSON API Resource.
  factory Child.fromJson(Map<String, dynamic> json) => _$ChildFromJson(json);
}
