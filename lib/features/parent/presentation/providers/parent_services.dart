import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/clock.dart';
import '../../../auth/presentation/providers/auth_state.dart';
import '../../../lessons/presentation/modules_greeting.dart';
import '../../../onboarding/data/child_learning_preferences.dart';
import '../../data/child_screen_time_controller.dart';
import '../../data/parent_repository.dart';
import '../../data/reminder_scheduler.dart';
import '../../domain/models/parent_dashboard.dart' show ParentSettings;
import 'parent_dashboard.dart' hide ParentDashboard, ParentSettings;

/// Системные часы приложения.
final appClockProvider = Provider<AppClock>((ref) => const SystemClock());

/// Контроллер учёта времени активного ребёнка.
final childScreenTimeControllerProvider = ChangeNotifierProvider.autoDispose
    .family<ChildScreenTimeController, String>((ref, childId) {
      final controller = ChildScreenTimeController(
        childId: childId,
        repository: ref.watch(parentRepositoryProvider),
        clock: ref.watch(appClockProvider),
      );
      ref.listen(parentDashboardProvider, (_, next) {
        next.whenData((dashboard) {
          for (final child in dashboard.children) {
            if (child.child.id == childId) {
              controller.applyDashboardChild(child);
              break;
            }
          }
        });
      });
      final dashboard = ref.read(parentDashboardProvider).valueOrNull;
      if (dashboard != null) {
        for (final child in dashboard.children) {
          if (child.child.id == childId) {
            controller.applyDashboardChild(child);
            break;
          }
        }
      }
      controller.start();
      return controller;
    });

/// Синхронизирует локальные напоминания с настройками родителя.
final reminderSyncProvider = Provider<void>((ref) {
  final scheduler = ref.watch(reminderSchedulerProvider);
  final loggedIn = ref.watch(authStateProvider).valueOrNull ?? false;
  if (!loggedIn) {
    scheduler.cancel();
    return;
  }

  Future<void> syncNow(ParentSettings settings) async {
    final dashboard = ref.read(parentDashboardProvider).valueOrNull;
    final prefs = ref.read(childLearningPreferencesProvider);
    final copy = await resolveReminderCopy(
      children: dashboard?.children ?? const [],
      readPreferredModule: prefs.readPreferredModule,
      moduleTitleFallback: (moduleId) {
        final title = modulesGoalTitle(moduleId);
        return title.isEmpty ? null : title;
      },
    );
    await scheduler.sync(settings, copy: copy);
  }

  ref.listen(parentSettingsProvider, (previous, next) {
    next.whenData(syncNow);
  });
  ref.listen(parentDashboardProvider, (previous, next) {
    final settings = ref.read(parentSettingsProvider).valueOrNull;
    if (settings != null && next.hasValue) {
      syncNow(settings);
    }
  });
  final current = ref.read(parentSettingsProvider).valueOrNull;
  if (current != null) {
    syncNow(current);
  }
});
