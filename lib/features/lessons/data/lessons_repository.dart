import 'dart:async';

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/providers.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/providers.dart';
import '../../progress/domain/models/progress.dart';
import '../domain/models/lesson.dart';
import '../domain/models/module.dart';
import '../domain/models/module_summary.dart';
import '../domain/models/modules_response.dart';

part 'lessons_repository.g.dart';

/// Репозиторий уроков: публичный список модулей с approved-уроками.
///
/// Использует stale-while-revalidate: сначала отдаёт локальный кэш Drift,
/// затем в фоне обновляет данные с сервера.
class LessonsRepository {
  /// Создаёт репозиторий с HTTP-клиентом и опциональным локальным кэшем.
  LessonsRepository({required this.apiClient, this.database});

  /// HTTP-клиент для `/lessons`.
  final ApiClient apiClient;

  /// Локальная БД кэша (null — только сеть, удобно для тестов).
  final AppDatabase? database;

  Future<List<Module>>? _inFlightLessons;

  /// Возвращает модули с уроками (кэш → сеть).
  ///
  /// Если кэш есть — сразу эмитит его, затем свежие данные с сервера.
  Stream<List<Module>> watchLessons() async* {
    final cached = await database?.getCachedModules();
    if (cached != null) {
      yield cached;
    }

    try {
      final fresh = await _loadFreshLessons();
      yield fresh;
    } catch (_) {
      if (cached == null) rethrow;
    }
  }

  /// Возвращает модули с уроками (одноразово, с SWR через кэш).
  ///
  /// При наличии кэша возвращает его мгновенно и запускает фоновое
  /// обновление; колбэк [onRevalidated] вызывается со свежими данными.
  Future<List<Module>> getLessons({
    void Function(List<Module> fresh)? onRevalidated,
  }) async {
    final cached = await database?.getCachedModules();

    if (cached != null) {
      unawaited(_revalidateModules(onRevalidated));
      return cached;
    }

    return _loadFreshLessons();
  }

  /// Возвращает модули с агрегированным прогрессом для [childId].
  ///
  /// Контент берётся из `GET /lessons` (модули уже сгруппированы API);
  /// прогресс — из [progress] (`completed / total` по урокам модуля).
  /// [childId] должен соответствовать профилю, для которого собран [progress].
  Future<List<ModuleSummary>> getModules(
    String childId, {
    List<Progress> progress = const [],
    void Function(List<ModuleSummary> fresh)? onRevalidated,
  }) async {
    if (childId.isEmpty) {
      throw ArgumentError.value(childId, 'childId', 'не может быть пустым');
    }

    final modules = await getLessons(
      onRevalidated: onRevalidated == null
          ? null
          : (fresh) =>
                onRevalidated(ModuleSummary.fromModules(fresh, progress)),
    );
    return ModuleSummary.fromModules(modules, progress);
  }

  /// Возвращает урок (кэш → сеть) как поток.
  Stream<Lesson> watchLessonDetail(String lessonId) async* {
    final cached = await database?.getCachedLesson(lessonId);
    if (cached != null) {
      yield cached;
    }

    try {
      final fresh = await _fetchLessonFromApi(lessonId);
      await database?.cacheLesson(fresh);
      yield fresh;
    } catch (_) {
      if (cached == null) rethrow;
    }
  }

  /// Возвращает один approved-урок с полным контентом.
  ///
  /// В [Lesson.content] приходит один из ключей по типу модуля:
  /// `letters` / `ayahs` / `story_chapters` / `dua`.
  /// При наличии кэша — мгновенно из Drift, затем фоновое обновление.
  Future<Lesson> getLessonDetail(
    String lessonId, {
    void Function(Lesson fresh)? onRevalidated,
  }) async {
    final cached = await database?.getCachedLesson(lessonId);

    if (cached != null) {
      unawaited(_revalidateLesson(lessonId, onRevalidated));
      return cached;
    }

    final fresh = await _fetchLessonFromApi(lessonId);
    await database?.cacheLesson(fresh);
    return fresh;
  }

  Future<void> _revalidateModules(
    void Function(List<Module> fresh)? onRevalidated,
  ) async {
    try {
      final fresh = await _loadFreshLessons();
      onRevalidated?.call(fresh);
    } on DioException {
      // Оставляем кэш при сетевой ошибке.
    } catch (_) {
      // Игнорируем фоновые сбои ревалидации.
    }
  }

  Future<void> _revalidateLesson(
    String lessonId,
    void Function(Lesson fresh)? onRevalidated,
  ) async {
    try {
      final fresh = await _fetchLessonFromApi(lessonId);
      await database?.cacheLesson(fresh);
      onRevalidated?.call(fresh);
    } on DioException {
      // Оставляем кэш при сетевой ошибке.
    } catch (_) {
      // Игнорируем фоновые сбои ревалидации.
    }
  }

  Future<List<Module>> _fetchLessonsFromApi() async {
    final response = await apiClient.get<Map<String, dynamic>>('/lessons');
    final parsed = ModulesResponse.fromJson(_asJsonMap(response.data));
    return parsed.data;
  }

  /// Объединяет параллельные обновления каталога в один HTTP-запрос и одну
  /// запись Drift. Это важно, когда modules и lessons providers стартуют рядом.
  Future<List<Module>> _loadFreshLessons() {
    final current = _inFlightLessons;
    if (current != null) {
      return current;
    }

    late final Future<List<Module>> request;
    request =
        (() async {
          final fresh = await _fetchLessonsFromApi();
          await database?.cacheModules(fresh);
          return fresh;
        })().whenComplete(() {
          if (identical(_inFlightLessons, request)) {
            _inFlightLessons = null;
          }
        });
    _inFlightLessons = request;
    return request;
  }

  Future<Lesson> _fetchLessonFromApi(String lessonId) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      '/lessons/$lessonId',
    );
    final root = _asJsonMap(response.data);
    return Lesson.fromJson(_asJsonMap(root['data']));
  }

  Map<String, dynamic> _asJsonMap(Object? data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw StateError('Неожиданный формат ответа lessons API');
  }
}

/// Провайдер [LessonsRepository].
@Riverpod(keepAlive: true)
LessonsRepository lessonsRepository(LessonsRepositoryRef ref) {
  return LessonsRepository(
    apiClient: ref.watch(apiClientProvider),
    database: ref.watch(appDatabaseProvider),
  );
}
