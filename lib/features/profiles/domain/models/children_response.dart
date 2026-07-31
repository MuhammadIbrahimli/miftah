import 'package:freezed_annotation/freezed_annotation.dart';

import 'child.dart';

part 'children_response.freezed.dart';
part 'children_response.g.dart';

/// Ответ GET /children (коллекция ChildResource).
@freezed
class ChildrenResponse with _$ChildrenResponse {
  /// Создаёт обёртку списка профилей детей.
  @JsonSerializable(explicitToJson: true)
  const factory ChildrenResponse({required List<Child> data}) =
      _ChildrenResponse;

  /// Десериализация из JSON API.
  factory ChildrenResponse.fromJson(Map<String, dynamic> json) =>
      _$ChildrenResponseFromJson(json);
}
