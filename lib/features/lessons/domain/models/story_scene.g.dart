// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'story_scene.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$StorySceneImpl _$$StorySceneImplFromJson(Map<String, dynamic> json) =>
    _$StorySceneImpl(
      id: json['id'] as String,
      lessonId: json['lesson_id'] as String,
      sceneOrder: (json['scene_order'] as num).toInt(),
      textRu: json['text_ru'] as String,
      illustrationRef: json['illustration_ref'] as String? ?? '',
      audioFile: json['audio_file'] as String? ?? '',
    );

Map<String, dynamic> _$$StorySceneImplToJson(_$StorySceneImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'lesson_id': instance.lessonId,
      'scene_order': instance.sceneOrder,
      'text_ru': instance.textRu,
      'illustration_ref': instance.illustrationRef,
      'audio_file': instance.audioFile,
    };
