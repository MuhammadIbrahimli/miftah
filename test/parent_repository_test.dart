import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/database/app_database.dart';
import 'package:miftah/core/network/api_client.dart';
import 'package:miftah/features/parent/data/parent_repository.dart';

void main() {
  test(
    'ParentRepository соблюдает paths, PATCH/PUT body и обновляет cache',
    () async {
      final recorder = _RecordingApi();
      final dio = Dio()..interceptors.add(recorder);
      final apiClient = ApiClient(
        secureStorage: const FlutterSecureStorage(),
        dio: dio,
      )..cacheAuthToken('test-token');
      final database = AppDatabase.forExecutor(NativeDatabase.memory());
      addTearDown(database.close);
      addTearDown(dio.close);
      final repository = ParentRepository(
        apiClient: apiClient,
        database: database,
      );

      final dashboard = await repository.getDashboard();
      expect(dashboard.parent.id, 7);
      expect(recorder.requests.first.method, 'GET');
      expect(recorder.requests.first.path, '/parent/dashboard');

      await repository.getSettings(forceRefresh: true);
      expect(
        recorder.requests.any(
          (request) =>
              request.method == 'GET' && request.path == '/parent/settings',
        ),
        isTrue,
      );

      await repository.updateSettings(reminderTime: null, timezone: 'UTC');
      final settingsPatch = recorder.requests.singleWhere(
        (request) => request.method == 'PATCH',
      );
      expect(settingsPatch.path, '/parent/settings');
      expect(settingsPatch.data, {'reminder_time': null, 'timezone': 'UTC'});

      await repository.updateTimeLimit(
        childId: 'child-1',
        dailyLimitMinutes: 45,
      );
      final limitPatch = recorder.requests.singleWhere(
        (request) => request.path.endsWith('/time-limit'),
      );
      expect(limitPatch.method, 'PATCH');
      expect(limitPatch.path, '/children/child-1/time-limit');
      expect(limitPatch.data, {'daily_limit_minutes': 45});

      final startedAt = DateTime.utc(2026, 8, 12, 8, 30);
      await repository.upsertUsageSession(
        childId: 'child-1',
        sessionId: 'session-1',
        usageDate: '2026-08-12',
        durationSeconds: 180,
        startedAt: startedAt,
      );
      final usagePut = recorder.requests.singleWhere(
        (request) => request.method == 'PUT',
      );
      expect(usagePut.path, '/children/child-1/usage-sessions/session-1');
      expect(usagePut.data, {
        'usage_date': '2026-08-12',
        'duration_seconds': 180,
        'started_at': startedAt.toIso8601String(),
      });

      final cachedDashboard =
          jsonDecode((await database.getCachedPayload('parent:dashboard'))!)
              as Map<String, dynamic>;
      expect(
        (cachedDashboard['settings'] as Map<String, dynamic>)['timezone'],
        'UTC',
      );
      expect(
        ((cachedDashboard['children'] as List).single
            as Map<String, dynamic>)['daily_limit_minutes'],
        45,
      );
    },
  );
}

class _RecordingApi extends Interceptor {
  final List<RequestOptions> requests = [];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    requests.add(options);
    final Object data;
    switch ((options.method, options.path)) {
      case ('GET', '/parent/dashboard'):
        data = _dashboardData();
      case ('GET', '/parent/settings'):
        data = _settingsData();
      case ('PATCH', '/parent/settings'):
        data = {
          ..._settingsData(),
          ...Map<String, dynamic>.from(options.data as Map),
        };
      case ('PATCH', '/children/child-1/time-limit'):
        data = _childData();
      case ('PUT', '/children/child-1/usage-sessions/session-1'):
        data = {
          'session_id': 'session-1',
          'child_id': 'child-1',
          ...Map<String, dynamic>.from(options.data as Map),
          'created_at': '2026-08-12T08:30:00Z',
          'updated_at': '2026-08-12T08:33:00Z',
        };
      default:
        handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response(requestOptions: options, statusCode: 404),
          ),
        );
        return;
    }

    handler.resolve(
      Response<Map<String, dynamic>>(
        requestOptions: options,
        statusCode: 200,
        data: {'data': data},
      ),
    );
  }
}

Map<String, dynamic> _settingsData() => {
  'reminders_enabled': true,
  'reminder_time': '19:30',
  'timezone': 'Europe/Moscow',
};

Map<String, dynamic> _childData() => {
  'id': 'child-1',
  'parent_id': 7,
  'name': 'Ребёнок',
  'age': 8,
  'avatar_id': 'boy_1',
  'palette_id': 'olive',
  'theme_id': 'book',
  'avatar_frame_id': 'plain',
  'has_pin': false,
  'current_streak': 2,
  'longest_streak': 3,
  'last_activity_date': null,
  'total_points': 10,
  'created_at': '2026-08-01T10:00:00Z',
  'updated_at': '2026-08-12T10:00:00Z',
};

Map<String, dynamic> _dashboardData() => {
  'parent': {
    'id': 7,
    'subscription_status': 'active',
    'name': 'Родитель',
    'email': 'parent@example.test',
    'created_at': '2026-08-01T10:00:00Z',
    'updated_at': '2026-08-12T10:00:00Z',
  },
  'settings': _settingsData(),
  'children': [
    {
      ..._childData(),
      'daily_limit_minutes': 30,
      'module_progress': const <Object>[],
      'today_used_seconds': 120,
    },
  ],
};
