// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'letter.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LetterImpl _$$LetterImplFromJson(Map<String, dynamic> json) => _$LetterImpl(
  id: json['id'] as String,
  lessonId: json['lesson_id'] as String,
  letter: json['letter'] as String,
  nameRu: json['name_ru'] as String,
  formInitial: json['form_initial'] as String,
  formMedial: json['form_medial'] as String,
  formFinal: json['form_final'] as String,
  formIsolated: json['form_isolated'] as String,
  audioFile: json['audio_file'] as String? ?? '',
);

Map<String, dynamic> _$$LetterImplToJson(_$LetterImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'lesson_id': instance.lessonId,
      'letter': instance.letter,
      'name_ru': instance.nameRu,
      'form_initial': instance.formInitial,
      'form_medial': instance.formMedial,
      'form_final': instance.formFinal,
      'form_isolated': instance.formIsolated,
      'audio_file': instance.audioFile,
    };
