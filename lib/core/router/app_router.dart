import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/achievements/presentation/achievements_screen.dart';
import '../../features/auth/presentation/auth_choice_screen.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/auth/presentation/providers/auth_state.dart';
import '../../features/lessons/presentation/dua_lesson_screen.dart';
import '../../features/lessons/presentation/god_names_lesson_screen.dart';
import '../../features/lessons/presentation/letter_lesson_screen.dart';
import '../../features/lessons/presentation/module_lessons_screen.dart';
import '../../features/lessons/presentation/modules_screen.dart';
import '../../features/lessons/presentation/story_lesson_screen.dart';
import '../../features/lessons/presentation/surah_lesson_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/parent/presentation/about_app_screen.dart';
import '../../features/parent/presentation/notifications_settings_screen.dart';
import '../../features/parent/presentation/parent_dashboard_screen.dart';
import '../../features/parent/presentation/parent_security_screen.dart';
import '../../features/parent/presentation/time_limit_screen.dart';
import '../../features/profiles/presentation/child_profile_tab_screen.dart';
import '../../features/profiles/presentation/my_style_screen.dart';
import '../../features/profiles/presentation/profiles_screen.dart';
import '../../shared/widgets/main_shell_scaffold.dart';
import '../../shared/widgets/widget_gallery_screen.dart';

part 'app_router.g.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// Провайдер [GoRouter] с редиректом по состоянию аутентификации.
@Riverpod(keepAlive: true)
GoRouter appRouter(AppRouterRef ref) {
  final refresh = _RouterAuthRefresh();
  ref.listen(authStateProvider, (_, _) => refresh.notify());
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      if (auth.isLoading) {
        return null;
      }

      final isLoggedIn = auth.valueOrNull ?? false;
      final location = state.matchedLocation;
      final isGuestRoute =
          location == '/onboarding' ||
          location == '/auth-choice' ||
          location == '/login' ||
          location == '/register';
      final isPublicRoute = location == '/splash' || isGuestRoute;
      final isDebugRoute = location == '/widget-gallery';

      if (isDebugRoute) return null;
      if (!isLoggedIn && !isPublicRoute) {
        return '/auth-choice';
      }
      if (isLoggedIn && (isGuestRoute || location == '/')) {
        if (location == '/onboarding') {
          return null;
        }
        return '/profiles';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SizedBox.shrink()),
      GoRoute(
        path: '/splash',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/auth-choice',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AuthChoiceScreen(),
      ),
      GoRoute(
        path: '/widget-gallery',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const WidgetGalleryScreen(),
      ),
      GoRoute(
        path: '/login',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _authPage(const AuthScreen(isLogin: true)),
      ),
      GoRoute(
        path: '/register',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _authPage(const AuthScreen(isLogin: false)),
      ),
      GoRoute(
        path: '/profiles',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ProfilesScreen(),
      ),
      GoRoute(
        path: '/parent',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ParentDashboardScreen(),
        routes: [
          GoRoute(
            path: 'time',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => const TimeLimitScreen(),
          ),
          GoRoute(
            path: 'notifications',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => const NotificationsSettingsScreen(),
          ),
          GoRoute(
            path: 'security',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => const ParentSecurityScreen(),
          ),
          GoRoute(
            path: 'about',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => const AboutAppScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/letter-lesson/:childId/:lessonId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final childId = state.pathParameters['childId']!;
          final lessonId = state.pathParameters['lessonId']!;
          return LetterLessonScreen(childId: childId, lessonId: lessonId);
        },
      ),
      GoRoute(
        path: '/surah-lesson/:childId/:lessonId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final childId = state.pathParameters['childId']!;
          final lessonId = state.pathParameters['lessonId']!;
          return SurahLessonScreen(childId: childId, lessonId: lessonId);
        },
      ),
      GoRoute(
        path: '/story-lesson/:childId/:lessonId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final childId = state.pathParameters['childId']!;
          final lessonId = state.pathParameters['lessonId']!;
          return StoryLessonScreen(childId: childId, lessonId: lessonId);
        },
      ),
      GoRoute(
        path: '/dua-lesson/:childId/:lessonId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final childId = state.pathParameters['childId']!;
          final lessonId = state.pathParameters['lessonId']!;
          return DuaLessonScreen(childId: childId, lessonId: lessonId);
        },
      ),
      GoRoute(
        path: '/god-names-lesson/:childId/:lessonId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final childId = state.pathParameters['childId']!;
          final lessonId = state.pathParameters['lessonId']!;
          return GodNamesLessonScreen(childId: childId, lessonId: lessonId);
        },
      ),
      // :childId на родителе — ветки shell без параметров (требование go_router).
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
              final childId = state.pathParameters['childId']!;
              return MainShellScaffold(
                navigationShell: navigationShell,
                childId: childId,
              );
            },
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'learn',
                    builder: (context, state) {
                      final childId = state.pathParameters['childId']!;
                      return ModulesScreen(childId: childId);
                    },
                    routes: [
                      GoRoute(
                        path: 'module/:moduleId',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) {
                          final childId = state.pathParameters['childId']!;
                          final moduleId = state.pathParameters['moduleId']!;
                          return ModuleLessonsScreen(
                            childId: childId,
                            moduleId: moduleId,
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'achievements',
                    builder: (context, state) {
                      final childId = state.pathParameters['childId']!;
                      return AchievementsScreen(childId: childId);
                    },
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'profile',
                    builder: (context, state) {
                      final childId = state.pathParameters['childId']!;
                      return ChildProfileTabScreen(childId: childId);
                    },
                    routes: [
                      GoRoute(
                        path: 'style',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) {
                          final childId = state.pathParameters['childId']!;
                          return MyStyleScreen(childId: childId);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// Страница входа и регистрации.
///
/// Общий ключ у `/login` и `/register` оставляет маршрут прежним, поэтому
/// переключение вкладок не пересоздаёт экран и анимируется внутри него.
CustomTransitionPage<void> _authPage(Widget child) {
  return CustomTransitionPage<void>(
    key: const ValueKey('auth'),
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
    child: child,
  );
}

/// Уведомляет [GoRouter] об изменении auth-состояния.
class _RouterAuthRefresh extends ChangeNotifier {
  /// Сообщает роутеру, что нужно пересчитать redirect.
  void notify() => notifyListeners();
}
