import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/presentation/modules_greeting.dart';

void main() {
  group('modulesGreeting', () {
    test('утро с именем', () {
      expect(
        modulesGreeting(childName: 'Ахмад', now: DateTime(2026, 7, 31, 8, 30)),
        'Доброе утро, Ахмад!',
      );
    });

    test('день с именем', () {
      expect(
        modulesGreeting(childName: 'Юсуф', now: DateTime(2026, 7, 31, 14)),
        'Добрый день, Юсуф!',
      );
    });

    test('вечер с именем', () {
      expect(
        modulesGreeting(childName: 'Марьям', now: DateTime(2026, 7, 31, 20)),
        'Добрый вечер, Марьям!',
      );
    });

    test('ночь считается вечером', () {
      expect(
        modulesGreeting(childName: 'Ахмад', now: DateTime(2026, 7, 31, 2)),
        'Добрый вечер, Ахмад!', 
      );
    });

    test('границы диапазонов', () {
      expect(
        modulesGreeting(childName: 'А', now: DateTime(2026, 7, 31, 5)),
        'Доброе утро, А!',
      );
      expect(
        modulesGreeting(childName: 'А', now: DateTime(2026, 7, 31, 11, 59)),
        'Доброе утро, А!',
      );
      expect(
        modulesGreeting(childName: 'А', now: DateTime(2026, 7, 31, 12)),
        'Добрый день, А!',
      );
      expect(
        modulesGreeting(childName: 'А', now: DateTime(2026, 7, 31, 17, 59)),
        'Добрый день, А!',
      );
      expect(
        modulesGreeting(childName: 'А', now: DateTime(2026, 7, 31, 18)),
        'Добрый вечер, А!',
      );
      expect(
        modulesGreeting(childName: 'А', now: DateTime(2026, 7, 31, 4, 59)),
        'Добрый вечер, А!',
      );
    });

    test('без имени — только приветствие', () {
      expect(modulesGreeting(now: DateTime(2026, 7, 31, 9)), 'Доброе утро!');
      expect(
        modulesGreeting(childName: '  ', now: DateTime(2026, 7, 31, 15)),
        'Добрый день!',
      );
    });
  });
}
