import 'package:freezed_annotation/freezed_annotation.dart';

import 'progress.dart';

part 'progress_list_response.freezed.dart';
part 'progress_list_response.g.dart';

/// Ответ GET /children/{childId}/progress.
@freezed
class ProgressListResponse with _$ProgressListResponse {
  /// Создаёт обёртку списка записей прогресса.
  @JsonSerializable(explicitToJson: true)
  const factory ProgressListResponse({required List<Progress> data}) =
      _ProgressListResponse;

  /// Десериализация из JSON API.
  factory ProgressListResponse.fromJson(Map<String, dynamic> json) =>
      _$ProgressListResponseFromJson(json);
}
