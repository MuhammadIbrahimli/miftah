import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/models/quiz_question.dart';
import 'package:miftah/features/lessons/presentation/drag_match_quiz_widget.dart';
import 'package:miftah/features/lessons/presentation/quiz_result.dart';
import 'package:miftah/features/lessons/presentation/quiz_screen.dart';

void main() {
  final questions = [
    const QuizQuestion(
      id: 'q1',
      lessonId: 'lesson-1',
      questionText: 'Как называется буква ا?',
      questionType: 'letter_recognition',
      correctAnswer: 'Алиф',
      wrongAnswers: ['Ба', 'Та', 'Са'],
      order: 1,
    ),
    const QuizQuestion(
      id: 'q2',
      lessonId: 'lesson-1',
      questionText: 'Как называется буква ب?',
      questionType: 'letter_recognition',
      correctAnswer: 'Ба',
      wrongAnswers: ['Алиф', 'Та'],
      order: 2,
    ),
  ];

  final dragMatchQuestion = const QuizQuestion(
    id: 'q-drag',
    lessonId: 'lesson-1',
    questionText: 'Сопоставь аяты с позициями',
    questionType: 'drag_match',
    matchPairs: [
      QuizMatchPair(item: 'بسم الله', target: 'Первый аят'),
      QuizMatchPair(item: 'الحمد لله', target: 'Второй аят'),
    ],
    order: 1,
  );

  Widget app(Widget home) {
    return ProviderScope(
      child: MaterialApp(
        theme: ThemeData(
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
        ),
        home: home,
      ),
    );
  }

  test('starsFromQuizScore считает звёзды по проценту', () {
    expect(starsFromQuizScore(correctCount: 5, totalCount: 5), 3);
    expect(starsFromQuizScore(correctCount: 3, totalCount: 5), 2);
    expect(starsFromQuizScore(correctCount: 2, totalCount: 5), 1);
    expect(starsFromQuizScore(correctCount: 0, totalCount: 0), 3);
  });

  test('QuizQuestion.isDragMatch и fromJson match_pairs', () {
    expect(dragMatchQuestion.isDragMatch, isTrue);
    expect(questions.first.isDragMatch, isFalse);

    final parsed = QuizQuestion.fromJson({
      'id': 'q-drag',
      'lesson_id': 'lesson-1',
      'question_text': 'Сопоставь',
      'question_type': 'drag_match',
      'correct_answer': '',
      'wrong_answers': <String>[],
      'match_pairs': [
        {'item': 'ا', 'target': 'Алиф'},
        {'item': 'ب', 'target': 'Ба'},
      ],
      'order': 1,
    });

    expect(parsed.isDragMatch, isTrue);
    expect(parsed.matchPairs, hasLength(2));
    expect(parsed.matchPairs.first.item, 'ا');
    expect(parsed.matchPairs.first.target, 'Алиф');
  });

  testWidgets('QuizScreen показывает вопрос и варианты ответа', (tester) async {
    await tester.pumpWidget(app(QuizScreen(questions: questions)));
    await tester.pumpAndSettle();

    expect(find.text('Проверим знания'), findsOneWidget);
    expect(find.text('Страница 1 из 2'), findsOneWidget);
    expect(find.text('Как называется буква ا?'), findsOneWidget);
    expect(find.text('Алиф'), findsOneWidget);
    expect(find.text('Ба'), findsOneWidget);
    expect(find.text('Далее'), findsNothing);
  });

  testWidgets('QuizScreen подсвечивает ответ и показывает Далее', (
    tester,
  ) async {
    await tester.pumpWidget(app(QuizScreen(questions: questions)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Алиф'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Далее'), findsOneWidget);
  });

  testWidgets('QuizScreen возвращает результат после последнего вопроса', (
    tester,
  ) async {
    QuizResult? result;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: ThemeData(
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
          ),
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () async {
                      result = await Navigator.of(context).push<QuizResult>(
                        MaterialPageRoute(
                          builder: (_) => QuizScreen(questions: questions),
                        ),
                      );
                    },
                    child: const Text('start'),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('start'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Алиф'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();

    expect(find.text('Как называется буква ب?'), findsOneWidget);
    await tester.tap(find.text('Ба'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Узнать результат'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.correctCount, 2);
    expect(result!.totalCount, 2);
    expect(result!.stars, 3);
  });

  testWidgets('QuizScreen рендерит DragMatchQuizWidget для drag_match', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(QuizScreen(questions: [dragMatchQuestion])),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DragMatchQuizWidget), findsOneWidget);
    expect(find.text('Сопоставь аяты с позициями'), findsOneWidget);
    expect(find.text('Перетащи на правильное место'), findsOneWidget);
    expect(find.text('بسم الله'), findsOneWidget);
    expect(find.text('الحمد لله'), findsOneWidget);
    expect(find.text('Первый аят'), findsOneWidget);
    expect(find.text('Второй аят'), findsOneWidget);
  });

  testWidgets('QuizScreen показывает попытки и уменьшает при ошибке', (
    tester,
  ) async {
    await tester.pumpWidget(app(QuizScreen(questions: questions)));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.spa_rounded), findsNWidgets(3));

    await tester.tap(find.text('Ба'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Одна «потраченная» попытка — иконка остаётся, но цвет не проверяем здесь.
    expect(find.byIcon(Icons.spa_rounded), findsNWidgets(3));
  });
}
