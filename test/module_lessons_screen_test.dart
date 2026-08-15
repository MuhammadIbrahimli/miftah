import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/models/lesson.dart';
import 'package:miftah/features/lessons/domain/models/lesson_content.dart';
import 'package:miftah/features/lessons/domain/models/module.dart';
import 'package:miftah/features/lessons/presentation/module_lessons_screen.dart';
import 'package:miftah/features/lessons/presentation/providers/lessons.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/features/profiles/presentation/providers/children_list.dart';
import 'package:miftah/features/progress/domain/models/progress.dart' as models;
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/features/progress/presentation/providers/progress.dart';
import 'package:miftah/shared/widgets/lesson_card.dart';

void main() {
  final sampleChildren = [
    Child(
      id: 'child-42',
      parentId: 1,
      name: 'Ахмад',
      age: 7,
      avatarId: 'boy_1',
      totalPoints: 12,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    ),
    Child(
      id: 'child-1',
      parentId: 1,
      name: 'Сара',
      age: 7,
      avatarId: 'girl_1',
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    ),
  ];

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
    Module(
      id: 'unknown',
      title: 'Другой модуль',
      order: 9,
      ageGroup: '6-9',
      lessons: [
        Lesson(
          id: 'x1',
          moduleId: 'unknown',
          title: 'Урок X',
          order: 1,
          status: 'approved',
          content: const LessonContent(),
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

  List<Override> overridesFor({
    required String childId,
    required List<Module> modules,
    List<models.Progress> progress = const [],
  }) {
    return [
      childrenListProvider.overrideWith(
        () => _FakeChildrenList(sampleChildren),
      ),
      lessonsProvider(childId).overrideWith(() => _FakeLessons(modules)),
      progressProvider(childId).overrideWith(() => _FakeProgress(progress)),
    ];
  }

  testWidgets('ModuleLessonsScreen алфавит показывает тропинку уроков', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overridesFor(childId: 'child-42', modules: sampleModules),
        child: const MaterialApp(
          home: TickerMode(
            enabled: false,
            child: ModuleLessonsScreen(
              childId: 'child-42',
              moduleId: 'alphabet',
            ),
          ),
        ),
      ),
    );

    await tester.pump();

    expect(find.text('Арабский алфавит'), findsOneWidget);
    expect(find.text('Буква Алиф'), findsOneWidget);
    expect(find.text('Сура Аль-Ихлас'), findsNothing);
    expect(find.byType(LessonCard), findsNothing);
    expect(find.text('0 из 2 уроков'), findsOneWidget);
  });

  testWidgets('ModuleLessonsScreen алфавит показывает прогресс уроков', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overridesFor(
          childId: 'child-42',
          modules: sampleModules,
          progress: sampleProgress,
        ),
        child: const MaterialApp(
          home: TickerMode(
            enabled: false,
            child: ModuleLessonsScreen(
              childId: 'child-42',
              moduleId: 'alphabet',
            ),
          ),
        ),
      ),
    );

    await tester.pump();

    expect(find.text('1 из 2 уроков'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsWidgets);
  });

  testWidgets('ModuleLessonsScreen показывает пустое состояние алфавита', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overridesFor(
          childId: 'child-1',
          modules: [
            const Module(
              id: 'alphabet',
              title: 'Арабский алфавит',
              order: 1,
              ageGroup: '6-9',
              lessons: [],
            ),
          ],
        ),
        child: const MaterialApp(
          home: ModuleLessonsScreen(childId: 'child-1', moduleId: 'alphabet'),
        ),
      ),
    );

    await tester.pump();

    expect(find.text('В этом модуле пока нет уроков'), findsOneWidget);
  });

  testWidgets('ModuleLessonsScreen generic модуль использует LessonCard', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overridesFor(childId: 'child-42', modules: sampleModules),
        child: const MaterialApp(
          home: ModuleLessonsScreen(childId: 'child-42', moduleId: 'unknown'),
        ),
      ),
    );

    await tester.pump();

    expect(find.text('Другой модуль'), findsOneWidget);
    expect(find.text('1. Урок X'), findsOneWidget);
    expect(find.byType(LessonCard), findsOneWidget);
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

class _FakeChildrenList extends ChildrenList {
  _FakeChildrenList(this.children);

  final List<Child> children;

  @override
  Future<List<Child>> build() async => children;
}
