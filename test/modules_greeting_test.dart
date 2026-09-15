import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/daily_goal.dart';
import 'package:miftah/features/lessons/presentation/modules_greeting.dart';
import 'package:miftah/features/profiles/domain/child_presentation_mode.dart';

void main() {
  group('modulesGreeting', () {
    test('с именем — салям и имя', () {
      expect(modulesGreeting(childName: 'Ахмад'), 'Ассаляму алейкум, Ахмад!');
    });

    test('без имени — только салям', () {
      expect(modulesGreeting(), 'Ассаляму алейкум!');
      expect(modulesGreeting(childName: '  '), 'Ассаляму алейкум!');
    });

    test('prefix и suffix для Text.rich', () {
      expect(modulesGreetingPrefix(), 'Ассаляму алейкум');
      expect(modulesGreetingNameSuffix(childName: 'Ахмад'), ', Ахмад!');
      expect(modulesGreetingNameSuffix(), '!');
    });

    test('older — спокойнее, без восклицания', () {
      expect(
        modulesGreeting(childName: 'Ахмад', mode: ChildPresentationMode.older),
        'Ассаляму алейкум, Ахмад',
      );
      expect(
        modulesGreeting(mode: ChildPresentationMode.older),
        'Ассаляму алейкум',
      );
    });
  });

  group('modulesTodayGoal', () {
    test('без модуля — общая цель', () {
      expect(
        modulesTodayGoal(),
        'Сегодня откроем новую главу — выбери раздел!',
      );
    });

    test('с модулем — имя главы', () {
      expect(
        modulesTodayGoal(preferredModuleId: 'alphabet'),
        'Сегодня откроем главу «Арабский алфавит»',
      );
    });

    test('выполненная цель', () {
      const goal = DailyGoalState(
        targetLessons: 1,
        completedLessons: 1,
        preferredModuleId: 'alphabet',
        isComplete: true,
      );
      expect(
        modulesTodayGoal(preferredModuleId: 'alphabet', goal: goal),
        'Цель на сегодня выполнена!',
      );
      expect(modulesTodayGoalProgress(goal), 'Молодец, так держать!');
    });

    test('прогресс 0 из 1', () {
      const goal = DailyGoalState(
        targetLessons: 1,
        completedLessons: 0,
        preferredModuleId: 'surahs',
        isComplete: false,
      );
      expect(modulesTodayGoalProgress(goal), '0 из 1 урок сегодня');
    });

    test('older — спокойнее формулировки', () {
      expect(
        modulesTodayGoal(mode: ChildPresentationMode.older),
        'Выбери раздел, чтобы продолжить',
      );
      expect(
        modulesTodayGoal(
          preferredModuleId: 'alphabet',
          mode: ChildPresentationMode.older,
        ),
        'Сегодня — глава «Арабский алфавит»',
      );
      expect(modulesMapTitle(mode: ChildPresentationMode.older), 'Карта');
      expect(
        modulesMapSubtitle(mode: ChildPresentationMode.older),
        'Выбери раздел',
      );
    });
  });
}
