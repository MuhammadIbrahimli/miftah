// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'story_chapter.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$StoryChapterImpl _$$StoryChapterImplFromJson(Map<String, dynamic> json) =>
    _$StoryChapterImpl(
      id: json['id'] as String,
      lessonId: json['lesson_id'] as String,
      title: json['title'] as String,
      order: (json['order'] as num).toInt(),
      audioFile: json['audio_file'] as String? ?? '',
      blocks:
          (json['blocks'] as List<dynamic>?)
              ?.map((e) => StoryBlock.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <StoryBlock>[],
    );

Map<String, dynamic> _$$StoryChapterImplToJson(_$StoryChapterImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'lesson_id': instance.lessonId,
      'title': instance.title,
      'order': instance.order,
      'audio_file': instance.audioFile,
      'blocks': instance.blocks.map((e) => e.toJson()).toList(),
    };
