import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/feedback/ui_feedback.dart';
import 'package:miftah/features/lessons/domain/letter_find_match.dart';
import 'package:miftah/features/lessons/domain/models/letter.dart';
import 'package:miftah/features/lessons/presentation/widgets/letter_find_match_action.dart';

void main() {
  final alif = Letter(
    id: 'letter-alif',
    lessonId: 'alif-ba',
    letter: 'ا',
    nameRu: 'Алиф',
    formInitial: 'ا',
    formMedial: 'ا',
    formFinal: 'ا',
    formIsolated: 'ا',
  );
  final ba = Letter(
    id: 'letter-ba',
    lessonId: 'alif-ba',
    letter: 'ب',
    nameRu: 'Ба',
    formInitial: 'بـ',
    formMedial: 'ـبـ',
    formFinal: 'ـب',
    formIsolated: 'ب',
  );
  final ta = Letter(
    id: 'letter-ta',
    lessonId: 'alif-ba',
    letter: 'ت',
    nameRu: 'Та',
    formInitial: 'تـ',
    formMedial: 'ـتـ',
    formFinal: 'ـت',
    formIsolated: 'ت',
  );

  test('buildLetterFindOptions даёт целевой + 2 отвлекающих', () {
    final options = buildLetterFindOptions(
      target: alif,
      allLetters: [alif, ba, ta],
      random: Random(1),
    );
    expect(options.length, 3);
    expect(options.where((o) => o.isTarget).length, 1);
    expect(options.singleWhere((o) => o.isTarget).glyph, 'ا');
  });

  testWidgets('LetterFindMatchAction блокирует завершение до верного тапа', (
    tester,
  ) async {
    var completed = false;
    final options = [
      const LetterFindOption(glyph: 'ب', isTarget: false),
      const LetterFindOption(glyph: 'ا', isTarget: true),
      const LetterFindOption(glyph: 'ت', isTarget: false),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          uiFeedbackProvider.overrideWithValue(UiFeedback(soundEnabled: false)),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: LetterFindMatchAction(
              target: alif,
              allLetters: [alif, ba, ta],
              initialOptions: options,
              onCompleted: () => completed = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Найди такую же'), findsOneWidget);
    expect(completed, isFalse);

    await tester.tap(
      find.byKey(const ValueKey('letter_find_glyph_letter-alif_ب')),
    );
    await tester.pump();
    expect(completed, isFalse);
    expect(find.byKey(const ValueKey('mascot_thinking')), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('letter_find_glyph_letter-alif_ا')),
    );
    await tester.pump();
    expect(completed, isTrue);
    expect(find.byKey(const ValueKey('mascot_happy')), findsOneWidget);
  });
}
