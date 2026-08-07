import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/parent/presentation/parent_dashboard_screen.dart';
import 'package:miftah/theme/kids_ui.dart';

void main() {
  testWidgets('ParentDashboardScreen показывает пункты меню и выход', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ParentDashboardScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Кабинет родителя'), findsOneWidget);
    expect(find.text('Управление'), findsOneWidget);
    expect(find.text('Управление профилями'), findsOneWidget);
    expect(find.text('Контроль времени'), findsOneWidget);
    expect(find.text('Уведомления'), findsOneWidget);
    expect(find.text('Звук в приложении'), findsOneWidget);
    expect(find.text('Язык приложения'), findsOneWidget);
    expect(find.text('Безопасный режим'), findsOneWidget);
    expect(find.text('О приложении'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Оформить подписку'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Оформить подписку'), findsOneWidget);
    expect(find.text('Оформить'), findsOneWidget);
    expect(find.byType(KidsButton), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Выйти из аккаунта'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Выйти из аккаунта'), findsOneWidget);
  });
}
