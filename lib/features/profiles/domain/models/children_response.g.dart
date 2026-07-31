// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'children_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ChildrenResponseImpl _$$ChildrenResponseImplFromJson(
  Map<String, dynamic> json,
) => _$ChildrenResponseImpl(
  data: (json['data'] as List<dynamic>)
      .map((e) => Child.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$$ChildrenResponseImplToJson(
  _$ChildrenResponseImpl instance,
) => <String, dynamic>{'data': instance.data.map((e) => e.toJson()).toList()};
