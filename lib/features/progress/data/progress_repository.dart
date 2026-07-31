import 'dart:async';

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/providers.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/connectivity.dart';
import '../../../core/network/providers.dart';
import '../../achievements/domain/models/badge.dart';
import '../domain/models/progress.dart';
import '../domain/models/progress_lesson.dart';
import '../domain/models/progress_list_response.dart';
import '../domain/models/save_progress_result.dart';

part 'progress_repository.g.dart';

/// Репозиторий прогресса ребёнка по урокам.
///
/// Офлайн-сохранения складываются в очередь Drift и отправляются при
/// восстановлении соединения ([flushPendingProgress]).
class ProgressRepository {
  /// Создаёт репозиторий с HTTP-клиентом и опциональным кэшем/сетью.
  ProgressRepository({
    required this.apiClient,
    this.database,
    this.connectivity,
  });

  /// HTTP-клиент для `/children/{id}/progress`.
  final ApiClient apiClient;

  /// Локальная БД кэша и очереди (null — только сеть).
  final AppDatabase? database;

  /// Сервис проверки соединения (null — считаем, что онлайн).
  final ConnectivityService? connectivity;

  /// Возвращает список записей прогресса ребёнка (кэш → сеть).
  Future<List<Progress>> getProgress(
    String childId, {
    void Function(List<Progress> fresh)? onRevalidated,
  }) async {
    final cached = await database?.getCachedProgress(childId);
    final hasCache = cached != null && cached.isNotEmpty;

    if (hasCache) {
      unawaited(_revalidateProgress(childId, onRevalidated));
      return cached;
    }

    final fresh = await _fetchProgressFromApi(childId);
    await database?.cacheProgressList(childId, fresh);
    return fresh;
  }

  /// Сохраняет прогресс: онлайн — на сервер; офлайн — в очередь Drift.
  ///
  /// `POST /children/{childId}/progress` с телом
  /// `{ lesson_id, stars }` — при `stars > 0` бэкенд помечает урок
  /// завершённым. В ответе могут прийти [SaveProgressResult.newlyAwardedBadges].
  Future<SaveProgressResult> saveProgress({
    required String childId,
    required String lessonId,
    required int stars,
  }) async {
    final online = await connectivity?.isOnline ?? true;

    if (online) {
      try {
        final saved = await _postProgress(
          childId: childId,
          lessonId: lessonId,
          stars: stars,
        );
        await database?.upsertProgress(saved.progress);
        return saved;
      } on DioException catch (e) {
        if (!_isNetworkFailure(e)) rethrow;
        return _enqueueOffline(
          childId: childId,
          lessonId: lessonId,
          stars: stars,
        );
      }
    }

    return _enqueueOffline(childId: childId, lessonId: lessonId, stars: stars);
  }

  /// Отправляет все записи офлайн-очереди на сервер.
  Future<void> flushPendingProgress() async {
    final db = database;
    if (db == null) return;

    final online = await connectivity?.isOnline ?? true;
    if (!online) return;

    final pending = await db.getPendingProgress();
    for (final item in pending) {
      try {
        final saved = await _postProgress(
          childId: item.childId,
          lessonId: item.lessonId,
          stars: item.stars,
        );
        await db.upsertProgress(saved.progress);
        await db.removePendingProgress(item.id);
      } on DioException catch (e) {
        if (_isNetworkFailure(e)) return;
        // Некорректные данные — убираем из очереди, чтобы не блокировать.
        await db.removePendingProgress(item.id);
      } catch (_) {
        await db.removePendingProgress(item.id);
      }
    }
  }

  Future<void> _revalidateProgress(
    String childId,
    void Function(List<Progress> fresh)? onRevalidated,
  ) async {
    try {
      final fresh = await _fetchProgressFromApi(childId);
      await database?.cacheProgressList(childId, fresh);
      onRevalidated?.call(fresh);
    } on DioException {
      // Оставляем кэш.
    } catch (_) {}
  }

  Future<List<Progress>> _fetchProgressFromApi(String childId) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      '/children/$childId/progress',
    );
    final parsed = ProgressListResponse.fromJson(_asJsonMap(response.data));
    return parsed.data;
  }

  Future<SaveProgressResult> _postProgress({
    required String childId,
    required String lessonId,
    required int stars,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/children/$childId/progress',
      data: {'lesson_id': lessonId, 'stars': stars},
    );

    final json = _asJsonMap(response.data);
    final data = json['data'];
    final Progress progress;
    if (data is Map<String, dynamic>) {
      progress = Progress.fromJson(data);
    } else if (data is Map) {
      progress = Progress.fromJson(Map<String, dynamic>.from(data));
    } else {
      throw StateError('Неожиданный формат ответа save progress API');
    }

    return SaveProgressResult(
      progress: progress,
      newlyAwardedBadges: _parseNewlyAwardedBadges(
        json['newly_awarded_badges'],
      ),
    );
  }

  List<Badge> _parseNewlyAwardedBadges(Object? raw) {
    if (raw is! List) {
      return const [];
    }
    return [
      for (final item in raw)
        if (item is Map<String, dynamic>)
          Badge.fromJson(item)
        else if (item is Map)
          Badge.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  Future<SaveProgressResult> _enqueueOffline({
    required String childId,
    required String lessonId,
    required int stars,
  }) async {
    final now = DateTime.now().toUtc();
    final optimistic = Progress(
      id: 'local-$childId-$lessonId-${now.microsecondsSinceEpoch}',
      childId: childId,
      lessonId: lessonId,
      completed: stars > 0,
      stars: stars,
      completedAt: stars > 0 ? now : null,
      lesson: ProgressLesson(id: lessonId, title: '', moduleId: '', order: 0),
      updatedAt: now,
    );

    await database?.enqueuePendingProgress(
      childId: childId,
      lessonId: lessonId,
      stars: stars,
    );
    await database?.upsertProgress(optimistic);
    return SaveProgressResult(progress: optimistic);
  }

  bool _isNetworkFailure(DioException e) {
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.unknown;
  }

  Map<String, dynamic> _asJsonMap(Object? data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw StateError('Неожиданный формат ответа progress API');
  }
}

/// Провайдер [ProgressRepository].
@Riverpod(keepAlive: true)
ProgressRepository progressRepository(ProgressRepositoryRef ref) {
  return ProgressRepository(
    apiClient: ref.watch(apiClientProvider),
    database: ref.watch(appDatabaseProvider),
    connectivity: ref.watch(connectivityServiceProvider),
  );
}
