import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/notifications/daily_open_reminder.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/presentation/pending_onboarding_resume.dart';
import 'features/parent/data/usage_sync_service.dart';
import 'features/parent/presentation/providers/parent_services.dart';
import 'features/profiles/presentation/providers/active_child_session.dart';

void main() {
  runApp(const ProviderScope(child: MiftahApp()));
}

/// Корневой виджет приложения Miftah.
class MiftahApp extends ConsumerWidget {
  /// Создаёт корневой виджет приложения.
  const MiftahApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(usageSyncServiceProvider);
    ref.watch(reminderSyncProvider);
    final router = ref.watch(appRouterProvider);
    final palette = ref.watch(activeAppPaletteProvider);

    return DailyOpenReminderBinder(
      child: PendingOnboardingResume(
        child: MaterialApp.router(
          title: 'Miftah',
          theme: buildAppTheme(palette: palette),
          routerConfig: router,
        ),
      ),
    );
  }
}
