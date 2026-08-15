import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/clock.dart';
import 'package:miftah/core/network/api_client.dart';
import 'package:miftah/features/parent/data/child_screen_time_controller.dart';
import 'package:miftah/features/parent/data/parent_repository.dart';
import 'package:miftah/features/parent/domain/models/child_usage_session.dart';
import 'package:miftah/features/parent/domain/models/parent_dashboard.dart';
import 'package:miftah/features/parent/domain/time_limit.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

void main() {
  test('formatUsedDuration и formatDailyLimit', () {
    expect(formatUsedDuration(12), '12 сек');
    expect(formatUsedDuration(120), '2 мин');
    expect(formatUsedDuration(3660), '1 ч 1 мин');
    expect(formatDailyLimit(null), 'Без лимита');
    expect(formatDailyLimit(30), '30 мин/день');
  });

  test('parseReminderTime принимает HH:MM', () {
    expect(parseReminderTime('19:00'), (19, 0));
    expect(parseReminderTime('7:05'), (7, 5));
    expect(parseReminderTime('25:00'), isNull);
    expect(formatReminderTime(8, 5), '08:05');
  });

  test(
    'ChildScreenTimeController блокирует после лимита и предупреждает за 5 мин',
    () async {
      final clock = FakeClock(DateTime(2026, 8, 12, 10));
      final repository = _RecordingUsageRepository();
      final controller = ChildScreenTimeController(
        childId: 'child-1',
        repository: repository,
        clock: clock,
        tickInterval: const Duration(hours: 1),
        observeLifecycle: false,
        sessionIdFactory: () => 'session-test',
      );
      addTearDown(controller.dispose);

      controller.applyDashboardChild(
        DashboardChild(
          child: Child(
            id: 'child-1',
            parentId: 1,
            name: 'Ахмад',
            age: 7,
            avatarId: 'boy_1',
            createdAt: DateTime.utc(2026, 1, 1),
            updatedAt: DateTime.utc(2026, 1, 1),
          ),
          dailyLimitMinutes: 15,
          moduleProgress: const [],
          todayUsedSeconds: 9 * 60,
        ),
      );
      controller.start();

      expect(controller.snapshot.shouldWarn, isFalse);
      expect(controller.snapshot.isBlocked, isFalse);

      clock.advance(const Duration(minutes: 2));
      await controller.tick();
      expect(controller.snapshot.shouldWarn, isTrue);
      expect(controller.snapshot.isBlocked, isFalse);

      controller.markWarningShown();
      expect(controller.snapshot.shouldWarn, isFalse);

      clock.advance(const Duration(minutes: 5));
      await controller.tick();
      expect(controller.snapshot.isBlocked, isTrue);
      expect(repository.recorded, isNotEmpty);
      expect(repository.recorded.last.durationSeconds, 7 * 60);
    },
  );
}

class _RecordingUsageRepository extends ParentRepository {
  _RecordingUsageRepository()
    : super(apiClient: ApiClient(secureStorage: const FlutterSecureStorage()));

  final recorded = <ChildUsageSession>[];

  @override
  Future<ChildUsageSession> recordUsageSession({
    required String childId,
    required String sessionId,
    required String usageDate,
    required int durationSeconds,
    required DateTime startedAt,
  }) async {
    final session = ChildUsageSession(
      sessionId: sessionId,
      childId: childId,
      usageDate: usageDate,
      durationSeconds: durationSeconds,
      startedAt: startedAt,
    );
    recorded.add(session);
    return session;
  }
}
