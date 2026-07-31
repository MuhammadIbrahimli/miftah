// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProgressListResponseImpl _$$ProgressListResponseImplFromJson(
  Map<String, dynamic> json,
) => _$ProgressListResponseImpl(
  data: (json['data'] as List<dynamic>)
      .map((e) => Progress.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$$ProgressListResponseImplToJson(
  _$ProgressListResponseImpl instance,
) => <String, dynamic>{'data': instance.data.map((e) => e.toJson()).toList()};
