// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dua.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DuaImpl _$$DuaImplFromJson(Map<String, dynamic> json) => _$DuaImpl(
  id: json['id'] as String,
  lessonId: json['lesson_id'] as String,
  title: json['title'] as String,
  arabicText: json['arabic_text'] as String? ?? '',
  transliteration: json['transliteration'] as String? ?? '',
  translationRu: json['translation_ru'] as String? ?? '',
  audioFile: json['audio_file'] as String? ?? '',
);

Map<String, dynamic> _$$DuaImplToJson(_$DuaImpl instance) => <String, dynamic>{
  'id': instance.id,
  'lesson_id': instance.lessonId,
  'title': instance.title,
  'arabic_text': instance.arabicText,
  'transliteration': instance.transliteration,
  'translation_ru': instance.translationRu,
  'audio_file': instance.audioFile,
};
