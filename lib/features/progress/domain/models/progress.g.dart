// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProgressImpl _$$ProgressImplFromJson(Map<String, dynamic> json) =>
    _$ProgressImpl(
      id: json['id'] as String,
      childId: json['child_id'] as String,
      lessonId: json['lesson_id'] as String,
      completed: json['completed'] as bool,
      stars: (json['stars'] as num).toInt(),
      completedAt: json['completed_at'] == null
          ? null
          : DateTime.parse(json['completed_at'] as String),
      lesson: ProgressLesson.fromJson(json['lesson'] as Map<String, dynamic>),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$ProgressImplToJson(_$ProgressImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'child_id': instance.childId,
      'lesson_id': instance.lessonId,
      'completed': instance.completed,
      'stars': instance.stars,
      'completed_at': instance.completedAt?.toIso8601String(),
      'lesson': instance.lesson.toJson(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
