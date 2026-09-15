import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/error_message_mapper.dart';
import '../domain/models/recitation_check_result.dart';
import '../domain/recitation_exceptions.dart';

/// Клиент `POST /api/v1/recitation/check`.
class RecitationRepository {
  /// Создаёт репозиторий сверки транскрипта с эталоном аята.
  RecitationRepository({required this.apiClient});

  /// HTTP-клиент с Bearer-токеном.
  final ApiClient apiClient;

  /// Отправляет локальную транскрипцию и возвращает подсветку слов.
  Future<RecitationCheckResult> check({
    required String ayahId,
    required String transcribedText,
  }) async {
    try {
      final response = await apiClient.post<Map<String, dynamic>>(
        '/recitation/check',
        data: {'ayah_id': ayahId, 'transcribed_text': transcribedText},
      );
      final root = _asJsonMap(response.data);
      return RecitationCheckResult.fromJson(_asJsonMap(root['data']));
    } on RecitationException {
      rethrow;
    } on DioException catch (error) {
      throw RecitationException(
        RecitationFailureKind.api,
        ErrorMessageMapper.map(error),
      );
    } on Object {
      throw const RecitationException(RecitationFailureKind.api);
    }
  }

  Map<String, dynamic> _asJsonMap(Object? data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw const RecitationException(RecitationFailureKind.api);
  }
}
