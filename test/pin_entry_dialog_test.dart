import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/shared/widgets/pin_entry_dialog.dart';

void main() {
  testWidgets('PinEntryDialog принимает 4-значный PIN', (tester) async {
    String? result;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await PinEntryDialog.show(context);
              },
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();

    expect(find.text('Введите PIN-код'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '1234');
    await tester.pumpAndSettle();

    expect(result, '1234');
  });

  testWidgets('PinEntryDialog задаёт PIN с подтверждением', (tester) async {
    String? result;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await PinEntryDialog.show(
                  context,
                  title: 'Задайте PIN-код',
                  requireConfirmation: true,
                );
              },
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();

    expect(find.text('Задайте PIN-код'), findsOneWidget);
    expect(find.text('Новый PIN-код'), findsOneWidget);
    expect(find.text('Повторите PIN-код'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '5678');
    await tester.enterText(fields.at(4), '5678');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();

    expect(result, '5678');
  });

  testWidgets('PinEntryDialog не принимает несовпадающие PIN', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () =>
                  PinEntryDialog.show(context, requireConfirmation: true),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '1234');
    await tester.enterText(fields.at(4), '9999');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();

    expect(find.text('PIN-коды не совпадают'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('PinEntryDialog shake при неверной проверке', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => PinEntryDialog.show(
                context,
                onVerify: (_) async => false,
              ),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '1111');
    await tester.pumpAndSettle();

    expect(find.text('Неверный PIN-код'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
  });
}
