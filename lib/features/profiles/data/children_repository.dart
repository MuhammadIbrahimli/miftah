import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/providers.dart';
import '../domain/models/child.dart';
import '../domain/models/children_response.dart';

part 'children_repository.g.dart';

/// Репозиторий профилей детей: список / создание / обновление / удаление.
class ChildrenRepository {
  /// Создаёт репозиторий с HTTP-клиентом.
  ChildrenRepository({required this.apiClient});

  /// HTTP-клиент для `/children`.
  final ApiClient apiClient;

  /// Возвращает список профилей детей текущего родителя.
  Future<List<Child>> getChildren() async {
    final response = await apiClient.get<Map<String, dynamic>>('/children');
    final parsed = ChildrenResponse.fromJson(_asJsonMap(response.data));
    return parsed.data;
  }

  /// Создаёт профиль ребёнка.
  Future<Child> createChild({
    required String name,
    required String ageGroup,
    String? avatarId,
    int? avatarColor,
  }) async {
    final resolvedAvatarId = avatarId ?? avatarColor?.toString() ?? 'boy_1';

    final response = await apiClient.post<Map<String, dynamic>>(
      '/children',
      data: {
        'name': name,
        'age_group': ageGroup,
        'avatar_id': resolvedAvatarId,
      },
    );

    final json = _asJsonMap(response.data);
    final data = json['data'];
    if (data is Map<String, dynamic>) {
      return Child.fromJson(data);
    }
    if (data is Map) {
      return Child.fromJson(Map<String, dynamic>.from(data));
    }
    throw StateError('Неожиданный формат ответа create child API');
  }

  /// Обновляет профиль ребёнка по [id].
  Future<Child> updateChild({
    required String id,
    required String name,
    required String ageGroup,
    String? avatarId,
  }) async {
    final response = await apiClient.put<Map<String, dynamic>>(
      '/children/$id',
      data: {
        'name': name,
        'age_group': ageGroup,
        if (avatarId != null) 'avatar_id': avatarId,
      },
    );

    final json = _asJsonMap(response.data);
    final data = json['data'];
    if (data is Map<String, dynamic>) {
      return Child.fromJson(data);
    }
    if (data is Map) {
      return Child.fromJson(Map<String, dynamic>.from(data));
    }
    throw StateError('Неожиданный формат ответа update child API');
  }

  /// Удаляет профиль ребёнка по [id].
  Future<void> deleteChild(String id) async {
    await apiClient.delete<Map<String, dynamic>>('/children/$id');
  }

  Map<String, dynamic> _asJsonMap(Object? data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw StateError('Неожиданный формат ответа children API');
  }
}

/// Провайдер [ChildrenRepository].
@Riverpod(keepAlive: true)
ChildrenRepository childrenRepository(ChildrenRepositoryRef ref) {
  return ChildrenRepository(apiClient: ref.watch(apiClientProvider));
}
