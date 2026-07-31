import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:miftah/features/onboarding/data/onboarding_preferences.dart';
import 'package:miftah/features/onboarding/presentation/onboarding_screen.dart';

void main() {
  testWidgets('onboarding проходит три страницы и сохраняет флаг', (
    tester,
  ) async {
    final preferences = _FakeOnboardingPreferences();
    final router = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (_, _) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/auth-choice',
          builder: (_, _) => const Scaffold(body: Text('Выбор входа')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    expect(
      find.text('Учите Коран и основы ислама вместе с ребёнком'),
      findsOneWidget,
    );

    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    expect(
      find.text('Увлекательные уроки для разных возрастов'),
      findsOneWidget,
    );

    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    expect(find.text('Учитесь офлайн, где угодно'), findsOneWidget);

    await tester.tap(find.text('Начать'));
    await tester.pumpAndSettle();

    expect(preferences.hasBeenMarked, isTrue);
    expect(find.text('Выбор входа'), findsOneWidget);
  });
}

class _FakeOnboardingPreferences implements OnboardingPreferences {
  bool hasBeenMarked = false;

  @override
  Future<bool> hasSeenOnboarding() async => hasBeenMarked;

  @override
  Future<void> markOnboardingSeen() async {
    hasBeenMarked = true;
  }
}
