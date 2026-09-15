import 'recitation_word.dart';

/// Результат `POST /api/v1/recitation/check`.
class RecitationCheckResult {
  /// Создаёт результат сверки.
  const RecitationCheckResult({
    required this.overallCorrect,
    required this.similarityScore,
    required this.words,
  });

  /// Все слова совпали с эталоном.
  final bool overallCorrect;

  /// Доля совпадений 0..1.
  final double similarityScore;

  /// Выровненные слова для подсветки.
  final List<RecitationWord> words;

  /// Слова эталона (без лишних).
  int get expectedWordCount =>
      words.where((word) => word.status != RecitationWordStatus.extra).length;

  /// Сколько эталонных слов сказано верно.
  int get correctCount => words.where((word) => word.isCorrect).length;

  /// Разбор объекта `data` из ответа API.
  factory RecitationCheckResult.fromJson(Map<String, dynamic> json) {
    final rawWords = json['words'];
    return RecitationCheckResult(
      overallCorrect: json['overall_correct'] as bool? ?? false,
      similarityScore: (json['similarity_score'] as num?)?.toDouble() ?? 0,
      words: rawWords is List
          ? rawWords
                .whereType<Map>()
                .map(
                  (item) =>
                      RecitationWord.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
    );
  }
}
