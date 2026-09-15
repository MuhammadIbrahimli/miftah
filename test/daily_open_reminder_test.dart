import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/notifications/daily_open_reminder.dart';

void main() {
  group('nextDailyOpenReminderAt', () {
    test('если сегодня уже заходили до времени напоминания — завтра', () {
      final now = DateTime(2026, 8, 18, 9, 0);
      expect(
        nextDailyOpenReminderAt(now: now, openedToday: true),
        DateTime(2026, 8, 19, 10),
      );
    });

    test('если сегодня уже заходили после времени напоминания — завтра', () {
      final now = DateTime(2026, 8, 18, 15, 30);
      expect(
        nextDailyOpenReminderAt(now: now, openedToday: true),
        DateTime(2026, 8, 19, 10),
      );
    });

    test('если сегодня не заходили и время ещё не прошло — сегодня', () {
      final now = DateTime(2026, 8, 18, 9, 0);
      expect(
        nextDailyOpenReminderAt(now: now, openedToday: false),
        DateTime(2026, 8, 18, 10),
      );
    });

    test('если сегодня не заходили и время уже прошло — завтра', () {
      final now = DateTime(2026, 8, 18, 11, 0);
      expect(
        nextDailyOpenReminderAt(now: now, openedToday: false),
        DateTime(2026, 8, 19, 10),
      );
    });
  });

  group('FakeDailyOpenReminderScheduler', () {
    test('заход сегодня всегда переносит уведомление на завтра', () async {
      final scheduler = FakeDailyOpenReminderScheduler();
      final now = DateTime(2026, 8, 18, 9, 15);

      await scheduler.onAppOpened(now: now);

      expect(scheduler.openedCount, 1);
      expect(scheduler.lastScheduledAt, DateTime(2026, 8, 19, 10));
    });
  });

  testWidgets('DailyOpenReminderBinder отмечает заход при старте', (
    tester,
  ) async {
    final scheduler = FakeDailyOpenReminderScheduler();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dailyOpenReminderSchedulerProvider.overrideWithValue(scheduler),
        ],
        child: const DailyOpenReminderBinder(child: SizedBox()),
      ),
    );
    await tester.pump();

    expect(scheduler.openedCount, 1);
  });
}
