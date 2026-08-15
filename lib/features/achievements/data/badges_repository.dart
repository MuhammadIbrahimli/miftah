import 'dart:async';
import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/providers.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/providers.dart';
import '../domain/models/badge.dart';
import '../domain/models/badges_response.dart';

part 'badges_repository.g.dart';

/// Репозиторий достижений (бейджей) ребёнка.
class BadgesRepository {
  /// Создаёт репозиторий с HTTP-клиентом.
  BadgesRepository({required this.apiClient, this.database});

  /// HTTP-клиент для `/children/{id}/badges`.
  final ApiClient apiClient;

  /// Локальный SWR-кэш бейджей.
  final AppDatabase? database;

  /// Принудительно загружает актуальные бейджи профиля.
  Future<List<Badge>> getBadges(String childId) => _fetchAndCache(childId);

  /// Возвращает бейджи по stale-while-revalidate.
  Future<List<Badge>> watchBadges(
    String childId, {
    void Function(List<Badge> fresh)? onRevalidated,
  }) async {
    final cached = await _readCache(childId);
    if (cached != null) {
      unawaited(_revalidate(childId, onRevalidated));
      return cached;
    }
    return _fetchAndCache(childId);
  }

  Future<List<Badge>> _fetchAndCache(String childId) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      '/children/$childId/badges',
    );
    final parsed = BadgesResponse.fromJson(_asJsonMap(response.data));
    await database?.cachePayload(
      'badges:$childId',
      jsonEncode(parsed.data.map((badge) => badge.toJson()).toList()),
    );
    return parsed.data;
  }

  Future<List<Badge>?> _readCache(String childId) async {
    final payload = await database?.getCachedPayload('badges:$childId');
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
          if (item is Map) Badge.fromJson(Map<String, dynamic>.from(item)),
      ];
    } on Object {
      return null;
    }
  }

  Future<void> _revalidate(
    String childId,
    void Function(List<Badge> fresh)? onRevalidated,
  ) async {
    try {
      final fresh = await _fetchAndCache(childId);
      onRevalidated?.call(fresh);
    } on Object {
      // При фоновой ошибке остаётся ранее показанный кэш.
    }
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
  return BadgesRepository(
    apiClient: ref.watch(apiClientProvider),
    database: ref.watch(appDatabaseProvider),
  );
}
