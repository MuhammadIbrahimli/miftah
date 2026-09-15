import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/srs_schedule.dart';
import 'package:miftah/features/lessons/presentation/quiz_result.dart';

void main() {
  group('nextSrsIntervalDays', () {
    test('1★ сбрасывает на 1 день', () {
      expect(
        nextSrsIntervalDays(currentIntervalDays: 7, stars: 1),
        1,
      );
    });

    test('3★ двигает по шкале 1→3→7→14', () {
      expect(nextSrsIntervalDays(currentIntervalDays: 1, stars: 3), 3);
      expect(nextSrsIntervalDays(currentIntervalDays: 3, stars: 3), 7);
      expect(nextSrsIntervalDays(currentIntervalDays: 7, stars: 3), 14);
      expect(nextSrsIntervalDays(currentIntervalDays: 14, stars: 3), 14);
    });

    test('2★ тоже двигает интервал вперёд', () {
      expect(nextSrsIntervalDays(currentIntervalDays: 1, stars: 2), 3);
    });
  });

  group('pickDueSrsCard', () {
    test('приоритет surahs/dua и скрывает будущие', () {
      final now = DateTime(2026, 8, 16);
      final cards = [
        SrsCard(
          lessonId: 'alphabet-1',
          moduleId: 'alphabet',
          title: 'Алиф',
          intervalDays: 1,
          dueAt: DateTime(2026, 8, 15),
        ),
        SrsCard(
          lessonId: 'fatiha',
          moduleId: 'surahs',
          title: 'Фатиха',
          intervalDays: 1,
          dueAt: DateTime(2026, 8, 15),
        ),
        SrsCard(
          lessonId: 'future',
          moduleId: 'dua',
          title: 'Завтра',
          intervalDays: 3,
          dueAt: DateTime(2026, 8, 20),
        ),
      ];
      final picked = pickDueSrsCard(cards, now: now);
      expect(picked?.lessonId, 'fatiha');
    });

    test('preferred-модуль выше приоритета surahs/dua', () {
      final now = DateTime(2026, 8, 16);
      final cards = [
        SrsCard(
          lessonId: 'fatiha',
          moduleId: 'surahs',
          title: 'Фатиха',
          intervalDays: 1,
          dueAt: DateTime(2026, 8, 15),
        ),
        SrsCard(
          lessonId: 'eating',
          moduleId: 'dua',
          title: 'Перед едой',
          intervalDays: 1,
          dueAt: DateTime(2026, 8, 15),
        ),
      ];
      final picked = pickDueSrsCard(
        cards,
        now: now,
        preferredModuleId: 'dua',
      );
      expect(picked?.lessonId, 'eating');
    });
  });

  group('stars without quiz', () {
    test('без вопросов нельзя получить 3★', () {
      expect(starsFromQuizScore(correctCount: 0, totalCount: 0), 1);
    });

    test('формула квиза не меняется', () {
      expect(starsFromQuizScore(correctCount: 5, totalCount: 5), 3);
      expect(starsFromQuizScore(correctCount: 3, totalCount: 5), 2);
      expect(starsFromQuizScore(correctCount: 2, totalCount: 5), 1);
    });
  });
}
