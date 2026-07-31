import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/network/api_client.dart';
import 'package:miftah/features/lessons/domain/models/lesson.dart';
import 'package:miftah/features/lessons/domain/models/lesson_content.dart';
import 'package:miftah/features/lessons/domain/models/story_scene.dart';
import 'package:miftah/features/lessons/presentation/providers/lesson_detail.dart';
import 'package:miftah/features/lessons/presentation/story_lesson_screen.dart';
import 'package:miftah/features/progress/data/progress_repository.dart';
import 'package:miftah/features/progress/domain/models/progress.dart';
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/features/progress/domain/models/save_progress_result.dart';

void main() {
  final sampleLesson = Lesson(
    id: 'nuh-ark',
    moduleId: 'prophets',
    title: 'Нух и ковчег',
    order: 1,
    status: 'approved',
    content: LessonContent(
      storyScenes: [
        StoryScene(
          id: 'nuh-1',
          lessonId: 'nuh-ark',
          sceneOrder: 1,
          textRu: 'Нух мир ему строил ковчег.',
          illustrationRef: 'illustrations/nuh-1.png',
          audioFile: 'audio/nuh-1.mp3',
        ),
        StoryScene(
          id: 'nuh-2',
          lessonId: 'nuh-ark',
          sceneOrder: 2,
          textRu: 'Животные вошли в ковчег попарно.',
          illustrationRef: 'illustrations/nuh-2.png',
          audioFile: 'audio/nuh-2.mp3',
        ),
      ],
    ),
  );

  Widget app(Widget home) {
    return MaterialApp(
      theme: ThemeData(
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
      ),
      home: home,
    );
  }

  List<Override> overrides({ProgressRepository? progressRepository}) {
    return [
      lessonDetailProvider(
        'nuh-ark',
      ).overrideWith(() => _FakeLessonDetail(sampleLesson)),
      if (progressRepository != null)
        progressRepositoryProvider.overrideWithValue(progressRepository),
    ];
  }

  testWidgets('StoryLessonScreen показывает сцену и кнопку Далее', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: app(
          const StoryLessonScreen(childId: 'child-1', lessonId: 'nuh-ark'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Нух и ковчег'), findsOneWidget);
    expect(find.text('Страница 1 из 2'), findsOneWidget);
    expect(find.text('Нух мир ему строил ковчег.'), findsOneWidget);
    expect(find.text('Далее'), findsOneWidget);
    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
  });

  testWidgets('StoryLessonScreen на последней сцене показывает Завершить', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: app(
          const StoryLessonScreen(childId: 'child-1', lessonId: 'nuh-ark'),
        ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('Далее'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Страница 2 из 2'), findsOneWidget);
    expect(find.text('Животные вошли в ковчег попарно.'), findsOneWidget);
    expect(find.text('Завершить'), findsOneWidget);
  });

  testWidgets('StoryLessonScreen сохраняет прогресс и показывает результат', (
    tester,
  ) async {
    final fakeProgress = _FakeProgressRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(progressRepository: fakeProgress),
        child: app(
          const StoryLessonScreen(childId: 'child-1', lessonId: 'nuh-ark'),
        ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('Далее'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('Завершить'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(fakeProgress.calls, 1);
    expect(fakeProgress.lastChildId, 'child-1');
    expect(fakeProgress.lastLessonId, 'nuh-ark');
    expect(fakeProgress.lastStars, 3);
    expect(find.text('Урок пройден!'), findsOneWidget);
    expect(find.text('Ты заработал 3 звезды'), findsOneWidget);
    expect(find.text('Вернуться к урокам'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
  });

  testWidgets('StoryLessonScreen показывает пустое состояние без сцен', (
    tester,
  ) async {
    final emptyLesson = Lesson(
      id: 'empty',
      moduleId: 'prophets',
      title: 'Пустой урок',
      order: 1,
      status: 'approved',
      content: const LessonContent(storyScenes: []),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lessonDetailProvider(
            'empty',
          ).overrideWith(() => _FakeLessonDetail(emptyLesson)),
        ],
        child: app(
          const StoryLessonScreen(childId: 'child-1', lessonId: 'empty'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('В этом уроке пока нет сцен'), findsOneWidget);
  });

  testWidgets('StoryLessonScreen показывает длинный текст сцены целиком', (
    tester,
  ) async {
    const longText =
        'Даже имея огромное царство, Сулейман оставался скромным рабом Аллаха. '
        'Настоящее богатство — благодарность и ум. Он учил людей быть добрыми '
        'и справедливыми, помнить о Творце в радости и в трудностях.';

    final longLesson = Lesson(
      id: 'long-story',
      moduleId: 'prophets',
      title: 'Сулейман',
      order: 1,
      status: 'approved',
      content: LessonContent(
        storyScenes: [
          StoryScene(
            id: 's1',
            lessonId: 'long-story',
            sceneOrder: 1,
            textRu: longText,
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lessonDetailProvider(
            'long-story',
          ).overrideWith(() => _FakeLessonDetail(longLesson)),
        ],
        child: app(
          const StoryLessonScreen(childId: 'child-1', lessonId: 'long-story'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.textContaining('Даже имея огромное царство'), findsOneWidget);
    expect(find.textContaining('благодарность и ум'), findsOneWidget);
    expect(find.text('Завершить'), findsOneWidget);
  });
}

class _FakeLessonDetail extends LessonDetail {
  _FakeLessonDetail(this.lesson);

  final Lesson lesson;

  @override
  Future<Lesson> build(String lessonId) async => lesson;
}

class _FakeProgressRepository extends ProgressRepository {
  _FakeProgressRepository() : super(apiClient: _UnusedApiClient());

  int calls = 0;
  String? lastChildId;
  String? lastLessonId;
  int? lastStars;

  @override
  Future<SaveProgressResult> saveProgress({
    required String childId,
    required String lessonId,
    required int stars,
  }) async {
    calls += 1;
    lastChildId = childId;
    lastLessonId = lessonId;
    lastStars = stars;
    return SaveProgressResult(
      progress: Progress(
        id: 'progress-1',
        childId: childId,
        lessonId: lessonId,
        completed: true,
        stars: stars,
        completedAt: DateTime.utc(2026, 7, 28),
        lesson: ProgressLesson(
          id: lessonId,
          title: 'Нух и ковчег',
          moduleId: 'prophets',
          order: 1,
        ),
        updatedAt: DateTime.utc(2026, 7, 28),
      ),
    );
  }
}

/// Заглушка [ApiClient] — не вызывается в fake-репозитории.
class _UnusedApiClient extends ApiClient {
  _UnusedApiClient() : super(secureStorage: const FlutterSecureStorage());
}
