import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/providers.dart';
import '../domain/models/badge.dart';
import '../domain/models/badges_response.dart';

part 'badges_repository.g.dart';

/// Репозиторий достижений (бейджей) ребёнка.
class BadgesRepository {
  /// Создаёт репозиторий с HTTP-клиентом.
  BadgesRepository({required this.apiClient});

  /// HTTP-клиент для `/children/{id}/badges`.
  final ApiClient apiClient;

  /// Возвращает все бейджи с флагом [Badge.earned] для профиля [childId].
  Future<List<Badge>> getBadges(String childId) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      '/children/$childId/badges',
    );
    final parsed = BadgesResponse.fromJson(_asJsonMap(response.data));
    return parsed.data;
  }

  Map<String, dynamic> _asJsonMap(Object? data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw StateError('Неожиданный формат ответа badges API');
  }
}

/// Провайдер [BadgesRepository].
@Riverpod(keepAlive: true)
BadgesRepository badgesRepository(BadgesRepositoryRef ref) {
  return BadgesRepository(apiClient: ref.watch(apiClientProvider));
}
