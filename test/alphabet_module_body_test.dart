import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/models/letter.dart';
import 'package:miftah/features/lessons/domain/models/lesson.dart';
import 'package:miftah/features/lessons/domain/models/lesson_content.dart';
import 'package:miftah/features/lessons/domain/models/module.dart';
import 'package:miftah/features/lessons/presentation/alphabet_module_body.dart';
import 'package:miftah/features/progress/domain/models/progress.dart' as models;
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/theme/kids_ui.dart';

void main() {
  final module = Module(
    id: 'alphabet',
    title: 'Арабский алфавит',
    order: 1,
    ageGroup: '6-9',
    lessons: [
      Lesson(
        id: 'alif',
        moduleId: 'alphabet',
        title: 'Буква Алиф',
        order: 1,
        status: 'approved',
        content: const LessonContent(
          letters: [
            Letter(
              id: 'L-alif',
              lessonId: 'alif',
              letter: 'ا',
              nameRu: 'Алиф',
              formInitial: 'ا',
              formMedial: 'ا',
              formFinal: 'ا',
              formIsolated: 'ا',
            ),
          ],
        ),
      ),
      Lesson(
        id: 'ba',
        moduleId: 'alphabet',
        title: 'Буква Ба',
        order: 2,
        status: 'approved',
        content: const LessonContent(
          letters: [
            Letter(
              id: 'L-ba',
              lessonId: 'ba',
              letter: 'ب',
              nameRu: 'Ба',
              formInitial: 'ب',
              formMedial: 'ب',
              formFinal: 'ب',
              formIsolated: 'ب',
            ),
          ],
        ),
      ),
      Lesson(
        id: 'ta',
        moduleId: 'alphabet',
        title: 'Буква Та',
        order: 3,
        status: 'approved',
        content: const LessonContent(
          letters: [
            Letter(
              id: 'L-ta',
              lessonId: 'ta',
              letter: 'ت',
              nameRu: 'Та',
              formInitial: 'ت',
              formMedial: 'ت',
              formFinal: 'ت',
              formIsolated: 'ت',
            ),
          ],
        ),
      ),
    ],
  );

  final progressAlifDone = [
    models.Progress(
      id: 'prog-1',
      childId: 'child-42',
      lessonId: 'alif',
      completed: true,
      stars: 3,
      completedAt: DateTime(2026, 1, 1),
      lesson: const ProgressLesson(
        id: 'alif',
        title: 'Буква Алиф',
        moduleId: 'alphabet',
        order: 1,
      ),
      updatedAt: DateTime(2026, 1, 1),
    ),
  ];

  Future<void> pumpPath(
    WidgetTester tester, {
    Map<String, models.Progress>? progressByLessonId,
    Module? useModule,
  }) async {
    final map = progressByLessonId ??
        {for (final p in progressAlifDone) p.lessonId: p};

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: TickerMode(
            enabled: false,
            child: AlphabetModuleBody(
              childId: 'child-42',
              module: useModule ?? module,
              progressByLessonId: map,
              totalPoints: 12,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('AlphabetModuleBody показывает тропинку уроков', (tester) async {
    await pumpPath(tester);

    expect(find.text('Арабский алфавит'), findsOneWidget);
    expect(find.text('1 из 3 уроков'), findsOneWidget);
    expect(find.text('Алиф'), findsOneWidget);
    expect(find.text('Ба'), findsOneWidget);
    expect(find.text('Та'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsWidgets);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
  });

  testWidgets('тап по текущему островку открывает диалог с KidsButton', (
    tester,
  ) async {
    // Один урок — текущий островок у старта тропинки, без скролла.
    final single = Module(
      id: 'alphabet',
      title: 'Арабский алфавит',
      order: 1,
      ageGroup: '6-9',
      lessons: [module.lessons.first],
    );
    await pumpPath(tester, progressByLessonId: const {}, useModule: single);

    await tester.tap(find.byKey(const ValueKey('lesson-island-alif')));
    await tester.pump();

    expect(find.text('Буква Алиф'), findsOneWidget);
    expect(find.text('Готов начать урок?'), findsOneWidget);
    expect(find.byType(KidsButton), findsNWidgets(2));
    expect(find.text('Начать!'), findsOneWidget);
    expect(find.text('Позже'), findsOneWidget);
  });

  testWidgets('заблокированный островок не открывает диалог', (tester) async {
    await pumpPath(tester);

    await tester.tap(
      find.byKey(const ValueKey('lesson-island-ta')),
      warnIfMissed: false,
    );
    await tester.pump();

    expect(find.text('Готов начать урок?'), findsNothing);
    expect(find.byType(KidsButton), findsNothing);
  });

  testWidgets('AlphabetModuleBody показывает пустое состояние', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: AlphabetModuleBody(
            childId: 'child-1',
            module: Module(
              id: 'alphabet',
              title: 'Арабский алфавит',
              order: 1,
              ageGroup: '6-9',
              lessons: [],
            ),
            progressByLessonId: {},
            totalPoints: 0,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('В этом модуле пока нет уроков'), findsOneWidget);
  });
}
