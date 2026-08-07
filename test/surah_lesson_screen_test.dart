import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/network/api_client.dart';
import 'package:miftah/features/lessons/domain/models/ayah.dart';
import 'package:miftah/features/lessons/domain/models/lesson.dart';
import 'package:miftah/features/lessons/domain/models/lesson_content.dart';
import 'package:miftah/features/lessons/presentation/providers/lesson_detail.dart';
import 'package:miftah/features/lessons/presentation/surah_lesson_screen.dart';
import 'package:miftah/features/progress/data/progress_repository.dart';
import 'package:miftah/features/progress/domain/models/progress.dart';
import 'package:miftah/features/progress/domain/models/progress_lesson.dart';
import 'package:miftah/features/progress/domain/models/save_progress_result.dart';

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

  List<Override> overrides({ProgressRepository? progressRepository}) {
    return [
      lessonDetailProvider(
        'ikhlas',
      ).overrideWith(() => _FakeLessonDetail(sampleLesson)),
      if (progressRepository != null)
        progressRepositoryProvider.overrideWithValue(progressRepository),
    ];
  }

  testWidgets('SurahLessonScreen показывает аяты и кнопку Завершить урок', (
    tester,
  ) async {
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
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('قُلْ هُوَ اللَّهُ أَحَدٌ'), findsOneWidget);
    expect(find.text('Qul huwa Allahu ahad'), findsOneWidget);
    expect(find.text('Скажи: «Он — Аллах Единый'), findsOneWidget);
    expect(find.text('Завершить урок'), findsOneWidget);
    // Кнопка play-all + по одной на каждый аят.
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(find.byIcon(Icons.volume_up_rounded), findsNWidgets(2));
  });

  testWidgets('SurahLessonScreen сохраняет прогресс и показывает результат', (
    tester,
  ) async {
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
    await tester.tap(find.text('Завершить урок'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(fakeProgress.calls, 1);
    expect(fakeProgress.lastChildId, 'child-1');
    expect(fakeProgress.lastLessonId, 'ikhlas');
    expect(fakeProgress.lastStars, 3);
    expect(find.text('Урок пройден!'), findsOneWidget);
    expect(find.text('Ты заработал 3 звезды'), findsOneWidget);
    expect(find.text('Вернуться к урокам'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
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
        ],
        child: app(
          const SurahLessonScreen(childId: 'child-1', lessonId: 'empty'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('В этом уроке пока нет аятов'), findsOneWidget);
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

/// Заглушка [ApiClient] — не вызывается в fake-репозитории.
class _UnusedApiClient extends ApiClient {
  _UnusedApiClient() : super(secureStorage: const FlutterSecureStorage());
}
