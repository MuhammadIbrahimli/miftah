// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'god_name.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$GodNameImpl _$$GodNameImplFromJson(Map<String, dynamic> json) =>
    _$GodNameImpl(
      id: json['id'] as String,
      lessonId: json['lesson_id'] as String,
      title: json['title'] as String,
      order: (json['order'] as num?)?.toInt() ?? 1,
      arabicText: json['arabic_text'] as String? ?? '',
      transliteration: json['transliteration'] as String? ?? '',
      translationRu: json['translation_ru'] as String? ?? '',
      literalTranslationRu: json['literal_translation_ru'] as String? ?? '',
      explanationRu: json['explanation_ru'] as String? ?? '',
      audioFile: json['audio_file'] as String? ?? '',
      translationAudioFile: json['translation_audio_file'] as String? ?? '',
    );

Map<String, dynamic> _$$GodNameImplToJson(_$GodNameImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'lesson_id': instance.lessonId,
      'title': instance.title,
      'order': instance.order,
      'arabic_text': instance.arabicText,
      'transliteration': instance.transliteration,
      'translation_ru': instance.translationRu,
      'literal_translation_ru': instance.literalTranslationRu,
      'explanation_ru': instance.explanationRu,
      'audio_file': instance.audioFile,
      'translation_audio_file': instance.translationAudioFile,
    };
