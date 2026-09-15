import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/models/lesson.dart';
import 'package:miftah/features/lessons/domain/models/lesson_content.dart';
import 'package:miftah/features/lessons/domain/models/module.dart';
import 'package:miftah/features/lessons/presentation/god_names_module_body.dart';
import 'package:miftah/features/progress/domain/models/progress.dart' as models;
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/theme/kids_ui.dart';

void main() {
  final module = Module(
    id: 'god_names',
    title: 'Имена Аллаха',
    order: 4,
    ageGroup: '6-9',
    lessons: [
      Lesson(
        id: 'GN-001',
        moduleId: 'god_names',
        title: 'Первые имена',
        order: 1,
        status: 'approved',
        content: const LessonContent(godNames: []),
      ),
      Lesson(
        id: 'GN-002',
        moduleId: 'god_names',
        title: 'Следующие имена',
        order: 2,
        status: 'approved',
        content: const LessonContent(godNames: []),
      ),
      Lesson(
        id: 'GN-003',
        moduleId: 'god_names',
        title: 'Ещё имена',
        order: 3,
        status: 'approved',
        content: const LessonContent(godNames: []),
      ),
    ],
  );

  final progressFirstDone = [
    models.Progress(
      id: 'prog-1',
      childId: 'child-42',
      lessonId: 'GN-001',
      completed: true,
      stars: 3,
      completedAt: DateTime(2026, 1, 1),
      lesson: const ProgressLesson(
        id: 'GN-001',
        title: 'Первые имена',
        moduleId: 'god_names',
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
            child: GodNamesModuleBody(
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

  testWidgets('GodNamesModuleBody показывает тропинку имён', (tester) async {
    await pumpPath(tester);

    expect(find.text('Имена Аллаха'), findsOneWidget);
    expect(find.text('1 из 3 уроков'), findsOneWidget);
    expect(find.text('Первые имена'), findsOneWidget);
    expect(find.text('Следующие имена'), findsOneWidget);
    expect(find.text('Ещё имена'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsWidgets);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
  });

  testWidgets('тап по текущему островку открывает диалог с KidsButton', (
    tester,
  ) async {
    final single = Module(
      id: 'god_names',
      title: 'Имена Аллаха',
      order: 4,
      ageGroup: '6-9',
      lessons: [module.lessons.first],
    );
    await pumpPath(tester, progressByLessonId: const {}, useModule: single);

    await tester.tap(find.byKey(const ValueKey('lesson-island-GN-001')));
    await tester.pump();

    expect(find.text('Первые имена'), findsNWidgets(2));
    expect(find.text('Готов начать урок?'), findsOneWidget);
    expect(find.byType(KidsButton), findsNWidgets(2));
    expect(find.text('Начать!'), findsOneWidget);
    expect(find.text('Позже'), findsOneWidget);
  });

  testWidgets('GodNamesModuleBody показывает пустое состояние', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: GodNamesModuleBody(
            childId: 'child-1',
            module: Module(
              id: 'god_names',
              title: 'Имена Аллаха',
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
