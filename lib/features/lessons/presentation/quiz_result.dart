import '../domain/models/quiz_question.dart';

/// Результат прохождения квиза урока.
class QuizResult {
  /// Создаёт результат квиза.
  const QuizResult({
    required this.correctCount,
    required this.totalCount,
    required this.stars,
  });

  /// Число правильных ответов.
  final int correctCount;

  /// Общее число вопросов.
  final int totalCount;

  /// Звёзды за квиз (1–3).
  final int stars;
}

/// Считает звёзды по доле правильных ответов.
///
/// 100% → 3, 60–99% → 2, иначе → 1.
/// Без вопросов → 1 (бесплатные 3★ за пролистывание запрещены).
int starsFromQuizScore({required int correctCount, required int totalCount}) {
  if (totalCount <= 0) {
    return 1;
  }
  final ratio = correctCount / totalCount;
  if (ratio >= 1.0) {
    return 3;
  }
  if (ratio >= 0.6) {
    return 2;
  }
  return 1;
}

/// Собирает варианты ответа (правильный + неверные) в случайном порядке.
List<String> shuffledAnswersFor(QuizQuestion question) {
  if (question.isDragMatch) {
    return const [];
  }
  final options = <String>[question.correctAnswer, ...question.wrongAnswers];
  options.shuffle();
  return options;
}
