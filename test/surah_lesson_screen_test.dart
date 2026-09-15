import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/database/app_database.dart';
import 'package:miftah/core/feedback/ui_feedback.dart';
import 'package:miftah/core/network/api_client.dart';
import 'package:miftah/features/lessons/data/srs_queue_store.dart';
import 'package:miftah/features/lessons/domain/models/ayah.dart';
import 'package:miftah/features/lessons/domain/models/lesson.dart';
import 'package:miftah/features/lessons/domain/models/lesson_content.dart';
import 'package:miftah/features/lessons/presentation/providers/lesson_detail.dart';
import 'package:miftah/features/lessons/presentation/surah_lesson_screen.dart';
import 'package:miftah/features/progress/data/progress_repository.dart';
import 'package:miftah/features/progress/domain/models/progress.dart';
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/features/progress/domain/models/save_progress_result.dart';
import 'package:miftah/features/recitation/data/on_device_whisper_service.dart';
import 'package:miftah/features/recitation/data/quran_model_manager.dart';
import 'package:miftah/features/recitation/data/recitation_audio_recorder.dart';
import 'package:miftah/features/recitation/data/recitation_providers.dart';
import 'package:miftah/features/recitation/data/recitation_repository.dart';
import 'package:miftah/features/recitation/domain/models/recitation_check_result.dart';
import 'package:miftah/features/recitation/domain/models/recitation_word.dart';
import 'package:miftah/features/recitation/presentation/widgets/recitation_highlighted_text.dart';

void main() {
  final sampleLesson = Lesson(
    id: 'ikhlas',
    moduleId: 'surahs',
    title: 'Сура Аль-Ихлас',
    order: 1,
    status: 'approved',
    content: LessonContent(
      ayahs: [
        Ayah(
          id: 'ikhlas-1',
          lessonId: 'ikhlas',
          ayahNumber: 1,
          arabicText: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
          transliteration: 'Qul huwa Allahu ahad',
          translationRu: 'Скажи: «Он — Аллах Единый',
          audioFile: 'audio/ikhlas.mp3',
          audioStartMs: 0,
          audioEndMs: 3000,
        ),
        Ayah(
          id: 'ikhlas-2',
          lessonId: 'ikhlas',
          ayahNumber: 2,
          arabicText: 'اللَّهُ الصَّمَدُ',
          transliteration: 'Allahu as-samad',
          translationRu: 'Аллах Самодостаточный',
          audioFile: 'audio/ikhlas.mp3',
          audioStartMs: 3000,
          audioEndMs: 6000,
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

  List<Override> overrides({
    ProgressRepository? progressRepository,
    List<Override> extra = const [],
  }) {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    return [
      lessonDetailProvider(
        'ikhlas',
      ).overrideWith(() => _FakeLessonDetail(sampleLesson)),
      uiFeedbackProvider.overrideWithValue(UiFeedback(soundEnabled: false)),
      srsQueueStoreProvider.overrideWithValue(SrsQueueStore(db)),
      if (progressRepository != null)
        progressRepositoryProvider.overrideWithValue(progressRepository),
      ...extra,
    ];
  }

  Future<void> completeListenCheckpoint(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('listen_again_checkpoint')),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Послушать'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Я слушал'));
    await tester.pumpAndSettle();
  }

  testWidgets('SurahLessonScreen показывает аяты и кнопку Страница прочитана', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: app(
          const SurahLessonScreen(childId: 'child-1', lessonId: 'ikhlas'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Сура Аль-Ихлас'), findsOneWidget);
    expect(find.text('2 аята'), findsOneWidget);
    expect(find.text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('قُلْ هُوَ اللَّهُ أَحَدٌ'), findsOneWidget);
    expect(find.text('Qul huwa Allahu ahad'), findsOneWidget);
    expect(find.text('Скажи: «Он — Аллах Единый'), findsOneWidget);
    expect(find.text('Страница прочитана'), findsOneWidget);
    expect(find.text('Прослушай ещё раз'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsWidgets);
    expect(find.byIcon(Icons.mic_rounded), findsNWidgets(2));
    expect(find.byIcon(Icons.visibility_rounded), findsOneWidget);
    expect(find.byKey(const ValueKey('surah_star_progress')), findsOneWidget);
    expect(find.byKey(const ValueKey('surah_loop_button')), findsOneWidget);
    expect(find.byKey(const ValueKey('surah_speed_button')), findsOneWidget);
    expect(find.text('1.0×'), findsOneWidget);
  });

  testWidgets('SurahLessonScreen прячет текст неактивных аятов', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: app(
          const SurahLessonScreen(childId: 'child-1', lessonId: 'ikhlas'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('قُلْ هُوَ اللَّهُ أَحَدٌ'), findsOneWidget);
    expect(find.text('اللَّهُ الصَّمَدُ'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('hide_mode_toggle')));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.visibility_off_rounded), findsOneWidget);
    expect(find.text('قُلْ هُوَ اللَّهُ أَحَدٌ'), findsOneWidget);
    expect(find.text('اللَّهُ الصَّمَدُ'), findsNothing);
    expect(find.text('Allahu as-samad'), findsNothing);
    expect(find.text('• • • • •'), findsOneWidget);
  });

  testWidgets('SurahLessonScreen переключает скорость эталона', (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: app(
          const SurahLessonScreen(childId: 'child-1', lessonId: 'ikhlas'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('surah_speed_button')));
    await tester.pumpAndSettle();
    expect(find.text('0.75×'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('surah_speed_button')));
    await tester.pumpAndSettle();
    expect(find.text('1.0×'), findsOneWidget);
  });

  testWidgets('SurahLessonScreen проверяет чтение в карточке аята', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(
          extra: [
            quranModelManagerProvider.overrideWithValue(_FakeModelManager()),
            recitationAudioRecorderProvider.overrideWithValue(_FakeRecorder()),
            onDeviceWhisperServiceProvider.overrideWithValue(
              OnDeviceWhisperService(
                modelManager: _FakeModelManager(),
                transcriber: ({required audioPath, required modelPath}) async =>
                    'قل هو الله احد',
              ),
            ),
            recitationRepositoryProvider.overrideWithValue(_FakeRepository()),
          ],
        ),
        child: app(
          const SurahLessonScreen(childId: 'child-1', lessonId: 'ikhlas'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final mic = find.byKey(const ValueKey('recitation_check_ikhlas-1'));
    await tester.tap(mic);
    await tester.pump();
    expect(
      find.text('Читай аят. Нажми ещё раз, когда закончишь'),
      findsOneWidget,
    );

    await tester.tap(mic);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Молодец! Всё верно'), findsOneWidget);
    expect(find.byType(RecitationHighlightedText), findsOneWidget);
    expect(find.text('قُلْ'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsWidgets);
  });

  testWidgets('SurahLessonScreen без квиза сохраняет максимум 1★', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final fakeProgress = _FakeProgressRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(progressRepository: fakeProgress),
        child: app(
          const SurahLessonScreen(childId: 'child-1', lessonId: 'ikhlas'),
        ),
      ),
    );

    await tester.pumpAndSettle();
    await completeListenCheckpoint(tester);
    await tester.tap(find.text('Страница прочитана'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 400));

    expect(fakeProgress.calls, 1);
    expect(fakeProgress.lastChildId, 'child-1');
    expect(fakeProgress.lastLessonId, 'ikhlas');
    expect(fakeProgress.lastStars, 1);
    expect(find.text('Страница открыта!'), findsOneWidget);
    expect(find.text('К главам'), findsOneWidget);
  });

  testWidgets('SurahLessonScreen показывает пустое состояние без аятов', (
    tester,
  ) async {
    final emptyLesson = Lesson(
      id: 'empty',
      moduleId: 'surahs',
      title: 'Пустой урок',
      order: 1,
      status: 'approved',
      content: const LessonContent(ayahs: []),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lessonDetailProvider(
            'empty',
          ).overrideWith(() => _FakeLessonDetail(emptyLesson)),
          uiFeedbackProvider.overrideWithValue(UiFeedback(soundEnabled: false)),
        ],
        child: app(
          const SurahLessonScreen(childId: 'child-1', lessonId: 'empty'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('В этом уроке пока нет аятов'), findsOneWidget);
    expect(find.byKey(const ValueKey('surah_star_progress')), findsNothing);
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
          title: 'Сура Аль-Ихлас',
          moduleId: 'surahs',
          order: 1,
        ),
        updatedAt: DateTime.utc(2026, 7, 28),
      ),
    );
  }
}

class _UnusedApiClient extends ApiClient {
  _UnusedApiClient() : super(secureStorage: const FlutterSecureStorage());
}

class _FakeModelManager extends QuranModelManager {
  _FakeModelManager()
    : super(
        apiClient: ApiClient(secureStorage: const FlutterSecureStorage()),
        minModelBytes: 1,
      );

  @override
  Future<bool> isModelDownloaded() async => true;

  @override
  Future<String> localModelPath() async => '/tmp/model.bin';
}

class _FakeRecorder extends RecitationAudioRecorder {
  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<String> start() async => '/tmp/recitation.wav';

  @override
  Future<String?> stop() async => '/tmp/recitation.wav';

  @override
  Future<void> cancel() async {}
}

class _FakeRepository extends RecitationRepository {
  _FakeRepository()
    : super(apiClient: ApiClient(secureStorage: const FlutterSecureStorage()));

  @override
  Future<RecitationCheckResult> check({
    required String ayahId,
    required String transcribedText,
  }) async {
    return const RecitationCheckResult(
      overallCorrect: true,
      similarityScore: 1,
      words: [
        RecitationWord(
          position: 0,
          expected: 'قُلْ',
          status: RecitationWordStatus.correct,
        ),
      ],
    );
  }
}
