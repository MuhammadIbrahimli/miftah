import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/presentation/pending_onboarding_resume.dart';
import 'features/progress/data/progress_sync.dart';

void main() {
  runApp(const ProviderScope(child: MiftahApp()));
}

/// Корневой виджет приложения Miftah.
class MiftahApp extends ConsumerWidget {
  /// Создаёт корневой виджет приложения.
  const MiftahApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Слушатель сети → flush офлайн-очереди прогресса.
    ref.watch(progressSyncServiceProvider);

    final router = ref.watch(appRouterProvider);

    return PendingOnboardingResume(
      child: MaterialApp.router(
        title: 'Miftah',
        theme: buildAppTheme(),
        routerConfig: router,
      ),
    );
  }
}
