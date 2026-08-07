import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/models/lesson.dart';
import 'package:miftah/features/lessons/domain/models/lesson_content.dart';
import 'package:miftah/features/lessons/domain/models/module.dart';
import 'package:miftah/features/lessons/presentation/surahs_module_body.dart';
import 'package:miftah/features/progress/domain/models/progress.dart' as models;
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/theme/kids_ui.dart';

void main() {
  final module = Module(
    id: 'surahs',
    title: 'Короткие суры',
    order: 2,
    ageGroup: '6-9',
    lessons: [
      Lesson(
        id: 'SUR-001',
        moduleId: 'surahs',
        title: 'Сура Аль-Ихлас',
        order: 1,
        status: 'approved',
        content: const LessonContent(ayahs: []),
      ),
      Lesson(
        id: 'SUR-002',
        moduleId: 'surahs',
        title: 'Сура Аль-Фаляк',
        order: 2,
        status: 'approved',
        content: const LessonContent(ayahs: []),
      ),
      Lesson(
        id: 'SUR-003',
        moduleId: 'surahs',
        title: 'Сура Ан-Нас',
        order: 3,
        status: 'approved',
        content: const LessonContent(ayahs: []),
      ),
    ],
  );

  final progressFirstDone = [
    models.Progress(
      id: 'prog-1',
      childId: 'child-42',
      lessonId: 'SUR-001',
      completed: true,
      stars: 3,
      completedAt: DateTime(2026, 1, 1),
      lesson: const ProgressLesson(
        id: 'SUR-001',
        title: 'Сура Аль-Ихлас',
        moduleId: 'surahs',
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
            child: SurahsModuleBody(
              childId: 'child-42',
              module: useModule ?? module,
              progressByLessonId: map,
              totalPoints: 9,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('SurahsModuleBody показывает тропинку сур', (tester) async {
    await pumpPath(tester);

    expect(find.text('Короткие суры'), findsOneWidget);
    expect(find.text('1 из 3 уроков'), findsOneWidget);
    expect(find.text('Аль-Ихлас'), findsOneWidget);
    expect(find.text('Аль-Фаляк'), findsOneWidget);
    expect(find.text('Ан-Нас'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsWidgets);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
  });

  testWidgets('тап по текущей суре открывает диалог с KidsButton', (
    tester,
  ) async {
    final single = Module(
      id: 'surahs',
      title: 'Короткие суры',
      order: 2,
      ageGroup: '6-9',
      lessons: [module.lessons.first],
    );
    await pumpPath(tester, progressByLessonId: const {}, useModule: single);

    await tester.tap(find.byKey(const ValueKey('lesson-island-SUR-001')));
    await tester.pump();

    expect(find.text('Сура Аль-Ихлас'), findsOneWidget);
    expect(find.text('Готов начать урок?'), findsOneWidget);
    expect(find.byType(KidsButton), findsNWidgets(2));
    expect(find.text('Начать!'), findsOneWidget);
    expect(find.text('Позже'), findsOneWidget);
  });

  testWidgets('SurahsModuleBody показывает пустое состояние', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SurahsModuleBody(
            childId: 'child-1',
            module: Module(
              id: 'surahs',
              title: 'Короткие суры',
              order: 2,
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
