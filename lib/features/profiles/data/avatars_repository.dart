import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/providers.dart';
import '../domain/models/profile_avatar.dart';

part 'avatars_repository.g.dart';

/// Репозиторий каталога аватаров.
class AvatarsRepository {
  /// Создаёт репозиторий с HTTP-клиентом.
  AvatarsRepository({required this.apiClient});

  /// HTTP-клиент.
  final ApiClient apiClient;

  /// Возвращает список доступных аватаров.
  Future<List<ProfileAvatar>> getAvatars() async {
    final response = await apiClient.get<Map<String, dynamic>>('/avatars');
    final json = response.data;
    if (json is! Map<String, dynamic>) {
      throw StateError('Неожиданный формат ответа avatars API');
    }
    final data = json['data'];
    if (data is! List) {
      throw StateError('Неожиданный формат data avatars API');
    }
    return [
      for (final item in data)
        if (item is Map<String, dynamic>)
          ProfileAvatar.fromJson(item)
        else if (item is Map)
          ProfileAvatar.fromJson(Map<String, dynamic>.from(item)),
    ];
  }
}

/// Провайдер [AvatarsRepository].
@Riverpod(keepAlive: true)
AvatarsRepository avatarsRepository(AvatarsRepositoryRef ref) {
  return AvatarsRepository(apiClient: ref.watch(apiClientProvider));
}
