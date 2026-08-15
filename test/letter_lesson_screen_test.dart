import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/network/api_client.dart';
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
    return [
      lessonDetailProvider(
        'alif-ba',
      ).overrideWith(() => _FakeLessonDetail(sampleLesson)),
      if (progressRepository != null)
        progressRepositoryProvider.overrideWithValue(progressRepository),
    ];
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
    expect(find.text('В начале'), findsOneWidget);
    expect(find.text('В середине'), findsOneWidget);
    expect(find.text('В конце'), findsOneWidget);
    expect(find.text('Далее'), findsOneWidget);
    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
  });

  testWidgets(
    'LetterLessonScreen на последней букве показывает Завершить урок',
    (tester) async {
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

      expect(find.text('2 из 2'), findsOneWidget);
      expect(find.text('Ба'), findsOneWidget);
      expect(find.text('Буква Ба'), findsOneWidget);
      expect(find.text('Завершить урок'), findsOneWidget);
    },
  );

  testWidgets('LetterLessonScreen сохраняет прогресс и показывает результат', (
    tester,
  ) async {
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
    await tester.tap(find.text('Далее'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('Завершить урок'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(fakeProgress.calls, 1);
    expect(fakeProgress.lastChildId, 'child-1');
    expect(fakeProgress.lastLessonId, 'alif-ba');
    expect(fakeProgress.lastStars, 3);
    expect(find.text('Страница открыта!'), findsOneWidget);
    expect(find.text('На странице засияли 3 звезды'), findsOneWidget);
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

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lessonDetailProvider(
            'empty',
          ).overrideWith(() => _FakeLessonDetail(emptyLesson)),
        ],
        child: app(
          const LetterLessonScreen(childId: 'child-1', lessonId: 'empty'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('В этом уроке пока нет букв'), findsOneWidget);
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
