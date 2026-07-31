// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'badges_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BadgesResponseImpl _$$BadgesResponseImplFromJson(Map<String, dynamic> json) =>
    _$BadgesResponseImpl(
      data: (json['data'] as List<dynamic>)
          .map((e) => Badge.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$BadgesResponseImplToJson(
  _$BadgesResponseImpl instance,
) => <String, dynamic>{'data': instance.data.map((e) => e.toJson()).toList()};
