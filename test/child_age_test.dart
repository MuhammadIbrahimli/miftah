import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/shared/utils/child_age.dart';

void main() {
  group('ageGroupFromAge', () {
    test('маппит диапазоны в API-группы', () {
      expect(ageGroupFromAge(3), '3-5');
      expect(ageGroupFromAge(5), '3-5');
      expect(ageGroupFromAge(6), '6-9');
      expect(ageGroupFromAge(9), '6-9');
      expect(ageGroupFromAge(10), '10-13');
      expect(ageGroupFromAge(13), '10-13');
    });
  });

  group('ageFromAgeGroup', () {
    test('возвращает середину диапазона', () {
      expect(ageFromAgeGroup('3-5'), 4);
      expect(ageFromAgeGroup('6-9'), 7);
      expect(ageFromAgeGroup('10-13'), 11);
    });
  });

  group('ageLabel', () {
    test('склоняет русские формы', () {
      expect(ageLabel(3), '3 года');
      expect(ageLabel(5), '5 лет');
      expect(ageLabel(7), '7 лет');
      expect(ageLabel(11), '11 лет');
      expect(ageLabel(1), '1 год');
    });
  });

  group('isAgeContentAvailable', () {
    test('только группа 6–9', () {
      expect(isAgeContentAvailable(4), isFalse);
      expect(isAgeContentAvailable(7), isTrue);
      expect(isAgeContentAvailable(12), isFalse);
    });
  });
}
