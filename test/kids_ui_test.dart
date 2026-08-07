import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/theme/app_theme.dart';
import 'package:miftah/theme/kids_ui.dart';

void main() {
  Widget wrap(Widget child) {
    return ProviderScope(
      child: MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  testWidgets('KidsButton вызывает onPressed при тапе', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      wrap(
        KidsButton(
          label: 'Играть',
          onPressed: () => tapped = true,
        ),
      ),
    );

    await tester.tap(find.text('Играть'));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });

  testWidgets('KidsButton disabled не реагирует на тап', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      wrap(
        KidsButton(
          label: 'Стоп',
          onPressed: null,
        ),
      ),
    );

    await tester.tap(find.text('Стоп'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(tapped, isFalse);
  });

  testWidgets('KidsButton.soft и danger рендерятся', (tester) async {
    await tester.pumpWidget(
      wrap(
        Column(
          children: [
            KidsButton.soft(label: 'Отмена', onPressed: () {}),
            KidsButton.danger(label: 'Удалить', onPressed: () {}),
            KidsIconButton(icon: Icons.chevron_left_rounded, onPressed: () {}),
          ],
        ),
      ),
    );

    expect(find.text('Отмена'), findsOneWidget);
    expect(find.text('Удалить'), findsOneWidget);
    expect(find.byType(KidsIconButton), findsOneWidget);
  });
}
