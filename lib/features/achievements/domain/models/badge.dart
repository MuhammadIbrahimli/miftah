import 'package:freezed_annotation/freezed_annotation.dart';

part 'badge.freezed.dart';
part 'badge.g.dart';

/// Достижение (бейдж) ребёнка из API `BadgeResource`.
@freezed
class Badge with _$Badge {
  /// Создаёт модель бейджа.
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Badge({
    required int id,
    required String code,
    required String title,
    required String description,
    required String iconName,
    @Default(false) bool earned,
    DateTime? earnedAt,
  }) = _Badge;

  /// Десериализация из JSON API Resource.
  factory Badge.fromJson(Map<String, dynamic> json) => _$BadgeFromJson(json);
}
