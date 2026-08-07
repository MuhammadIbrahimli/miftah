import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/models/lesson.dart';
import 'package:miftah/features/lessons/domain/models/lesson_content.dart';
import 'package:miftah/features/lessons/domain/models/module.dart';
import 'package:miftah/features/lessons/presentation/prophets_module_body.dart';
import 'package:miftah/features/progress/domain/models/progress.dart' as models;
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/theme/kids_ui.dart';

void main() {
  final module = Module(
    id: 'prophets',
    title: 'Истории пророков',
    order: 3,
    ageGroup: '6-9',
    lessons: [
      Lesson(
        id: 'PRO-001',
        moduleId: 'prophets',
        title: 'Пророк Адам',
        order: 1,
        status: 'approved',
        content: const LessonContent(storyChapters: []),
      ),
      Lesson(
        id: 'PRO-002',
        moduleId: 'prophets',
        title: 'Пророк Нух',
        order: 2,
        status: 'approved',
        content: const LessonContent(storyChapters: []),
      ),
      Lesson(
        id: 'PRO-003',
        moduleId: 'prophets',
        title: 'Пророк Ибрахим',
        order: 3,
        status: 'approved',
        content: const LessonContent(storyChapters: []),
      ),
    ],
  );

  final progressFirstDone = [
    models.Progress(
      id: 'prog-1',
      childId: 'child-42',
      lessonId: 'PRO-001',
      completed: true,
      stars: 2,
      completedAt: DateTime(2026, 1, 1),
      lesson: const ProgressLesson(
        id: 'PRO-001',
        title: 'Пророк Адам',
        moduleId: 'prophets',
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
        {for (final p in progressFirstDone) p.lessonId: p};

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: TickerMode(
            enabled: false,
            child: ProphetsModuleBody(
              childId: 'child-42',
              module: useModule ?? module,
              progressByLessonId: map,
              totalPoints: 6,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('ProphetsModuleBody показывает тропинку историй', (tester) async {
    await pumpPath(tester);

    expect(find.text('Истории пророков'), findsOneWidget);
    expect(find.text('1 из 3 уроков'), findsOneWidget);
    expect(find.text('Адам'), findsOneWidget);
    expect(find.text('Нух'), findsOneWidget);
    expect(find.text('Ибрахим'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsWidgets);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
  });

  testWidgets('тап по текущей истории открывает диалог с KidsButton', (
    tester,
  ) async {
    final single = Module(
      id: 'prophets',
      title: 'Истории пророков',
      order: 3,
      ageGroup: '6-9',
      lessons: [module.lessons.first],
    );
    await pumpPath(tester, progressByLessonId: const {}, useModule: single);

    await tester.tap(find.byKey(const ValueKey('lesson-island-PRO-001')));
    await tester.pump();

    expect(find.text('Пророк Адам'), findsOneWidget);
    expect(find.text('Готов начать урок?'), findsOneWidget);
    expect(find.byType(KidsButton), findsNWidgets(2));
    expect(find.text('Начать!'), findsOneWidget);
    expect(find.text('Позже'), findsOneWidget);
  });

  testWidgets('ProphetsModuleBody показывает пустое состояние', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: ProphetsModuleBody(
            childId: 'child-1',
            module: Module(
              id: 'prophets',
              title: 'Истории пророков',
              order: 3,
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
