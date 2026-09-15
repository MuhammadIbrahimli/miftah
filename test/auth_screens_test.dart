import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:miftah/core/theme/app_theme.dart';
import 'package:miftah/features/auth/presentation/auth_screen.dart';
import 'package:miftah/shared/widgets/miftah_logo.dart';

void main() {
  testWidgets('AuthScreen показывает форму входа', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AuthScreen(isLogin: true))),
    );

    expect(find.text('Войти'), findsWidgets);
    expect(find.text('Email родителя'), findsOneWidget);
    expect(find.text('Пароль'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
    expect(find.text('Исламское обучение для детей'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Исламское обучение для детей')).style?.color,
      AppColors.textPrimary.withValues(alpha: 0.82),
    );
  });

  testWidgets('AuthScreen показывает форму регистрации', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AuthScreen(isLogin: false))),
    );

    expect(find.text('Регистрация'), findsWidgets);
    expect(find.text('Далее'), findsOneWidget);
    expect(find.text('Ваше имя'), findsOneWidget);
    expect(find.text('Email родителя'), findsOneWidget);
    expect(find.text('Пароль'), findsOneWidget);
    expect(
      find.text('Вы сможете добавить профили детей после регистрации'),
      findsOneWidget,
    );
  });

  testWidgets('AuthScreen переходит к шагу PIN', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AuthScreen(isLogin: false))),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ваше имя'),
      'Родитель',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email родителя'),
      'parent@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Пароль'),
      'password1',
    );
    await tester.ensureVisible(find.text('Далее'));
    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();

    expect(find.text('PIN-код родителя'), findsWidgets);
    expect(find.text('Зарегистрироваться'), findsOneWidget);
    expect(find.text('PIN-код'), findsOneWidget);
    expect(find.text('Повторите PIN-код'), findsOneWidget);
  });

  testWidgets('переключение вкладок не пересоздаёт экран', (tester) async {
    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(
          path: '/login',
          pageBuilder: (_, _) => const NoTransitionPage<void>(
            key: ValueKey('auth'),
            child: AuthScreen(isLogin: true),
          ),
        ),
        GoRoute(
          path: '/register',
          pageBuilder: (_, _) => const NoTransitionPage<void>(
            key: ValueKey('auth'),
            child: AuthScreen(isLogin: false),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );

    final logoBefore = tester.element(find.byType(MiftahLogo));
    final screenStateBefore = tester.state(find.byType(AuthScreen));

    await tester.tap(find.text('Регистрация'));
    await tester.pumpAndSettle();

    expect(find.text('Ваше имя'), findsOneWidget);
    expect(tester.element(find.byType(MiftahLogo)), same(logoBefore));
    expect(tester.state(find.byType(AuthScreen)), same(screenStateBefore));
  });
}
