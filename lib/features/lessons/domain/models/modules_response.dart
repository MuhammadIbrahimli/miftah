import 'package:freezed_annotation/freezed_annotation.dart';

import 'module.dart';

part 'modules_response.freezed.dart';
part 'modules_response.g.dart';

/// Ответ GET /lessons (коллекция модулей с уроками).
@freezed
class ModulesResponse with _$ModulesResponse {
  /// Создаёт обёртку списка модулей.
  @JsonSerializable(explicitToJson: true)
  const factory ModulesResponse({required List<Module> data}) =
      _ModulesResponse;

  /// Десериализация из JSON API.
  factory ModulesResponse.fromJson(Map<String, dynamic> json) =>
      _$ModulesResponseFromJson(json);
}
