import 'package:freezed_annotation/freezed_annotation.dart';

import 'parent.dart';

part 'auth_response.freezed.dart';
part 'auth_response.g.dart';

/// Ответ POST /auth/register и POST /auth/login.
@freezed
class AuthResponse with _$AuthResponse {
  /// Создаёт ответ аутентификации с токеном и профилем родителя.
  @JsonSerializable(explicitToJson: true)
  const factory AuthResponse({required String token, required Parent parent}) =
      _AuthResponse;

  /// Десериализация из JSON API.
  factory AuthResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseFromJson(json);
}
