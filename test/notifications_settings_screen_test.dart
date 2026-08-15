import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/parent/data/reminder_scheduler.dart';
import 'package:miftah/features/parent/presentation/notifications_settings_screen.dart';

import 'parent_dashboard_screen_test.dart';

void main() {
  testWidgets(
    'NotificationsSettingsScreen включает напоминание через scheduler',
    (tester) async {
      final scheduler = FakeReminderScheduler();
      await tester.pumpWidget(
        ProviderScope(
          overrides: parentOverrides(scheduler: scheduler),
          child: const MaterialApp(home: NotificationsSettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Уведомления'), findsOneWidget);
      expect(find.text('Ежедневное напоминание'), findsOneWidget);
      expect(find.text('19:00'), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);
    },
  );
}
