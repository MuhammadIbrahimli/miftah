import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/database/app_database.dart';
import 'package:miftah/core/feedback/ui_feedback.dart';
import 'package:miftah/core/network/api_client.dart';
import 'package:miftah/features/lessons/data/srs_queue_store.dart';
import 'package:miftah/features/lessons/domain/models/letter.dart';
import 'package:miftah/features/lessons/domain/models/lesson.dart';
import 'package:miftah/features/lessons/domain/models/lesson_content.dart';
import 'package:miftah/features/lessons/presentation/letter_lesson_screen.dart';
import 'package:miftah/features/lessons/presentation/providers/lesson_detail.dart';
import 'package:miftah/features/progress/data/progress_repository.dart';
import 'package:miftah/features/progress/domain/models/progress.dart';
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/features/progress/domain/models/save_progress_result.dart';

void main() {
  final sampleLesson = Lesson(
    id: 'alif-ba',
    moduleId: 'alphabet',
    title: 'Буквы Алиф и Ба',
    order: 1,
    status: 'approved',
    content: LessonContent(
      letters: [
        Letter(
          id: 'letter-alif',
          lessonId: 'alif-ba',
          letter: 'ا',
          nameRu: 'Алиф',
          formInitial: 'ا',
          formMedial: 'ا',
          formFinal: 'ا',
          formIsolated: 'ا',
          audioFile: 'audio/alif.mp3',
        ),
        Letter(
          id: 'letter-ba',
          lessonId: 'alif-ba',
          letter: 'ب',
          nameRu: 'Ба',
          formInitial: 'بـ',
          formMedial: 'ـبـ',
          formFinal: 'ـب',
          formIsolated: 'ب',
          audioFile: 'audio/ba.mp3',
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
        'alif-ba',
      ).overrideWith(() => _FakeLessonDetail(sampleLesson)),
      uiFeedbackProvider.overrideWithValue(UiFeedback(soundEnabled: false)),
      srsQueueStoreProvider.overrideWithValue(SrsQueueStore(db)),
      if (progressRepository != null)
        progressRepositoryProvider.overrideWithValue(progressRepository),
    ];
  }

  Future<void> completeFindMatch(
    WidgetTester tester, {
    required String letterId,
    required String glyph,
  }) async {
    final finder = find.byKey(ValueKey('letter_find_glyph_${letterId}_$glyph'));
    expect(finder, findsOneWidget);
    final scrollables = find.descendant(
      of: find.byType(PageView),
      matching: find.byType(Scrollable),
    );
    if (scrollables.evaluate().isNotEmpty) {
      await tester.scrollUntilVisible(
        finder,
        120,
        scrollable: scrollables.last,
      );
      await tester.pumpAndSettle();
    }
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  void setTallViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('LetterLessonScreen показывает букву и кнопку Далее', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: app(
          const LetterLessonScreen(childId: 'child-1', lessonId: 'alif-ba'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Буква Алиф'), findsOneWidget);
    expect(find.text('Алиф'), findsOneWidget);
    expect(find.text('1 из 2'), findsOneWidget);
    expect(find.text('Отдельная'), findsOneWidget);
    expect(find.text('Найди такую же'), findsOneWidget);
    expect(find.text('Далее'), findsOneWidget);
    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
  });

  testWidgets('без микро-действия нельзя перейти на следующую букву', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: app(
          const LetterLessonScreen(childId: 'child-1', lessonId: 'alif-ba'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Далее'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('1 из 2'), findsOneWidget);
    expect(find.text('Найди такую же'), findsOneWidget);
  });

  testWidgets(
    'LetterLessonScreen на последней букве показывает Завершить урок',
    (tester) async {
      setTallViewport(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides(),
          child: app(
            const LetterLessonScreen(childId: 'child-1', lessonId: 'alif-ba'),
          ),
        ),
      );

      await tester.pumpAndSettle();
      await completeFindMatch(tester, letterId: 'letter-alif', glyph: 'ا');
      await tester.tap(find.text('Далее'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('2 из 2'), findsOneWidget);
      expect(find.text('Ба'), findsOneWidget);
      expect(find.text('Буква Ба'), findsOneWidget);
      expect(find.text('Завершить урок'), findsOneWidget);
    },
  );

  testWidgets('LetterLessonScreen без квиза сохраняет максимум 1★', (
    tester,
  ) async {
    setTallViewport(tester);
    final fakeProgress = _FakeProgressRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(progressRepository: fakeProgress),
        child: app(
          const LetterLessonScreen(childId: 'child-1', lessonId: 'alif-ba'),
        ),
      ),
    );

    await tester.pumpAndSettle();
    await completeFindMatch(tester, letterId: 'letter-alif', glyph: 'ا');
    await tester.tap(find.text('Далее'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await completeFindMatch(tester, letterId: 'letter-ba', glyph: 'ب');
    await tester.tap(find.text('Завершить урок'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(fakeProgress.calls, 1);
    expect(fakeProgress.lastChildId, 'child-1');
    expect(fakeProgress.lastLessonId, 'alif-ba');
    expect(fakeProgress.lastStars, 1);
    expect(find.text('Страница открыта!'), findsOneWidget);
    expect(find.text('К главам'), findsOneWidget);
  });

  testWidgets('LetterLessonScreen показывает пустое состояние без букв', (
    tester,
  ) async {
    final emptyLesson = Lesson(
      id: 'empty',
      moduleId: 'alphabet',
      title: 'Пустой урок',
      order: 1,
      status: 'approved',
      content: const LessonContent(letters: []),
    );
    final db = AppDatabase.forExecutor(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lessonDetailProvider(
            'empty',
          ).overrideWith(() => _FakeLessonDetail(emptyLesson)),
          uiFeedbackProvider.overrideWithValue(UiFeedback(soundEnabled: false)),
          srsQueueStoreProvider.overrideWithValue(SrsQueueStore(db)),
        ],
        child: app(
          const LetterLessonScreen(childId: 'child-1', lessonId: 'empty'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('В этом уроке пока нет букв'), findsOneWidget);
  });

  testWidgets('крупный textScaler не даёт overflow на LetterLessonScreen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: MaterialApp(
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2.0)),
              child: child!,
            );
          },
          home: const LetterLessonScreen(
            childId: 'child-1',
            lessonId: 'alif-ba',
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Алиф'), findsOneWidget);
    expect(find.text('Найди такую же'), findsOneWidget);
    expect(find.text('Далее'), findsOneWidget);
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
          title: 'Буквы Алиф и Ба',
          moduleId: 'alphabet',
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
