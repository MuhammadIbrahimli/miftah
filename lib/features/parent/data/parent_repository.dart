import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/providers.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/connectivity.dart';
import '../../../core/network/providers.dart';
import '../../profiles/domain/models/child.dart';
import '../domain/models/child_usage_session.dart';
import '../domain/models/parent_dashboard.dart';

part 'parent_repository.g.dart';

/// Маркер отсутствующего поля в частичном PATCH настроек.
const Object parentSettingNotProvided = Object();

/// Data-репозиторий родительской панели и учёта времени.
class ParentRepository {
  ParentRepository({required this.apiClient, this.database, this.connectivity});

  static const _dashboardCacheKey = 'parent:dashboard';
  static const _settingsCacheKey = 'parent:settings';
  static const _allowedTimeLimits = <int>{15, 30, 45, 60};

  final ApiClient apiClient;
  final AppDatabase? database;
  final ConnectivityService? connectivity;

  /// Возвращает dashboard по SWR; без кэша ошибка API пробрасывается.
  Future<ParentDashboard> getDashboard({
    bool forceRefresh = false,
    void Function(ParentDashboard fresh)? onRevalidated,
  }) async {
    if (!forceRefresh) {
      final cached = await _readDashboardCache();
      if (cached != null) {
        unawaited(_revalidateDashboard(onRevalidated));
        return cached;
      }
    }
    return _fetchDashboard();
  }

  /// Возвращает настройки по SWR; без кэша ошибка API пробрасывается.
  Future<ParentSettings> getSettings({
    bool forceRefresh = false,
    void Function(ParentSettings fresh)? onRevalidated,
  }) async {
    if (!forceRefresh) {
      final cached = await _readSettingsCache();
      if (cached != null) {
        unawaited(_revalidateSettings(onRevalidated));
        return cached;
      }
    }
    return _fetchSettings();
  }

  /// Частично обновляет настройки родителя.
  ///
  /// Для очистки времени нужно передать `reminderTime: null`; при полном
  /// отсутствии аргумента поле не попадёт в PATCH.
  Future<ParentSettings> updateSettings({
    bool? remindersEnabled,
    Object? reminderTime = parentSettingNotProvided,
    String? timezone,
  }) async {
    if (!identical(reminderTime, parentSettingNotProvided) &&
        reminderTime is! String?) {
      throw ArgumentError.value(reminderTime, 'reminderTime');
    }

    final body = <String, dynamic>{
      'reminders_enabled': ?remindersEnabled,
      if (!identical(reminderTime, parentSettingNotProvided))
        'reminder_time': reminderTime,
      'timezone': ?timezone,
    };
    if (body.isEmpty) {
      throw ArgumentError('Нужно передать хотя бы одно поле настроек');
    }

    final response = await apiClient.patch<Map<String, dynamic>>(
      '/parent/settings',
      data: body,
    );
    final settings = ParentSettings.fromJson(
      _responseDataMap(response.data, 'parent settings'),
    );
    await _cacheSettingsAndDashboard(settings);
    return settings;
  }

  /// Обновляет дневной лимит ребёнка.
  Future<Child> updateTimeLimit({
    required String childId,
    required int? dailyLimitMinutes,
  }) async {
    if (dailyLimitMinutes != null &&
        !_allowedTimeLimits.contains(dailyLimitMinutes)) {
      throw ArgumentError.value(
        dailyLimitMinutes,
        'dailyLimitMinutes',
        'Допустимы null, 15, 30, 45 или 60',
      );
    }

    final response = await apiClient.patch<Map<String, dynamic>>(
      '/children/$childId/time-limit',
      data: {'daily_limit_minutes': dailyLimitMinutes},
    );
    final child = _parseChild(
      _responseDataMap(response.data, 'child time limit'),
    );
    await _patchDashboardChildCache(child, dailyLimitMinutes);
    return child;
  }

  /// Идемпотентно отправляет одну usage-сессию на сервер.
  Future<ChildUsageSession> upsertUsageSession({
    required String childId,
    required String sessionId,
    required String usageDate,
    required int durationSeconds,
    required DateTime startedAt,
  }) async {
    _validateUsage(usageDate: usageDate, durationSeconds: durationSeconds);
    return _putUsageSession(
      childId: childId,
      sessionId: sessionId,
      usageDate: usageDate,
      durationSeconds: durationSeconds,
      startedAt: startedAt,
    );
  }

  /// Отправляет usage-сессию онлайн либо сохраняет её в Drift офлайн.
  Future<ChildUsageSession> recordUsageSession({
    required String childId,
    required String sessionId,
    required String usageDate,
    required int durationSeconds,
    required DateTime startedAt,
  }) async {
    _validateUsage(usageDate: usageDate, durationSeconds: durationSeconds);
    final online = await connectivity?.isOnline ?? true;
    if (online) {
      try {
        return await _putUsageSession(
          childId: childId,
          sessionId: sessionId,
          usageDate: usageDate,
          durationSeconds: durationSeconds,
          startedAt: startedAt,
        );
      } on DioException catch (error) {
        if (!_isNetworkFailure(error)) rethrow;
      }
    }

    await database?.enqueuePendingUsageSession(
      sessionId: sessionId,
      childId: childId,
      usageDate: usageDate,
      startedAt: startedAt,
      durationSeconds: durationSeconds,
    );
    return ChildUsageSession(
      sessionId: sessionId,
      childId: childId,
      usageDate: usageDate,
      durationSeconds: durationSeconds,
      startedAt: startedAt,
    );
  }

  /// Отправляет очередь; сетевые и временные серверные ошибки её сохраняют.
  Future<void> flushPendingUsageSessions() async {
    final db = database;
    if (db == null || !(await connectivity?.isOnline ?? true)) return;

    final pending = await db.getPendingUsageSessions();
    for (final item in pending) {
      try {
        await _putUsageSession(
          childId: item.childId,
          sessionId: item.sessionId,
          usageDate: item.usageDate,
          durationSeconds: item.durationSeconds,
          startedAt: item.startedAt,
        );
        await db.removePendingUsageSession(item.sessionId);
      } on DioException catch (error) {
        if (_isInvalidUsageResponse(error)) {
          await db.removePendingUsageSession(item.sessionId);
          continue;
        }
        return;
      } on Object {
        // Успешный HTTP с неожиданным телом не должен навечно блокировать FIFO.
        await db.removePendingUsageSession(item.sessionId);
      }
    }
  }

  Future<ParentDashboard> _fetchDashboard() async {
    final response = await apiClient.get<Map<String, dynamic>>(
      '/parent/dashboard',
    );
    final dashboard = ParentDashboard.fromJson(
      _responseDataMap(response.data, 'parent dashboard'),
    );
    await database?.cachePayload(
      _dashboardCacheKey,
      jsonEncode(dashboard.toJson()),
    );
    await database?.cachePayload(
      _settingsCacheKey,
      jsonEncode(dashboard.settings.toJson()),
    );
    return dashboard;
  }

  Future<ParentSettings> _fetchSettings() async {
    final response = await apiClient.get<Map<String, dynamic>>(
      '/parent/settings',
    );
    final settings = ParentSettings.fromJson(
      _responseDataMap(response.data, 'parent settings'),
    );
    await _cacheSettingsAndDashboard(settings);
    return settings;
  }

  Future<void> _revalidateDashboard(
    void Function(ParentDashboard fresh)? callback,
  ) async {
    try {
      callback?.call(await _fetchDashboard());
    } on Object {
      // Фоновая ошибка SWR не заменяет уже показанный кэш.
    }
  }

  Future<void> _revalidateSettings(
    void Function(ParentSettings fresh)? callback,
  ) async {
    try {
      callback?.call(await _fetchSettings());
    } on Object {
      // Фоновая ошибка SWR не заменяет уже показанный кэш.
    }
  }

  Future<ParentDashboard?> _readDashboardCache() async {
    final payload = await database?.getCachedPayload(_dashboardCacheKey);
    if (payload == null) return null;
    try {
      return ParentDashboard.fromJson(_jsonMap(jsonDecode(payload), 'cache'));
    } on Object {
      return null;
    }
  }

  Future<ParentSettings?> _readSettingsCache() async {
    final payload = await database?.getCachedPayload(_settingsCacheKey);
    if (payload == null) return null;
    try {
      return ParentSettings.fromJson(_jsonMap(jsonDecode(payload), 'cache'));
    } on Object {
      return null;
    }
  }

  Future<void> _cacheSettingsAndDashboard(ParentSettings settings) async {
    final db = database;
    if (db == null) return;
    await db.cachePayload(_settingsCacheKey, jsonEncode(settings.toJson()));
    final cachedDashboard = await _readDashboardCache();
    if (cachedDashboard != null) {
      await db.cachePayload(
        _dashboardCacheKey,
        jsonEncode(cachedDashboard.copyWith(settings: settings).toJson()),
      );
    }
  }

  Future<void> _patchDashboardChildCache(
    Child child,
    int? dailyLimitMinutes,
  ) async {
    final db = database;
    if (db == null) return;
    final dashboard = await _readDashboardCache();
    if (dashboard == null) return;

    await db.cachePayload(
      _dashboardCacheKey,
      jsonEncode(
        dashboard
            .copyWith(
              children: [
                for (final item in dashboard.children)
                  if (item.child.id == child.id)
                    item.copyWith(
                      child: child,
                      dailyLimitMinutes: dailyLimitMinutes,
                    )
                  else
                    item,
              ],
            )
            .toJson(),
      ),
    );
  }

  Future<ChildUsageSession> _putUsageSession({
    required String childId,
    required String sessionId,
    required String usageDate,
    required int durationSeconds,
    required DateTime startedAt,
  }) async {
    final response = await apiClient.put<Map<String, dynamic>>(
      '/children/$childId/usage-sessions/$sessionId',
      data: {
        'usage_date': usageDate,
        'duration_seconds': durationSeconds,
        'started_at': startedAt.toIso8601String(),
      },
    );
    final data = _responseDataMap(response.data, 'usage session');
    data.putIfAbsent('session_id', () => sessionId);
    data.putIfAbsent('child_id', () => childId);
    data.putIfAbsent('usage_date', () => usageDate);
    data.putIfAbsent('duration_seconds', () => durationSeconds);
    data.putIfAbsent('started_at', () => startedAt.toIso8601String());
    return ChildUsageSession.fromJson(data);
  }

  Child _parseChild(Map<String, dynamic> data) {
    return DashboardChild.fromJson({
      ...data,
      'daily_limit_minutes': null,
      'module_progress': const <Object>[],
      'today_used_seconds': 0,
      'today_completed_lessons': const <Object>[],
    }).child;
  }

  void _validateUsage({
    required String usageDate,
    required int durationSeconds,
  }) {
    final datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (!datePattern.hasMatch(usageDate) ||
        DateTime.tryParse(usageDate) == null) {
      throw ArgumentError.value(usageDate, 'usageDate', 'Ожидается YYYY-MM-DD');
    }
    if (durationSeconds < 0) {
      throw ArgumentError.value(
        durationSeconds,
        'durationSeconds',
        'Длительность не может быть отрицательной',
      );
    }
  }

  bool _isNetworkFailure(DioException error) {
    return error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.unknown;
  }

  bool _isInvalidUsageResponse(DioException error) {
    final status = error.response?.statusCode;
    return status == 400 || status == 404 || status == 409 || status == 422;
  }

  Map<String, dynamic> _responseDataMap(Object? response, String endpoint) {
    final envelope = _jsonMap(response, endpoint);
    return _jsonMap(envelope['data'], '$endpoint.data');
  }

  Map<String, dynamic> _jsonMap(Object? value, String source) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    throw StateError('Неожиданный формат ответа $source API');
  }
}

@Riverpod(keepAlive: true)
ParentRepository parentRepository(ParentRepositoryRef ref) {
  return ParentRepository(
    apiClient: ref.watch(apiClientProvider),
    database: ref.watch(appDatabaseProvider),
    connectivity: ref.watch(connectivityServiceProvider),
  );
}
