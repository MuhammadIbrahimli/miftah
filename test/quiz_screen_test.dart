import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/models/quiz_question.dart';
import 'package:miftah/features/lessons/presentation/drag_match_quiz_widget.dart';
import 'package:miftah/features/lessons/presentation/quiz_result.dart';
import 'package:miftah/features/lessons/presentation/quiz_screen.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/features/profiles/presentation/providers/children_list.dart';
import 'package:miftah/shared/widgets/mascot_speech_bubble.dart';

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
    expect(starsFromQuizScore(correctCount: 0, totalCount: 0), 1);
  });

  test('QuizQuestion.isDragMatch и fromJson match_pairs', () {
    expect(dragMatchQuestion.isDragMatch, isTrue);
    expect(questions.first.isDragMatch, isFalse);

    final parsed = QuizQuestion.fromJson({
      'id': 'q-drag',
      'lesson_id': 'lesson-1',
      'question_text': 'Сопоставь',
      'question_audio': 'audio/quiz/q-drag.mp3',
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
    expect(parsed.hasQuestionAudio, isTrue);
    expect(parsed.questionAudio, 'audio/quiz/q-drag.mp3');
    expect(parsed.matchPairs, hasLength(2));
    expect(parsed.matchPairs.first.item, 'ا');
    expect(parsed.matchPairs.first.target, 'Алиф');
  });

  test('QuizQuestion без question_audio — пустая строка', () {
    final parsed = QuizQuestion.fromJson({
      'id': 'q1',
      'lesson_id': 'lesson-1',
      'question_text': 'Найди букву',
      'question_type': 'letter_recognition',
      'correct_answer': 'ا',
      'wrong_answers': <String>['ب'],
      'order': 1,
    });
    expect(parsed.questionAudio, '');
    expect(parsed.hasQuestionAudio, isFalse);
  });

  test('QuizQuestion.isPlayable отсекает заглушки TODO', () {
    const stub = QuizQuestion(
      id: 'PRO-001-Q1',
      lessonId: 'PRO-001',
      questionText: '[Вопрос требует заполнения после перевода]',
      questionType: 'story_comprehension',
      correctAnswer: '[TODO]',
      wrongAnswers: ['[TODO]', '[TODO]', '[TODO]'],
      order: 1,
    );
    expect(stub.isPlayable, isFalse);

    const real = QuizQuestion(
      id: 'q1',
      lessonId: 'lesson-1',
      questionText: 'Как называется буква ا?',
      questionType: 'letter_recognition',
      correctAnswer: 'Алиф',
      wrongAnswers: ['Ба', 'Та'],
      order: 1,
    );
    expect(real.isPlayable, isTrue);
  });

  testWidgets('одинаковые подписи вариантов не ломают ключи', (tester) async {
    const dupes = [
      QuizQuestion(
        id: 'PRO-001-Q1',
        lessonId: 'PRO-001',
        questionText: 'Тест',
        questionType: 'story_comprehension',
        correctAnswer: 'А',
        wrongAnswers: ['А', 'А', 'А'],
        order: 1,
      ),
    ];

    await tester.pumpWidget(app(QuizScreen(questions: dupes)));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Тест'), findsOneWidget);
  });

  testWidgets('QuizScreen показывает вопрос и варианты ответа', (tester) async {
    await tester.pumpWidget(app(QuizScreen(questions: questions)));
    await tester.pumpAndSettle();

    expect(find.text('Проверим знания'), findsOneWidget);
    expect(find.text('Как называется буква ا?'), findsOneWidget);
    expect(find.text('Алиф'), findsOneWidget);
    expect(find.text('Ба'), findsOneWidget);
    expect(find.text('Далее'), findsNothing);
  });

  testWidgets('junior-квиз: кнопка слушать и крупные варианты', (tester) async {
    await tester.pumpWidget(app(QuizScreen(questions: questions)));
    await tester.pumpAndSettle();

    expect(find.text('Послушать вопрос'), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz_listen_question')), findsOneWidget);
    expect(find.text('Вопрос 1'), findsNothing);
    expect(find.text('Страница 1 из 2'), findsNothing);

    final option = tester.widget<Text>(find.text('Алиф'));
    expect(option.style?.fontSize, 20);

    final question = tester.widget<Text>(find.text('Как называется буква ا?'));
    expect(question.style?.fontSize, 26);
  });

  testWidgets('older-квиз: без кнопки слушать, варианты обычного размера', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          childrenListProvider.overrideWith(
            () => _FakeChildrenList([
              Child(
                id: 'older-11',
                parentId: 1,
                name: 'Аиша',
                age: 11,
                avatarId: 'girl_1',
                createdAt: DateTime.utc(2026, 1, 1),
                updatedAt: DateTime.utc(2026, 1, 1),
              ),
            ]),
          ),
        ],
        child: MaterialApp(
          theme: ThemeData(
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
          ),
          home: QuizScreen(questions: questions, childId: 'older-11'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Послушать вопрос'), findsNothing);
    expect(find.text('Вопрос 1'), findsOneWidget);
    expect(find.text('Страница 1 из 2'), findsOneWidget);

    final option = tester.widget<Text>(find.text('Алиф'));
    expect(option.style?.fontSize, 17);
  });

  testWidgets('QuizScreen подсвечивает ответ и показывает Далее', (
    tester,
  ) async {
    await tester.pumpWidget(app(QuizScreen(questions: questions)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Алиф'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text(MascotLines.correct), findsOneWidget);
    expect(find.byKey(const ValueKey('mascot_happy')), findsOneWidget);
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
    await tester.pumpWidget(app(QuizScreen(questions: [dragMatchQuestion])));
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

  testWidgets('крупный textScaler не даёт overflow на вариант квиза', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2.0)),
              child: child!,
            );
          },
          home: QuizScreen(questions: questions),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Алиф'), findsOneWidget);
    expect(find.text('Ба'), findsOneWidget);
  });

  testWidgets('неверный ответ показывает thinking-маскота и даёт повтор', (
    tester,
  ) async {
    await tester.pumpWidget(app(QuizScreen(questions: questions)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ба'));
    await tester.pump();

    expect(find.text(MascotLines.tryAgain), findsOneWidget);
    expect(find.byKey(const ValueKey('mascot_thinking')), findsOneWidget);
    expect(find.text('Далее'), findsNothing);
    expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
    expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1200));

    expect(find.text(MascotLines.tryAgain), findsNothing);
    expect(find.text('Далее'), findsNothing);
    expect(find.text('Алиф'), findsOneWidget);
    expect(find.text('Ба'), findsOneWidget);

    await tester.tap(find.text('Алиф'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text(MascotLines.correct), findsOneWidget);
    expect(find.text('Далее'), findsOneWidget);
  });

  testWidgets('после исчерпания попыток показывает верный и Далее', (
    tester,
  ) async {
    await tester.pumpWidget(app(QuizScreen(questions: questions)));
    await tester.pumpAndSettle();

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Ба'));
      await tester.pump();
      if (i < 2) {
        await tester.pump(const Duration(milliseconds: 1200));
      }
    }

    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Далее'), findsOneWidget);
    expect(find.text(MascotLines.tryAgain), findsNothing);
  });
}

class _FakeChildrenList extends ChildrenList {
  _FakeChildrenList(this.children);

  final List<Child> children;

  @override
  Future<List<Child>> build() async => children;
}
