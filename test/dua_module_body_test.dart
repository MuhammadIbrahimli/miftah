import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/models/lesson.dart';
import 'package:miftah/features/lessons/domain/models/lesson_content.dart';
import 'package:miftah/features/lessons/domain/models/module.dart';
import 'package:miftah/features/lessons/presentation/dua_module_body.dart';
import 'package:miftah/features/progress/domain/models/progress.dart' as models;
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/theme/kids_ui.dart';

void main() {
  final module = Module(
    id: 'dua',
    title: 'Азкары',
    order: 4,
    ageGroup: '6-9',
    lessons: [
      Lesson(
        id: 'DUA-001',
        moduleId: 'dua',
        title: 'Дуа перед едой',
        order: 1,
        status: 'approved',
        content: const LessonContent(dua: []),
      ),
      Lesson(
        id: 'DUA-002',
        moduleId: 'dua',
        title: 'Дуа после еды',
        order: 2,
        status: 'approved',
        content: const LessonContent(dua: []),
      ),
      Lesson(
        id: 'DUA-003',
        moduleId: 'dua',
        title: 'Дуа перед сном',
        order: 3,
        status: 'approved',
        content: const LessonContent(dua: []),
      ),
    ],
  );

  final progressFirstDone = [
    models.Progress(
      id: 'prog-1',
      childId: 'child-42',
      lessonId: 'DUA-001',
      completed: true,
      stars: 3,
      completedAt: DateTime(2026, 1, 1),
      lesson: const ProgressLesson(
        id: 'DUA-001',
        title: 'Дуа перед едой',
        moduleId: 'dua',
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
            child: DuaModuleBody(
              childId: 'child-42',
              module: useModule ?? module,
              progressByLessonId: map,
              totalPoints: 8,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('DuaModuleBody показывает тропинку азкар', (tester) async {
    await pumpPath(tester);

    expect(find.text('Азкары'), findsOneWidget);
    expect(find.text('1 из 3 уроков'), findsOneWidget);
    expect(find.text('перед едой'), findsOneWidget);
    expect(find.text('после еды'), findsOneWidget);
    expect(find.text('перед сном'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsWidgets);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
  });

  testWidgets('тап по текущему азкару открывает диалог с KidsButton', (
    tester,
  ) async {
    final single = Module(
      id: 'dua',
      title: 'Азкары',
      order: 4,
      ageGroup: '6-9',
      lessons: [module.lessons.first],
    );
    await pumpPath(tester, progressByLessonId: const {}, useModule: single);

    await tester.tap(find.byKey(const ValueKey('lesson-island-DUA-001')));
    await tester.pump();

    expect(find.text('Дуа перед едой'), findsOneWidget);
    expect(find.text('Готов начать урок?'), findsOneWidget);
    expect(find.byType(KidsButton), findsNWidgets(2));
    expect(find.text('Начать!'), findsOneWidget);
    expect(find.text('Позже'), findsOneWidget);
  });

  testWidgets('DuaModuleBody показывает пустое состояние', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: DuaModuleBody(
            childId: 'child-1',
            module: Module(
              id: 'dua',
              title: 'Азкары',
              order: 4,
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
