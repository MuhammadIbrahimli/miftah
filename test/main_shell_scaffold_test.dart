import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:miftah/core/clock.dart';
import 'package:miftah/core/network/api_client.dart';
import 'package:miftah/features/parent/data/child_screen_time_controller.dart';
import 'package:miftah/features/parent/data/parent_repository.dart';
import 'package:miftah/features/parent/domain/models/child_usage_session.dart';
import 'package:miftah/features/parent/presentation/providers/parent_services.dart';
import 'package:miftah/shared/widgets/main_shell_scaffold.dart';

import 'parent_dashboard_screen_test.dart';

GoRouter _childRouter() {
  return GoRouter(
    initialLocation: '/child/child-1/learn',
    routes: [
      GoRoute(
        path: '/child/:childId',
        redirect: (context, state) {
          if (state.uri.path == '/child/${state.pathParameters['childId']}') {
            return '/child/${state.pathParameters['childId']}/learn';
          }
          return null;
        },
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, navigationShell) {
              return MainShellScaffold(
                navigationShell: navigationShell,
                childId: state.pathParameters['childId']!,
              );
            },
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'learn',
                    builder: (_, _) => const Text('learn'),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'achievements',
                    builder: (_, _) => const Text('achievements'),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'profile',
                    builder: (_, _) => const Text('profile'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/profiles', builder: (_, _) => const Text('profiles')),
    ],
  );
}

void main() {
  testWidgets('MainShellScaffold показывает три вкладки навигации', (
    tester,
  ) async {
    final router = _childRouter();

    await tester.pumpWidget(
      ProviderScope(
        overrides: parentOverrides(),
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Модули'), findsOneWidget);
    expect(find.text('Награды'), findsOneWidget);
    expect(find.text('Профиль'), findsOneWidget);
    expect(find.text('learn'), findsOneWidget);
    expect(find.byIcon(Icons.menu_book_rounded), findsOneWidget);

    await tester.tap(find.text('Награды'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('achievements'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
  });

  testWidgets('MainShellScaffold блокирует занятия после лимита', (
    tester,
  ) async {
    final dashboard = sampleParentDashboard(
      todayUsedSeconds: 30 * 60,
      dailyLimitMinutes: 30,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...parentOverrides(dashboard: dashboard),
          childScreenTimeControllerProvider.overrideWith((ref, childId) {
            final controller = ChildScreenTimeController(
              childId: childId,
              repository: _NoopUsageRepository(),
              clock: FakeClock(DateTime(2026, 8, 12, 18)),
              tickInterval: const Duration(days: 1),
              observeLifecycle: false,
            );
            controller.applyDashboardChild(dashboard.children.single);
            controller.start();
            return controller;
          }),
        ],
        child: MaterialApp.router(routerConfig: _childRouter()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('На сегодня достаточно'), findsOneWidget);
    expect(find.text('К списку профилей'), findsOneWidget);
    expect(find.text('Кабинет родителя'), findsOneWidget);
  });
}

class _NoopUsageRepository extends ParentRepository {
  _NoopUsageRepository()
    : super(apiClient: ApiClient(secureStorage: const FlutterSecureStorage()));

  @override
  Future<ChildUsageSession> recordUsageSession({
    required String childId,
    required String sessionId,
    required String usageDate,
    required int durationSeconds,
    required DateTime startedAt,
  }) async {
    return ChildUsageSession(
      sessionId: sessionId,
      childId: childId,
      usageDate: usageDate,
      durationSeconds: durationSeconds,
      startedAt: startedAt,
    );
  }
}
