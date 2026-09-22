import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/providers.dart';
import '../domain/models/guardian_encounter.dart';

/// Сценарии встреч хранятся на сервере; локальный кэш не является источником
/// истины, потому что только сервер открывает путь после попытки.
class GuardianEncounterRepository {
  GuardianEncounterRepository({required this.apiClient});

  final ApiClient apiClient;

  Future<GuardianEncounter> getEncounter({
    required String childId,
    required String moduleId,
  }) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      '/children/$childId/guardian-encounters/$moduleId',
    );
    return GuardianEncounter.fromJson(_data(response.data));
  }

  Future<GuardianAttemptResult> submitAttempt({
    required String childId,
    required String moduleId,
    required List<GuardianAttemptAnswer> answers,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/children/$childId/guardian-encounters/$moduleId/attempts',
      data: {'answers': answers.map((answer) => answer.toJson()).toList()},
    );
    return GuardianAttemptResult.fromJson(_data(response.data));
  }

  Map<String, dynamic> _data(Object? raw) {
    if (raw is Map<String, dynamic> && raw['data'] is Map) {
      return Map<String, dynamic>.from(raw['data'] as Map);
    }
    if (raw is Map && raw['data'] is Map) {
      return Map<String, dynamic>.from(raw['data'] as Map);
    }
    throw StateError('Неожиданный формат сценария встречи');
  }
}

final guardianEncounterRepositoryProvider = Provider<GuardianEncounterRepository>(
  (ref) => GuardianEncounterRepository(apiClient: ref.watch(apiClientProvider)),
);
