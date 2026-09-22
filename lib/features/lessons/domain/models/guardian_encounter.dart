import 'quiz_question.dart';

/// Серверный сценарий неожиданной встречи с хранителем пути.
class GuardianEncounter {
  const GuardianEncounter({
    required this.id,
    required this.moduleId,
    required this.triggerLessonOrder,
    required this.passScore,
    required this.lines,
    required this.questions,
    required this.progress,
  });

  final String id;
  final String moduleId;
  final int triggerLessonOrder;
  final int passScore;
  final List<GuardianLine> lines;
  final List<QuizQuestion> questions;
  final GuardianEncounterProgress progress;

  factory GuardianEncounter.fromJson(Map<String, dynamic> json) {
    return GuardianEncounter(
      id: json['id'] as String,
      moduleId: json['module_id'] as String,
      triggerLessonOrder: (json['trigger_lesson_order'] as num).toInt(),
      passScore: (json['pass_score'] as num).toInt(),
      lines: _jsonList(json['lines']).map(GuardianLine.fromJson).toList(),
      questions: _jsonList(json['questions']).map(QuizQuestion.fromJson).toList(),
      progress: GuardianEncounterProgress.fromJson(_jsonMap(json['progress'])),
    );
  }

  GuardianLine? line(String key) {
    for (final item in lines) {
      if (item.key == key) return item;
    }
    return null;
  }
}

class GuardianLine {
  const GuardianLine({
    required this.key,
    required this.text,
    required this.pose,
    required this.audioFile,
    required this.order,
  });

  final String key;
  final String text;
  final String pose;
  final String? audioFile;
  final int order;

  factory GuardianLine.fromJson(Map<String, dynamic> json) => GuardianLine(
    key: json['key'] as String,
    text: json['text'] as String,
    pose: json['pose'] as String,
    audioFile: json['audio_file'] as String?,
    order: (json['order'] as num).toInt(),
  );
}

class GuardianEncounterProgress {
  const GuardianEncounterProgress({
    required this.passed,
    required this.bestScore,
  });

  final bool passed;
  final int bestScore;

  factory GuardianEncounterProgress.fromJson(Map<String, dynamic> json) =>
      GuardianEncounterProgress(
        passed: json['passed'] == true,
        bestScore: (json['best_score'] as num?)?.toInt() ?? 0,
      );
}

class GuardianAttemptAnswer {
  const GuardianAttemptAnswer({
    required this.questionId,
    this.answer,
    this.matchPairs = const [],
  });

  final String questionId;
  final String? answer;
  final List<QuizMatchPair> matchPairs;

  Map<String, dynamic> toJson() => {
    'question_id': questionId,
    if (answer != null) 'answer': answer,
    if (matchPairs.isNotEmpty)
      'match_pairs': matchPairs
          .map((pair) => {'item': pair.item, 'target': pair.target})
          .toList(),
  };
}

class GuardianAttemptResult {
  const GuardianAttemptResult({
    required this.correctCount,
    required this.totalCount,
    required this.passed,
    required this.correctQuestionIds,
    required this.incorrectQuestionIds,
  });

  final int correctCount;
  final int totalCount;
  final bool passed;
  final List<String> correctQuestionIds;
  final List<String> incorrectQuestionIds;

  factory GuardianAttemptResult.fromJson(Map<String, dynamic> json) =>
      GuardianAttemptResult(
        correctCount: (json['correct_count'] as num).toInt(),
        totalCount: (json['total_count'] as num).toInt(),
        passed: json['passed'] == true,
        correctQuestionIds: List<String>.from(json['correct_question_ids'] ?? []),
        incorrectQuestionIds: List<String>.from(json['incorrect_question_ids'] ?? []),
      );
}

List<Map<String, dynamic>> _jsonList(Object? value) {
  if (value is! List) return const [];
  return value.whereType<Map>().map((item) => _jsonMap(item)).toList();
}

Map<String, dynamic> _jsonMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}
