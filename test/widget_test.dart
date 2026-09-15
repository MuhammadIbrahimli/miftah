import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/notifications/daily_open_reminder.dart';
import 'package:miftah/features/auth/presentation/providers/auth_state.dart';
import 'package:miftah/features/onboarding/presentation/onboarding_screen.dart';
import 'package:miftah/features/onboarding/presentation/splash_screen.dart';
import 'package:miftah/features/parent/data/reminder_scheduler.dart';
import 'package:miftah/features/parent/presentation/providers/parent_services.dart';
import 'package:miftah/main.dart';

void main() {
  testWidgets('MiftahApp стартует со splash и ведёт на onboarding', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(_LoggedOutAuthState.new),
          dailyOpenReminderSchedulerProvider.overrideWithValue(
            FakeDailyOpenReminderScheduler(),
          ),
          reminderSchedulerProvider.overrideWithValue(FakeReminderScheduler()),
          reminderSyncProvider.overrideWith((ref) {}),
        ],
        child: const MiftahApp(),
      ),
    );
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Miftah'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(
      find.text('Обучение Исламу, которое действительно нравится детям'),
      findsOneWidget,
    );
  });
}

class _LoggedOutAuthState extends AuthState {
  @override
  Future<bool> build() async => false;
}
