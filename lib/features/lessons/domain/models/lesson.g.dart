// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lesson.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LessonImpl _$$LessonImplFromJson(Map<String, dynamic> json) => _$LessonImpl(
  id: json['id'] as String,
  moduleId: json['module_id'] as String,
  title: json['title'] as String,
  order: (json['order'] as num).toInt(),
  status: json['status'] as String,
  content: LessonContent.fromJson(json['content'] as Map<String, dynamic>),
);

Map<String, dynamic> _$$LessonImplToJson(_$LessonImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'module_id': instance.moduleId,
      'title': instance.title,
      'order': instance.order,
      'status': instance.status,
      'content': instance.content.toJson(),
    };
