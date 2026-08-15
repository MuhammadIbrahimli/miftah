import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/database/app_database.dart';

void main() {
  test('usage queue хранит max duration для повторного sessionId', () async {
    final database = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(database.close);
    final startedAt = DateTime.utc(2026, 8, 12, 8);

    await database.enqueuePendingUsageSession(
      sessionId: 'session-1',
      childId: 'child-1',
      usageDate: '2026-08-12',
      startedAt: startedAt,
      durationSeconds: 120,
    );
    await database.enqueuePendingUsageSession(
      sessionId: 'session-1',
      childId: 'child-1',
      usageDate: '2026-08-12',
      startedAt: startedAt,
      durationSeconds: 60,
    );

    var pending = await database.getPendingUsageSessions();
    expect(pending, hasLength(1));
    expect(pending.single.durationSeconds, 120);

    await database.enqueuePendingUsageSession(
      sessionId: 'session-1',
      childId: 'child-1',
      usageDate: '2026-08-12',
      startedAt: startedAt,
      durationSeconds: 240,
    );
    pending = await database.getPendingUsageSessions();
    expect(pending.single.durationSeconds, 240);

    await database.removePendingUsageSession('session-1');
    expect(await database.getPendingUsageSessions(), isEmpty);
  });

  test('clearProfileData очищает usage queue и профильный cache', () async {
    final database = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(database.close);

    await database.cachePayload('parent:settings', '{}');
    await database.enqueuePendingUsageSession(
      sessionId: 'session-2',
      childId: 'child-1',
      usageDate: '2026-08-12',
      startedAt: DateTime.utc(2026, 8, 12, 9),
      durationSeconds: 10,
    );

    await database.clearProfileData();

    expect(await database.getCachedPayload('parent:settings'), isNull);
    expect(await database.getPendingUsageSessions(), isEmpty);
  });
}
