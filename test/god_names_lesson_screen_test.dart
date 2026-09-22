import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/database/app_database.dart';
import 'package:miftah/core/feedback/ui_feedback.dart';
import 'package:miftah/core/network/api_client.dart';
import 'package:miftah/features/lessons/data/srs_queue_store.dart';
import 'package:miftah/features/lessons/domain/models/god_name.dart';
import 'package:miftah/features/lessons/domain/models/lesson.dart';
import 'package:miftah/features/lessons/domain/models/lesson_content.dart';
import 'package:miftah/features/lessons/presentation/god_names_lesson_screen.dart';
import 'package:miftah/features/lessons/presentation/providers/lesson_detail.dart';
import 'package:miftah/features/progress/data/progress_repository.dart';
import 'package:miftah/features/progress/domain/models/progress.dart';
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/features/progress/domain/models/save_progress_result.dart';
import 'package:miftah/features/progress/presentation/providers/progress.dart'
    as providers;

void main() {
  final sampleLesson = Lesson(
    id: 'names-1',
    moduleId: 'god_names',
    title: 'Первые имена',
    order: 1,
    status: 'approved',
    content: LessonContent(
      godNames: [
        GodName(
          id: 'name-1',
          lessonId: 'names-1',
          title: 'Ар-Рахман',
          arabicText: 'الرَّحْمَٰنُ',
          transliteration: 'Ar-Rahman',
          translationRu: 'Милостивый',
          literalTranslationRu: 'Милостивый',
          explanationRu: 'Аллах проявляет милость ко всем Своим творениям.',
          audioFile: 'audio/name-1.mp3',
          translationAudioFile: 'audio/name-1-ru.mp3',
        ),
        GodName(
          id: 'name-2',
          lessonId: 'names-1',
          title: 'Ар-Рахим',
          arabicText: 'الرَّحِيمُ',
          transliteration: 'Ar-Rahim',
          translationRu: 'Милосердный',
          literalTranslationRu: 'Милосердный',
          explanationRu: 'Аллах милостив к Своим творениям.',
          audioFile: 'audio/name-2.mp3',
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
        'names-1',
      ).overrideWith(() => _FakeLessonDetail(sampleLesson)),
      uiFeedbackProvider.overrideWithValue(UiFeedback(soundEnabled: false)),
      srsQueueStoreProvider.overrideWithValue(SrsQueueStore(db)),
      providers
          .progressProvider('child-1')
          .overrideWith(() => _FakeLessonProgress()),
      if (progressRepository != null)
        progressRepositoryProvider.overrideWithValue(progressRepository),
    ];
  }

  Future<void> openRecap(WidgetTester tester) async {
    await tester.tap(find.text('Открыть объяснение'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Следующая страница'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Открыть объяснение'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Следующая страница'));
    await tester.pumpAndSettle();
  }

  Future<void> completeListenCheckpoint(WidgetTester tester) async {
    await openRecap(tester);
    expect(
      find.byKey(const ValueKey('listen_again_checkpoint')),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Послушать'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Я слушал'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'GodNamesLessonScreen требует открыть объяснение на первом прохождении',
    (tester) async {
      tester.view.physicalSize = const Size(400, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides(),
          child: app(
            const GodNamesLessonScreen(
              childId: 'child-1',
              lessonId: 'names-1',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Первые имена'), findsOneWidget);
      expect(find.text('Страница 1 из 2'), findsOneWidget);
      expect(find.text('Ар-Рахман'), findsOneWidget);
      expect(find.text('الرَّحْمَٰنُ'), findsOneWidget);
      expect(find.text('Милостивый'), findsOneWidget);
      expect(find.byKey(const ValueKey('god-name-audio-name-1')), findsOneWidget);
      expect(find.text('Открыть объяснение'), findsOneWidget);
      expect(
        find.text('Открой объяснение, чтобы продолжить'),
        findsOneWidget,
      );

      await tester.tap(find.text('Открыть объяснение'));
      await tester.pumpAndSettle();
      expect(
        find.text('Аллах проявляет милость ко всем Своим творениям.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('god-name-translation-audio-name-1')),
        findsOneWidget,
      );

      await tester.tap(find.text('Следующая страница'));
      await tester.pumpAndSettle();
      expect(find.text('Ар-Рахим'), findsOneWidget);
      expect(find.byIcon(Icons.volume_up_rounded), findsWidgets);

      await tester.tap(find.text('Следующая страница'));
      await tester.pumpAndSettle();
      expect(find.text('Разворот главы'), findsWidgets);
      expect(find.text('Прослушай ещё раз'), findsOneWidget);
    },
  );

  testWidgets('GodNamesLessonScreen завершает главу после спокойного повторения', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final fakeProgress = _FakeProgressRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(progressRepository: fakeProgress),
        child: app(
          const GodNamesLessonScreen(childId: 'child-1', lessonId: 'names-1'),
        ),
      ),
    );

    await tester.pumpAndSettle();
    await completeListenCheckpoint(tester);
    await tester.tap(find.text('Завершить главу'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 400));

    expect(fakeProgress.calls, 1);
    expect(fakeProgress.lastChildId, 'child-1');
    expect(fakeProgress.lastLessonId, 'names-1');
    expect(fakeProgress.lastStars, 1);
    expect(find.text('Страница открыта!'), findsOneWidget);
    expect(find.text('К главам'), findsOneWidget);
  });

  testWidgets('GodNamesLessonScreen показывает пустое состояние без имён', (
    tester,
  ) async {
    final emptyLesson = Lesson(
      id: 'empty',
      moduleId: 'god_names',
      title: 'Пустой урок',
      order: 1,
      status: 'approved',
      content: const LessonContent(godNames: []),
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
          const GodNamesLessonScreen(childId: 'child-1', lessonId: 'empty'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('В этом уроке пока нет имён'), findsOneWidget);
  });
}

class _FakeLessonDetail extends LessonDetail {
  _FakeLessonDetail(this.lesson);

  final Lesson lesson;

  @override
  Future<Lesson> build(String lessonId) async => lesson;
}

class _FakeLessonProgress extends providers.Progress {
  @override
  Future<List<Progress>> build(String childId) async => const [];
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
          title: 'Первые имена',
          moduleId: 'god_names',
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
