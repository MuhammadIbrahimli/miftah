// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiz_question.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$QuizMatchPairImpl _$$QuizMatchPairImplFromJson(Map<String, dynamic> json) =>
    _$QuizMatchPairImpl(
      item: json['item'] as String,
      target: json['target'] as String,
    );

Map<String, dynamic> _$$QuizMatchPairImplToJson(_$QuizMatchPairImpl instance) =>
    <String, dynamic>{'item': instance.item, 'target': instance.target};

_$QuizQuestionImpl _$$QuizQuestionImplFromJson(Map<String, dynamic> json) =>
    _$QuizQuestionImpl(
      id: json['id'] as String,
      lessonId: json['lesson_id'] as String,
      questionText: json['question_text'] as String,
      questionAudio: json['question_audio'] as String? ?? '',
      questionType: json['question_type'] as String,
      correctAnswer: json['correct_answer'] as String? ?? '',
      wrongAnswers:
          (json['wrong_answers'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      matchPairs:
          (json['match_pairs'] as List<dynamic>?)
              ?.map((e) => QuizMatchPair.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      order: (json['order'] as num).toInt(),
    );

Map<String, dynamic> _$$QuizQuestionImplToJson(_$QuizQuestionImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'lesson_id': instance.lessonId,
      'question_text': instance.questionText,
      'question_audio': instance.questionAudio,
      'question_type': instance.questionType,
      'correct_answer': instance.correctAnswer,
      'wrong_answers': instance.wrongAnswers,
      'match_pairs': instance.matchPairs.map((e) => e.toJson()).toList(),
      'order': instance.order,
    };
