import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/database/app_database.dart';
import 'package:miftah/core/feedback/ui_feedback.dart';
import 'package:miftah/core/network/api_client.dart';
import 'package:miftah/features/lessons/data/srs_queue_store.dart';
import 'package:miftah/features/lessons/domain/models/dua.dart';
import 'package:miftah/features/lessons/domain/models/lesson.dart';
import 'package:miftah/features/lessons/domain/models/lesson_content.dart';
import 'package:miftah/features/lessons/presentation/dua_lesson_screen.dart';
import 'package:miftah/features/lessons/presentation/providers/lesson_detail.dart';
import 'package:miftah/features/progress/data/progress_repository.dart';
import 'package:miftah/features/progress/domain/models/progress.dart';
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/features/progress/domain/models/save_progress_result.dart';

void main() {
  final sampleLesson = Lesson(
    id: 'before-eat',
    moduleId: 'dua',
    title: 'Дуа перед едой',
    order: 1,
    status: 'approved',
    content: LessonContent(
      dua: [
        Dua(
          id: 'dua-1',
          lessonId: 'before-eat',
          title: 'Перед едой',
          arabicText: 'بِسْمِ اللَّهِ',
          transliteration: 'Bismillah',
          translationRu: 'С именем Аллаха',
          audioFile: 'audio/dua-1.mp3',
        ),
        Dua(
          id: 'dua-2',
          lessonId: 'before-eat',
          title: 'После еды',
          arabicText: 'الْحَمْدُ لِلَّهِ',
          transliteration: 'Alhamdulillah',
          translationRu: 'Хвала Аллаху',
          audioFile: 'audio/dua-2.mp3',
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
        'before-eat',
      ).overrideWith(() => _FakeLessonDetail(sampleLesson)),
      uiFeedbackProvider.overrideWithValue(UiFeedback(soundEnabled: false)),
      srsQueueStoreProvider.overrideWithValue(SrsQueueStore(db)),
      if (progressRepository != null)
        progressRepositoryProvider.overrideWithValue(progressRepository),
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

  testWidgets('DuaLessonScreen показывает азкары и кнопку Страница прочитана', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: app(
          const DuaLessonScreen(childId: 'child-1', lessonId: 'before-eat'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Дуа перед едой'), findsOneWidget);
    expect(find.text('2 азкара'), findsOneWidget);
    expect(find.text('Перед едой'), findsOneWidget);
    expect(find.text('بِسْمِ اللَّهِ'), findsOneWidget);
    expect(find.text('Bismillah'), findsOneWidget);
    expect(find.text('С именем Аллаха'), findsOneWidget);
    expect(find.text('Страница прочитана'), findsOneWidget);
    expect(find.text('Прослушай ещё раз'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('После еды'),
      find.byType(Scrollable).first,
      const Offset(0, -120),
    );
    await tester.pump();
    expect(find.text('После еды'), findsOneWidget);
    expect(find.byIcon(Icons.volume_up_rounded), findsWidgets);
  });

  testWidgets('DuaLessonScreen без квиза сохраняет максимум 1★', (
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
          const DuaLessonScreen(childId: 'child-1', lessonId: 'before-eat'),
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
    expect(fakeProgress.lastLessonId, 'before-eat');
    expect(fakeProgress.lastStars, 1);
    expect(find.text('Страница открыта!'), findsOneWidget);
    expect(find.text('К главам'), findsOneWidget);
  });

  testWidgets('DuaLessonScreen показывает пустое состояние без азкар', (
    tester,
  ) async {
    final emptyLesson = Lesson(
      id: 'empty',
      moduleId: 'dua',
      title: 'Пустой урок',
      order: 1,
      status: 'approved',
      content: const LessonContent(dua: []),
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
          const DuaLessonScreen(childId: 'child-1', lessonId: 'empty'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('В этом уроке пока нет азкар'), findsOneWidget);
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
          title: 'Дуа перед едой',
          moduleId: 'dua',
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
