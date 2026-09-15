import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:miftah/core/database/app_database.dart';
import 'package:miftah/core/feedback/ui_feedback.dart';
import 'package:miftah/core/network/api_client.dart';
import 'package:miftah/features/lessons/data/chapter_progress_store.dart';
import 'package:miftah/features/lessons/data/srs_queue_store.dart';
import 'package:miftah/features/lessons/domain/models/lesson.dart';
import 'package:miftah/features/lessons/domain/models/lesson_content.dart';
import 'package:miftah/features/lessons/domain/models/story_block.dart';
import 'package:miftah/features/lessons/domain/models/story_chapter.dart';
import 'package:miftah/features/lessons/presentation/providers/lesson_detail.dart';
import 'package:miftah/features/lessons/presentation/story_lesson_screen.dart';
import 'package:miftah/features/lessons/presentation/widgets/story_book/story_book_audio.dart';
import 'package:miftah/features/progress/data/progress_repository.dart';
import 'package:miftah/features/progress/domain/models/progress.dart';
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/features/progress/domain/models/save_progress_result.dart';
import 'package:miftah/theme/kids_ui.dart';

void main() {
  final sampleLesson = Lesson(
    id: 'nuh-ark',
    moduleId: 'prophets',
    title: 'Нух и ковчег',
    order: 1,
    status: 'approved',
    content: LessonContent(
      storyChapters: [
        StoryChapter(
          id: 'nuh-1',
          lessonId: 'nuh-ark',
          title: 'Глава 1',
          order: 1,
          blocks: const [
            StoryBlock(
              id: 'nuh-1-txt',
              chapterId: 'nuh-1',
              order: 1,
              blockType: StoryBlockType.text,
              textContent: 'Нух мир ему строил ковчег.',
            ),
          ],
        ),
        StoryChapter(
          id: 'nuh-2',
          lessonId: 'nuh-ark',
          title: 'Глава 2',
          order: 2,
          blocks: const [
            StoryBlock(
              id: 'nuh-2-txt',
              chapterId: 'nuh-2',
              order: 1,
              blockType: StoryBlockType.text,
              textContent: 'Животные вошли в ковчег попарно.',
            ),
          ],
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
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    return [
      lessonDetailProvider(
        'nuh-ark',
      ).overrideWith(() => _FakeLessonDetail(sampleLesson)),
      chapterProgressStoreProvider.overrideWithValue(
        _FakeChapterProgressStore({}),
      ),
      uiFeedbackProvider.overrideWithValue(UiFeedback(soundEnabled: false)),
      srsQueueStoreProvider.overrideWithValue(SrsQueueStore(db)),
      readChaptersProvider((
        childId: 'child-1',
        lessonId: 'nuh-ark',
      )).overrideWith((ref) async => <String>{}),
      if (progressRepository != null)
        progressRepositoryProvider.overrideWithValue(progressRepository),
    ];
  }

  Future<void> goToNextChapterViaDots(WidgetTester tester) async {
    final dots = find.byType(KidsPageDots);
    final detectors = find.descendant(
      of: dots,
      matching: find.byType(GestureDetector),
    );
    expect(detectors, findsAtLeastNWidgets(2));
    await tester.tap(detectors.at(1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 550));
    await tester.pumpAndSettle();
  }

  testWidgets('StoryLessonScreen открывает первую главу как страницу книги', (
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
    expect(find.text('Глава 1'), findsOneWidget);
    expect(find.text('Нух мир ему строил ковчег.'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('Далее'), findsNothing);
    expect(find.byType(KidsPageDots), findsOneWidget);
  });

  testWidgets('StoryLessonScreen перелистывание открывает следующую главу', (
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
    await goToNextChapterViaDots(tester);
    await tester.pumpAndSettle();

    expect(find.text('Глава 2'), findsOneWidget);
    expect(find.text('Животные вошли в ковчег попарно.'), findsOneWidget);
    expect(find.text('2/2'), findsOneWidget);
    expect(find.text('Завершить историю'), findsOneWidget);
  });

  testWidgets('StoryLessonScreen сохраняет прогресс при Завершить', (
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
    await goToNextChapterViaDots(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Завершить историю'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(fakeProgress.calls, 1);
    expect(fakeProgress.lastChildId, 'child-1');
    expect(fakeProgress.lastLessonId, 'nuh-ark');
    expect(fakeProgress.lastStars, 1);
    expect(find.text('Страница открыта!'), findsOneWidget);
  });

  testWidgets('StoryLessonScreen показывает пустое состояние без глав', (
    tester,
  ) async {
    final emptyLesson = Lesson(
      id: 'empty',
      moduleId: 'prophets',
      title: 'Пустой урок',
      order: 1,
      status: 'approved',
      content: const LessonContent(storyChapters: []),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lessonDetailProvider(
            'empty',
          ).overrideWith(() => _FakeLessonDetail(emptyLesson)),
          chapterProgressStoreProvider.overrideWithValue(
            _FakeChapterProgressStore({}),
          ),
          readChaptersProvider((
            childId: 'child-1',
            lessonId: 'empty',
          )).overrideWith((ref) async => <String>{}),
        ],
        child: app(
          const StoryLessonScreen(childId: 'child-1', lessonId: 'empty'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('В этом уроке пока нет глав'), findsOneWidget);
  });

  testWidgets('StoryLessonScreen показывает компактное Послушать', (
    tester,
  ) async {
    final withAudio = Lesson(
      id: 'nuh-ark',
      moduleId: 'prophets',
      title: 'Нух и ковчег',
      order: 1,
      status: 'approved',
      content: LessonContent(
        storyChapters: [
          StoryChapter(
            id: 'nuh-1',
            lessonId: 'nuh-ark',
            title: 'Глава 1',
            order: 1,
            audioFile: 'https://example.com/stub.mp3',
            blocks: const [
              StoryBlock(
                id: 'nuh-1-txt',
                chapterId: 'nuh-1',
                order: 1,
                blockType: StoryBlockType.text,
                textContent: 'Нух мир ему строил ковчег.',
              ),
            ],
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lessonDetailProvider(
            'nuh-ark',
          ).overrideWith(() => _FakeLessonDetail(withAudio)),
          chapterProgressStoreProvider.overrideWithValue(
            _FakeChapterProgressStore({}),
          ),
          readChaptersProvider((
            childId: 'child-1',
            lessonId: 'nuh-ark',
          )).overrideWith((ref) async => <String>{}),
        ],
        child: app(
          const StoryLessonScreen(childId: 'child-1', lessonId: 'nuh-ark'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Послушать'), findsOneWidget);
    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
    expect(find.byType(Slider), findsNothing);
    expect(find.text('Показать озвучку'), findsNothing);
  });

  testWidgets('StoryBookAudioControl скрывает озвучку по крестику', (
    tester,
  ) async {
    final player = AudioPlayer();
    addTearDown(player.dispose);

    var started = true;
    var dismissed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return StoryBookAudioControl(
                isPlaying: false,
                hasStarted: started,
                audioPlayer: player,
                onToggle: () {},
                onDismiss: () => setState(() {
                  started = false;
                  dismissed = true;
                }),
              );
            },
          ),
        ),
      ),
    );

    expect(find.byType(Slider), findsOneWidget);
    await tester.tap(find.byTooltip('Скрыть озвучку'));
    await tester.pumpAndSettle();

    expect(dismissed, isTrue);
    expect(find.text('Послушать'), findsOneWidget);
    expect(find.byType(Slider), findsNothing);
  });

  testWidgets('короткий текст позволяет свайп после layout', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: app(
          const StoryLessonScreen(childId: 'child-1', lessonId: 'nuh-ark'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await goToNextChapterViaDots(tester);
    await tester.pumpAndSettle();

    expect(find.text('Глава 2'), findsOneWidget);
  });

  testWidgets(
    'длинный текст с аудио: свайп после долистывания без озвучки',
    (tester) async {
      tester.view.physicalSize = const Size(390, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final longLesson = Lesson(
        id: 'nuh-ark',
        moduleId: 'prophets',
        title: 'Нух и ковчег',
        order: 1,
        status: 'approved',
        content: LessonContent(
          storyChapters: [
            StoryChapter(
              id: 'nuh-1',
              lessonId: 'nuh-ark',
              title: 'Глава 1',
              order: 1,
              audioFile: 'https://example.com/stub.mp3',
              blocks: [
                StoryBlock(
                  id: 'nuh-1-txt',
                  chapterId: 'nuh-1',
                  order: 1,
                  blockType: StoryBlockType.text,
                  textContent: List.filled(
                    40,
                    'Длинная строка истории. ',
                  ).join(),
                ),
              ],
            ),
            StoryChapter(
              id: 'nuh-2',
              lessonId: 'nuh-ark',
              title: 'Глава 2',
              order: 2,
              blocks: const [
                StoryBlock(
                  id: 'nuh-2-txt',
                  chapterId: 'nuh-2',
                  order: 1,
                  blockType: StoryBlockType.text,
                  textContent: 'Конец.',
                ),
              ],
            ),
          ],
        ),
      );

      final db = AppDatabase.forExecutor(NativeDatabase.memory());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            lessonDetailProvider(
              'nuh-ark',
            ).overrideWith(() => _FakeLessonDetail(longLesson)),
            chapterProgressStoreProvider.overrideWithValue(
              _FakeChapterProgressStore({}),
            ),
            uiFeedbackProvider.overrideWithValue(
              UiFeedback(soundEnabled: false),
            ),
            srsQueueStoreProvider.overrideWithValue(SrsQueueStore(db)),
            readChaptersProvider((
              childId: 'child-1',
              lessonId: 'nuh-ark',
            )).overrideWith((ref) async => <String>{}),
          ],
          child: app(
            const StoryLessonScreen(childId: 'child-1', lessonId: 'nuh-ark'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await goToNextChapterViaDots(tester);
      await tester.pumpAndSettle();
      expect(find.text('Глава 1'), findsOneWidget);

      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -2500),
      );
      await tester.pumpAndSettle();

      await goToNextChapterViaDots(tester);
      await tester.pumpAndSettle();
      expect(find.text('Глава 2'), findsOneWidget);
    },
  );
}

class _FakeLessonDetail extends LessonDetail {
  _FakeLessonDetail(this.lesson);

  final Lesson lesson;

  @override
  Future<Lesson> build(String lessonId) async => lesson;
}

class _FakeChapterProgressStore extends ChapterProgressStore {
  _FakeChapterProgressStore(this._read);

  final Set<String> _read;

  @override
  Future<Set<String>> readChapters({
    required String childId,
    required String lessonId,
  }) async => Set<String>.from(_read);

  @override
  Future<Set<String>> markRead({
    required String childId,
    required String lessonId,
    required String chapterId,
  }) async {
    _read.add(chapterId);
    return Set<String>.from(_read);
  }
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
