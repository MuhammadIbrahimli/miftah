import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/recitation/domain/models/recitation_check_result.dart';
import 'package:miftah/features/recitation/domain/models/recitation_word.dart';
import 'package:miftah/features/recitation/presentation/widgets/recitation_highlighted_text.dart';
import 'package:miftah/features/recitation/presentation/widgets/recitation_result_banner.dart';

void main() {
  testWidgets(
    'RecitationHighlightedText показывает чипы верно / не сказал / ошибка',
    (tester) async {
      const words = [
        RecitationWord(
          position: 0,
          expected: 'قُلْ',
          status: RecitationWordStatus.correct,
        ),
        RecitationWord(
          position: 1,
          expected: 'هُوَ',
          status: RecitationWordStatus.missing,
        ),
        RecitationWord(
          position: 2,
          expected: 'اللَّهُ',
          status: RecitationWordStatus.substituted,
          actual: 'اله',
        ),
      ];

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: RecitationHighlightedText(words: words)),
        ),
      );

      expect(find.text('قُلْ'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(find.text('هُوَ'), findsOneWidget);
      expect(find.text('не сказал'), findsOneWidget);
      expect(find.text('ты сказал: اله'), findsOneWidget);
      expect(find.text('правильно'), findsOneWidget);
      expect(find.text('ошибка'), findsOneWidget);
      expect(find.text('пропустил'), findsOneWidget);

      final correctChip = tester.widget<Container>(
        find
            .ancestor(of: find.text('قُلْ'), matching: find.byType(Container))
            .first,
      );
      expect(
        (correctChip.decoration! as BoxDecoration).color,
        RecitationResultColors.correctFill,
      );
    },
  );

  testWidgets(
    'RecitationHighlightedText скрывает легенду, если все слова верны',
    (tester) async {
      const words = [
        RecitationWord(
          position: 0,
          expected: 'قُلْ',
          status: RecitationWordStatus.correct,
        ),
      ];

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: RecitationHighlightedText(words: words)),
        ),
      );

      expect(find.text('правильно'), findsNothing);
      expect(find.text('ошибка'), findsNothing);
    },
  );

  testWidgets('RecitationResultBanner хвалит за полностью верное чтение', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RecitationResultBanner(
            result: RecitationCheckResult(
              overallCorrect: true,
              similarityScore: 1,
              words: [
                RecitationWord(
                  position: 0,
                  expected: 'قُلْ',
                  status: RecitationWordStatus.correct,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Молодец! Всё верно'), findsOneWidget);
    expect(find.text('Аят прочитан красиво'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
  });

  testWidgets('RecitationResultBanner показывает счётчик при ошибках', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RecitationResultBanner(
            result: RecitationCheckResult(
              overallCorrect: false,
              similarityScore: 0.5,
              words: [
                RecitationWord(
                  position: 0,
                  expected: 'قُلْ',
                  status: RecitationWordStatus.correct,
                ),
                RecitationWord(
                  position: 1,
                  expected: 'هُوَ',
                  status: RecitationWordStatus.missing,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Верно 1 из 2'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });
}
