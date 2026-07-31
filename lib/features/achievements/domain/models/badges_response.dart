import 'package:freezed_annotation/freezed_annotation.dart';

import 'badge.dart';

part 'badges_response.freezed.dart';
part 'badges_response.g.dart';

/// Ответ GET /children/{id}/badges (коллекция BadgeResource).
@freezed
class BadgesResponse with _$BadgesResponse {
  /// Создаёт обёртку списка бейджей.
  @JsonSerializable(explicitToJson: true)
  const factory BadgesResponse({required List<Badge> data}) = _BadgesResponse;

  /// Десериализация из JSON API.
  factory BadgesResponse.fromJson(Map<String, dynamic> json) =>
      _$BadgesResponseFromJson(json);
}
