// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ayah.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AyahImpl _$$AyahImplFromJson(Map<String, dynamic> json) => _$AyahImpl(
  id: json['id'] as String,
  lessonId: json['lesson_id'] as String,
  ayahNumber: (json['ayah_number'] as num).toInt(),
  arabicText: json['arabic_text'] as String? ?? '',
  transliteration: json['transliteration'] as String? ?? '',
  translationRu: json['translation_ru'] as String? ?? '',
  audioFile: json['audio_file'] as String? ?? '',
  audioStartMs: (json['audio_start_ms'] as num?)?.toInt() ?? 0,
  audioEndMs: (json['audio_end_ms'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$$AyahImplToJson(_$AyahImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'lesson_id': instance.lessonId,
      'ayah_number': instance.ayahNumber,
      'arabic_text': instance.arabicText,
      'transliteration': instance.transliteration,
      'translation_ru': instance.translationRu,
      'audio_file': instance.audioFile,
      'audio_start_ms': instance.audioStartMs,
      'audio_end_ms': instance.audioEndMs,
    };
