// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'story_block.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$StoryBlockImpl _$$StoryBlockImplFromJson(Map<String, dynamic> json) =>
    _$StoryBlockImpl(
      id: json['id'] as String,
      chapterId: json['chapter_id'] as String,
      order: (json['order'] as num).toInt(),
      blockType: $enumDecode(_$StoryBlockTypeEnumMap, json['block_type']),
      textContent: json['text_content'] as String?,
      imageRef: json['image_ref'] as String? ?? '',
      imagePosition: $enumDecodeNullable(
        _$StoryImagePositionEnumMap,
        json['image_position'],
      ),
    );

Map<String, dynamic> _$$StoryBlockImplToJson(_$StoryBlockImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'chapter_id': instance.chapterId,
      'order': instance.order,
      'block_type': _$StoryBlockTypeEnumMap[instance.blockType]!,
      'text_content': instance.textContent,
      'image_ref': instance.imageRef,
      'image_position': _$StoryImagePositionEnumMap[instance.imagePosition],
    };

const _$StoryBlockTypeEnumMap = {
  StoryBlockType.text: 'text',
  StoryBlockType.image: 'image',
};

const _$StoryImagePositionEnumMap = {
  StoryImagePosition.left: 'left',
  StoryImagePosition.right: 'right',
  StoryImagePosition.center: 'center',
};
