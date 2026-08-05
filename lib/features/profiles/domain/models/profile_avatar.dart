import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_avatar.freezed.dart';
part 'profile_avatar.g.dart';

/// Предустановленный аватар из каталога API (`GET /avatars`).
@freezed
class ProfileAvatar with _$ProfileAvatar {
  /// Создаёт модель аватара.
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ProfileAvatar({
    required String id,
    required String label,
    required String gender,
    required String path,
  }) = _ProfileAvatar;

  /// Десериализация из JSON.
  factory ProfileAvatar.fromJson(Map<String, dynamic> json) =>
      _$ProfileAvatarFromJson(json);
}
