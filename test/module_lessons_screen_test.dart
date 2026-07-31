import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/models/lesson.dart';
import 'package:miftah/features/lessons/domain/models/lesson_content.dart';
import 'package:miftah/features/lessons/domain/models/module.dart';
import 'package:miftah/features/lessons/presentation/module_lessons_screen.dart';
import 'package:miftah/features/lessons/presentation/providers/lessons.dart';
import 'package:miftah/features/progress/domain/models/progress.dart' as models;
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/features/progress/presentation/providers/progress.dart';
import 'package:miftah/shared/widgets/lesson_card.dart';

void main() {
  final sampleModules = [
    Module(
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
          content: const LessonContent(letters: []),
        ),
        Lesson(
          id: 'ba',
          moduleId: 'alphabet',
          title: 'Буква Ба',
          order: 2,
          status: 'approved',
          content: const LessonContent(letters: []),
        ),
      ],
    ),
    Module(
      id: 'surahs',
      title: 'Короткие суры',
      order: 2,
      ageGroup: '6-9',
      lessons: [
        Lesson(
          id: 'ikhlas',
          moduleId: 'surahs',
          title: 'Сура Аль-Ихлас',
          order: 1,
          status: 'approved',
          content: const LessonContent(ayahs: []),
        ),
      ],
    ),
  ];

  final sampleProgress = [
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

  testWidgets('ModuleLessonsScreen показывает только уроки модуля', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lessonsProvider(
            'child-42',
          ).overrideWith(() => _FakeLessons(sampleModules)),
          progressProvider(
            'child-42',
          ).overrideWith(() => _FakeProgress(const [])),
        ],
        child: const MaterialApp(
          home: ModuleLessonsScreen(childId: 'child-42', moduleId: 'alphabet'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Арабский алфавит'), findsOneWidget);
    expect(find.text('1. Буква Алиф'), findsOneWidget);
    expect(find.text('2. Буква Ба'), findsOneWidget);
    expect(find.text('Сура Аль-Ихлас'), findsNothing);
    expect(find.byType(LessonCard), findsNWidgets(2));
    expect(find.text('Продолжить'), findsOneWidget);
  });

  testWidgets('ModuleLessonsScreen показывает звёзды у пройденного урока', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lessonsProvider(
            'child-42',
          ).overrideWith(() => _FakeLessons(sampleModules)),
          progressProvider(
            'child-42',
          ).overrideWith(() => _FakeProgress(sampleProgress)),
        ],
        child: const MaterialApp(
          home: ModuleLessonsScreen(childId: 'child-42', moduleId: 'alphabet'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
    expect(find.text('1. Буква Алиф'), findsOneWidget);
    expect(find.text('Продолжить'), findsOneWidget);
  });

  testWidgets('ModuleLessonsScreen показывает пустое состояние', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lessonsProvider('child-1').overrideWith(
            () => _FakeLessons([
              const Module(
                id: 'alphabet',
                title: 'Арабский алфавит',
                order: 1,
                ageGroup: '6-9',
                lessons: [],
              ),
            ]),
          ),
          progressProvider(
            'child-1',
          ).overrideWith(() => _FakeProgress(const [])),
        ],
        child: const MaterialApp(
          home: ModuleLessonsScreen(childId: 'child-1', moduleId: 'alphabet'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('В этом модуле пока нет уроков'), findsOneWidget);
  });
}

class _FakeLessons extends Lessons {
  _FakeLessons(this.modules);

  final List<Module> modules;

  @override
  Future<List<Module>> build(String childId) async => modules;
}

class _FakeProgress extends Progress {
  _FakeProgress(this.items);

  final List<models.Progress> items;

  @override
  Future<List<models.Progress>> build(String childId) async => items;
}
