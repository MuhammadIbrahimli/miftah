import 'dart:async';
import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/providers.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/providers.dart';
import '../domain/models/child.dart';
import '../domain/models/children_response.dart';

part 'children_repository.g.dart';

/// Репозиторий профилей детей: список / создание / обновление / удаление.
class ChildrenRepository {
  /// Создаёт репозиторий с HTTP-клиентом.
  ChildrenRepository({required this.apiClient, this.database});

  /// HTTP-клиент для `/children`.
  final ApiClient apiClient;

  /// Локальный SWR-кэш профилей.
  final AppDatabase? database;

  /// Принудительно загружает актуальный список профилей.
  Future<List<Child>> getChildren() => _fetchAndCache();

  /// Возвращает профили по stale-while-revalidate.
  Future<List<Child>> watchChildren({
    void Function(List<Child> fresh)? onRevalidated,
  }) async {
    final cached = await _readCache();
    if (cached != null) {
      unawaited(_revalidate(onRevalidated));
      return cached;
    }

    return _fetchAndCache();
  }

  Future<List<Child>> _fetchAndCache() async {
    final response = await apiClient.get<Map<String, dynamic>>('/children');
    final parsed = ChildrenResponse.fromJson(_asJsonMap(response.data));
    await database?.cachePayload(
      'children',
      jsonEncode(parsed.data.map((child) => child.toJson()).toList()),
    );
    return parsed.data;
  }

  Future<List<Child>?> _readCache() async {
    final payload = await database?.getCachedPayload('children');
    if (payload == null) {
      return null;
    }
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! List) {
        return null;
      }
      return [
        for (final item in decoded)
          if (item is Map) Child.fromJson(Map<String, dynamic>.from(item)),
      ];
    } on Object {
      return null;
    }
  }

  Future<void> _revalidate(
    void Function(List<Child> fresh)? onRevalidated,
  ) async {
    try {
      final fresh = await _fetchAndCache();
      onRevalidated?.call(fresh);
    } on Object {
      // При фоновой ошибке остаётся ранее показанный кэш.
    }
  }

  /// Создаёт профиль ребёнка.
  Future<Child> createChild({
    required String name,
    required int age,
    String? avatarId,
    int? avatarColor,
  }) async {
    final resolvedAvatarId = avatarId ?? avatarColor?.toString() ?? 'boy_1';

    final response = await apiClient.post<Map<String, dynamic>>(
      '/children',
      data: {'name': name, 'age': age, 'avatar_id': resolvedAvatarId},
    );

    return _parseChildData(response.data);
  }

  /// Обновляет профиль ребёнка по [id] (родительский edit: имя / возраст / аватар).
  Future<Child> updateChild({
    required String id,
    required String name,
    required int age,
    String? avatarId,
  }) async {
    final response = await apiClient.put<Map<String, dynamic>>(
      '/children/$id',
      data: {'name': name, 'age': age, 'avatar_id': ?avatarId},
    );

    return _parseChildData(response.data);
  }

  /// Частично обновляет стиль профиля (и опционально аватар) — детский «Мой стиль».
  ///
  /// Шлёт только переданные поля; [name]/[age] не трогает.
  Future<Child> updateChildStyle({
    required String id,
    String? paletteId,
    String? themeId,
    String? avatarFrameId,
    String? avatarId,
  }) async {
    final data = <String, dynamic>{
      'palette_id': ?paletteId,
      'theme_id': ?themeId,
      'avatar_frame_id': ?avatarFrameId,
      'avatar_id': ?avatarId,
    };

    if (data.isEmpty) {
      throw ArgumentError(
        'updateChildStyle: нужно передать хотя бы одно поле стиля',
      );
    }

    final response = await apiClient.put<Map<String, dynamic>>(
      '/children/$id',
      data: data,
    );

    return _parseChildData(response.data);
  }

  /// Удаляет профиль ребёнка по [id].
  Future<void> deleteChild(String id) async {
    await apiClient.delete<Map<String, dynamic>>('/children/$id');
  }

  Child _parseChildData(Object? responseData) {
    final json = _asJsonMap(responseData);
    final data = json['data'];
    if (data is Map<String, dynamic>) {
      return Child.fromJson(data);
    }
    if (data is Map) {
      return Child.fromJson(Map<String, dynamic>.from(data));
    }
    throw StateError('Неожиданный формат ответа child API');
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
  return ChildrenRepository(
    apiClient: ref.watch(apiClientProvider),
    database: ref.watch(appDatabaseProvider),
  );
}
