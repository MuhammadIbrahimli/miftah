import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/env.dart';
import '../../../core/dev/agent_debug_log.dart';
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
    // #region agent log
    agentDebugLog(
      location: 'avatars_repository.dart:getAvatars:start',
      message: 'avatars fetch start',
      hypothesisId: 'A',
      data: {
        'apiBaseUrl': Env.apiBaseUrl,
        'overrideEmpty': Env.apiBaseUrlOverride.trim().isEmpty,
        'kReleaseMode': kReleaseMode,
        'dioBaseUrl': apiClient.dio.options.baseUrl,
      },
    );
    // #endregion
    try {
      final response = await apiClient.get<Map<String, dynamic>>('/avatars');
      // #region agent log
      agentDebugLog(
        location: 'avatars_repository.dart:getAvatars:response',
        message: 'avatars fetch response',
        hypothesisId: 'C',
        data: {
          'status': response.statusCode,
          'dataType': '${response.data.runtimeType}',
          'isMapStringDynamic': response.data is Map<String, dynamic>,
          'isMap': response.data is Map,
        },
      );
      // #endregion
      final json = response.data;
      if (json is! Map<String, dynamic>) {
        // #region agent log
        agentDebugLog(
          location: 'avatars_repository.dart:getAvatars:badJson',
          message: 'top-level json is not Map<String,dynamic>',
          hypothesisId: 'C',
          data: {'dataType': '${json.runtimeType}'},
        );
        // #endregion
        throw StateError('Неожиданный формат ответа avatars API');
      }
      final data = json['data'];
      if (data is! List) {
        // #region agent log
        agentDebugLog(
          location: 'avatars_repository.dart:getAvatars:badData',
          message: 'data field is not List',
          hypothesisId: 'D',
          data: {'dataType': '${data.runtimeType}'},
        );
        // #endregion
        throw StateError('Неожиданный формат data avatars API');
      }
      return [
        for (final item in data)
          if (item is Map<String, dynamic>)
            ProfileAvatar.fromJson(item)
          else if (item is Map)
            ProfileAvatar.fromJson(Map<String, dynamic>.from(item)),
      ];
    } catch (e) {
      // #region agent log
      final dio = e is DioException ? e : null;
      agentDebugLog(
        location: 'avatars_repository.dart:getAvatars:error',
        message: 'avatars fetch failed',
        hypothesisId: 'B',
        data: {
          'errorType': '${e.runtimeType}',
          'error': e.toString(),
          'dioType': dio?.type.toString(),
          'status': dio?.response?.statusCode,
          'uri': dio?.requestOptions.uri.toString(),
          'dioError': dio?.error?.toString(),
        },
      );
      // #endregion
      rethrow;
    }
  }
}

/// Провайдер [AvatarsRepository].
@Riverpod(keepAlive: true)
AvatarsRepository avatarsRepository(AvatarsRepositoryRef ref) {
  return AvatarsRepository(apiClient: ref.watch(apiClientProvider));
}
