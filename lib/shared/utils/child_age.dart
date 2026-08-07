/// Диапазон возраста ребёнка в UI (ползунок).
const int kChildAgeMin = 3;

/// Верхняя граница возраста ребёнка в UI (ползунок).
const int kChildAgeMax = 13;

/// Возраст по умолчанию (в центре доступного контента 6–9).
const int kChildAgeDefault = 7;

/// Преобразует точный возраст в группу контента (`3-5` / `6-9` / `10-13`).
String ageGroupFromAge(int age) {
  if (age <= 5) {
    return '3-5';
  }
  if (age <= 9) {
    return '6-9';
  }
  return '10-13';
}

/// Подбирает возраст по старой группе (миграция локальных данных).
int ageFromAgeGroup(String ageGroup) => switch (ageGroup) {
  '3-5' => 4,
  '6-9' => 7,
  '10-13' => 11,
  _ => kChildAgeDefault,
};

/// Человекочитаемая подпись возраста: «7 лет».
String ageLabel(int age) {
  final mod10 = age % 10;
  final mod100 = age % 100;
  if (mod100 >= 11 && mod100 <= 14) {
    return '$age лет';
  }
  return switch (mod10) {
    1 => '$age год',
    2 || 3 || 4 => '$age года',
    _ => '$age лет',
  };
}

/// Есть ли сейчас готовые уроки для этого возраста.
bool isAgeContentAvailable(int age) => ageGroupFromAge(age) == '6-9';
