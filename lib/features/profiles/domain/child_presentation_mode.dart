/// Режим подачи UI по возрасту ребёнка.
///
/// Это не вторая тема и не отдельные маршруты: палитры и рамки остаются
/// выбором ребёнка. Режим меняет плотность и поведение chrome.
enum ChildPresentationMode {
  /// До 8 лет включительно: audio-first, крупные картинки, короткие подписи.
  junior,

  /// С 9 лет: спокойнее bounce, больше текста, те же уроки.
  older,
}

/// Порог: [age] ≤ 8 → junior, ≥ 9 → older.
///
/// Группы контента `3-5` и `10-13` считаются по тому же порогу,
/// без отдельного контента.
const int kPresentationModeAgeThreshold = 8;

/// Выводит [ChildPresentationMode] из точного возраста.
ChildPresentationMode presentationModeFromAge(int age) {
  return age <= kPresentationModeAgeThreshold
      ? ChildPresentationMode.junior
      : ChildPresentationMode.older;
}

/// Удобные проверки режима подачи.
extension ChildPresentationModeX on ChildPresentationMode {
  /// Младший режим (`age` ≤ 8).
  bool get isJunior => this == ChildPresentationMode.junior;

  /// Старший режим (`age` ≥ 9).
  bool get isOlder => this == ChildPresentationMode.older;
}
