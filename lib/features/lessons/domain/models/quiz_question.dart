import 'package:freezed_annotation/freezed_annotation.dart';

part 'quiz_question.freezed.dart';
part 'quiz_question.g.dart';

/// Пара «элемент → цель» для вопроса типа [drag_match].
@freezed
class QuizMatchPair with _$QuizMatchPair {
  /// Создаёт пару сопоставления.
  const factory QuizMatchPair({
    required String item,
    required String target,
  }) = _QuizMatchPair;

  /// Десериализация из JSON API Resource.
  factory QuizMatchPair.fromJson(Map<String, dynamic> json) =>
      _$QuizMatchPairFromJson(json);
}

/// Вопрос квиза в контенте урока.
@freezed
class QuizQuestion with _$QuizQuestion {
  const QuizQuestion._();

  /// Создаёт модель вопроса квиза.
  @JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
  const factory QuizQuestion({
    required String id,
    required String lessonId,
    required String questionText,
    required String questionType,
    @Default('') String correctAnswer,
    @Default([]) List<String> wrongAnswers,
    @Default([]) List<QuizMatchPair> matchPairs,
    required int order,
  }) = _QuizQuestion;

  /// Десериализация из JSON API Resource.
  factory QuizQuestion.fromJson(Map<String, dynamic> json) =>
      _$QuizQuestionFromJson(json);

  /// Вопрос с перетаскиванием пар (`drag_match`).
  bool get isDragMatch => questionType == 'drag_match';
}
