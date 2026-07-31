// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'modules_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ModulesResponseImpl _$$ModulesResponseImplFromJson(
  Map<String, dynamic> json,
) => _$ModulesResponseImpl(
  data: (json['data'] as List<dynamic>)
      .map((e) => Module.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$$ModulesResponseImplToJson(
  _$ModulesResponseImpl instance,
) => <String, dynamic>{'data': instance.data.map((e) => e.toJson()).toList()};
