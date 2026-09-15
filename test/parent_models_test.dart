import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/parent/domain/models/child_usage_session.dart';
import 'package:miftah/features/parent/domain/models/parent_dashboard.dart';

void main() {
  test('ParentDashboard безопасно парсит числа-строки и nullable поля', () {
    final dashboard = ParentDashboard.fromJson({
      'parent': {
        'id': '7',
        'subscription_status': null,
        'name': 'Родитель',
        'email': 'parent@example.test',
        'created_at': null,
        'updated_at': '2026-08-12T10:00:00Z',
      },
      'settings': {
        'reminders_enabled': 1,
        'reminder_time': null,
        'timezone': 'Europe/Moscow',
      },
      'children': [
        {
          'id': 42,
          'parent_id': '7',
          'name': 'Ребёнок',
          'age': '8',
          'avatar_id': 3,
          'has_pin': 'false',
          'created_at': '2026-08-01T10:00:00Z',
          'updated_at': '2026-08-12T10:00:00Z',
          'daily_limit_minutes': '30',
          'module_progress': [
            {
              'module_id': 5,
              'title': 'Модуль',
              'completed_lessons': '2',
              'total_lessons': 4,
              'progress_percent': '50',
            },
          ],
          'today_used_seconds': '125',
          'today_completed_lessons': [
            {
              'title': 'Буква Ба',
              'module_id': 'alphabet',
            },
          ],
        },
      ],
    });

    expect(dashboard.parent.id, 7);
    expect(dashboard.parent.subscriptionStatus, isNull);
    expect(dashboard.settings.remindersEnabled, isTrue);
    expect(dashboard.children.single.child.id, '42');
    expect(dashboard.children.single.child.parentId, 7);
    expect(dashboard.children.single.dailyLimitMinutes, 30);
    expect(dashboard.children.single.moduleProgress.single.progressPercent, 50);
    expect(dashboard.children.single.todayUsedSeconds, 125);
    expect(
      dashboard.children.single.todayCompletedLessons.single.title,
      'Буква Ба',
    );

    final roundTrip = ParentDashboard.fromJson(dashboard.toJson());
    expect(roundTrip.children.single.child.name, 'Ребёнок');
    expect(roundTrip.settings.reminderTime, isNull);
  });

  test('ChildUsageSession принимает id и числовые строки', () {
    final session = ChildUsageSession.fromJson({
      'id': 1001,
      'child_id': 42,
      'usage_date': '2026-08-12',
      'duration_seconds': '180',
      'started_at': '2026-08-12T08:00:00Z',
      'created_at': null,
      'updated_at': null,
    });

    expect(session.sessionId, '1001');
    expect(session.childId, '42');
    expect(session.durationSeconds, 180);
    expect(session.startedAt.isUtc, isTrue);
  });
}
