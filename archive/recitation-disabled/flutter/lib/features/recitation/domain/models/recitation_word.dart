/// Статус слова после сверки транскрипта с эталоном аята.
enum RecitationWordStatus {
  /// Слово совпало с эталоном.
  correct,

  /// Слово эталона пропущено.
  missing,

  /// Лишнее слово в транскрипте.
  extra,

  /// Другое слово вместо эталонного.
  substituted,
}

/// Одно выровненное слово из `POST /recitation/check`.
class RecitationWord {
  /// Создаёт слово результата проверки.
  const RecitationWord({
    required this.position,
    required this.expected,
    required this.status,
    this.actual,
  });

  /// Позиция в выровненной последовательности.
  final int position;

  /// Эталонное слово (пусто для [RecitationWordStatus.extra]).
  final String expected;

  /// Статус сверки.
  final RecitationWordStatus status;

  /// Фактически распознанное слово (для extra / substituted).
  final String? actual;

  /// Слово прочитано верно.
  bool get isCorrect => status == RecitationWordStatus.correct;

  /// Текст для подсветки в UI.
  String get displayText {
    if (status == RecitationWordStatus.extra) {
      return (actual ?? '').trim();
    }
    return expected.trim();
  }

  /// Разбор элемента массива `words`.
  factory RecitationWord.fromJson(Map<String, dynamic> json) {
    return RecitationWord(
      position: (json['position'] as num?)?.toInt() ?? 0,
      expected: json['expected'] as String? ?? '',
      status: RecitationWordStatusX.fromApi(json['status'] as String?),
      actual: json['actual'] as String?,
    );
  }
}

/// Разбор строкового статуса API.
extension RecitationWordStatusX on RecitationWordStatus {
  /// Значение API (`correct` / `missing` / `extra` / `substituted`).
  static RecitationWordStatus fromApi(String? raw) {
    switch (raw) {
      case 'correct':
        return RecitationWordStatus.correct;
      case 'missing':
        return RecitationWordStatus.missing;
      case 'extra':
        return RecitationWordStatus.extra;
      case 'substituted':
        return RecitationWordStatus.substituted;
      default:
        return RecitationWordStatus.substituted;
    }
  }
}
