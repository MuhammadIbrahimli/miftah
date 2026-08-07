import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:miftah/shared/widgets/main_shell_scaffold.dart';

void main() {
  testWidgets('MainShellScaffold показывает три вкладки навигации', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/child/c1/learn',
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
      ],
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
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
}
