// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lesson_content.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LessonContentImpl _$$LessonContentImplFromJson(Map<String, dynamic> json) =>
    _$LessonContentImpl(
      letters: (json['letters'] as List<dynamic>?)
          ?.map((e) => Letter.fromJson(e as Map<String, dynamic>))
          .toList(),
      ayahs: (json['ayahs'] as List<dynamic>?)
          ?.map((e) => Ayah.fromJson(e as Map<String, dynamic>))
          .toList(),
      storyChapters: (json['story_chapters'] as List<dynamic>?)
          ?.map((e) => StoryChapter.fromJson(e as Map<String, dynamic>))
          .toList(),
      dua: (json['dua'] as List<dynamic>?)
          ?.map((e) => Dua.fromJson(e as Map<String, dynamic>))
          .toList(),
      godNames: (json['god_names'] as List<dynamic>?)
          ?.map((e) => GodName.fromJson(e as Map<String, dynamic>))
          .toList(),
      quizQuestions: (json['quiz_questions'] as List<dynamic>?)
          ?.map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$LessonContentImplToJson(_$LessonContentImpl instance) =>
    <String, dynamic>{
      'letters': instance.letters?.map((e) => e.toJson()).toList(),
      'ayahs': instance.ayahs?.map((e) => e.toJson()).toList(),
      'story_chapters': instance.storyChapters?.map((e) => e.toJson()).toList(),
      'dua': instance.dua?.map((e) => e.toJson()).toList(),
      'god_names': instance.godNames?.map((e) => e.toJson()).toList(),
      'quiz_questions': instance.quizQuestions?.map((e) => e.toJson()).toList(),
    };
