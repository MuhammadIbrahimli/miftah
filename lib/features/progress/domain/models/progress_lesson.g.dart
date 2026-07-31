// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_lesson.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProgressLessonImpl _$$ProgressLessonImplFromJson(Map<String, dynamic> json) =>
    _$ProgressLessonImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      moduleId: json['module_id'] as String,
      order: (json['order'] as num).toInt(),
    );

Map<String, dynamic> _$$ProgressLessonImplToJson(
  _$ProgressLessonImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'module_id': instance.moduleId,
  'order': instance.order,
};
