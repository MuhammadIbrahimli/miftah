import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/models/guardian_encounter.dart';
import 'package:miftah/features/lessons/domain/models/quiz_question.dart';
import 'package:miftah/features/lessons/presentation/alphabet_guardian_encounter.dart';

void main() {
  final scenario = GuardianEncounter(
    id: 'alphabet-cartographer-after-3',
    moduleId: 'alphabet',
    triggerLessonOrder: 4,
    passScore: 3,
    progress: const GuardianEncounterProgress(passed: false, bestScore: 0),
    lines: const [
      GuardianLine(key: 'greeting', text: 'Ассаляму алейкум! Я картограф букв.', pose: 'welcome', audioFile: null, order: 1),
      GuardianLine(key: 'purpose', text: 'Поможешь вернуть плитки на карту?', pose: 'invite', audioFile: null, order: 2),
      GuardianLine(key: 'question_intro', text: 'Посмотри внимательно.', pose: 'invite', audioFile: null, order: 3),
      GuardianLine(key: 'correct', text: 'Верно. Плитка на карте.', pose: 'success', audioFile: null, order: 4),
      GuardianLine(key: 'help', text: 'Не спеши. Вспомни букву.', pose: 'help', audioFile: null, order: 5),
      GuardianLine(key: 'retry', text: 'Давай спокойно ещё раз.', pose: 'thinking', audioFile: null, order: 6),
      GuardianLine(key: 'opened', text: 'Тропа открыта.', pose: 'guide', audioFile: null, order: 7),
    ],
    questions: List.generate(
      4,
      (index) => QuizQuestion(
        id: 'Q$index',
        lessonId: 'ALF-001',
        questionText: 'Вопрос ${index + 1}',
        questionType: 'letter_recognition',
        correctAnswer: 'ا',
        wrongAnswers: const ['ب'],
        order: index + 1,
      ),
    ),
  );

  Future<void> pumpScene(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: AlphabetGuardianEncounterScreen(
              childId: 'child-1',
              initialEncounter: scenario,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('сцена ведёт ребёнка от реплики картографа к плиткам, без QuizScreen', (tester) async {
    await pumpScene(tester);

    expect(find.textContaining('Ассаляму алейкум'), findsOneWidget);
    expect(find.text('Карта букв'), findsOneWidget);
    expect(find.text('Вопросы картографа'), findsNothing);

    await tester.tap(find.textContaining('Ассаляму алейкум'));
    await tester.pump();
    expect(find.textContaining('Поможешь вернуть'), findsOneWidget);

    await tester.tap(find.textContaining('Поможешь вернуть'));
    await tester.pump();
    expect(find.textContaining('Вопрос 1'), findsOneWidget);
    expect(find.text('ا'), findsOneWidget);
    expect(find.text('ب'), findsOneWidget);

    await tester.tap(find.text('ب'));
    await tester.pump();
    expect(find.textContaining('Не спеши'), findsOneWidget);
    expect(find.text('Дальше'), findsOneWidget);
  });
}
