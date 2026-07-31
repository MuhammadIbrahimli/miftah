// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'badge.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BadgeImpl _$$BadgeImplFromJson(Map<String, dynamic> json) => _$BadgeImpl(
  id: (json['id'] as num).toInt(),
  code: json['code'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  iconName: json['icon_name'] as String,
  earned: json['earned'] as bool? ?? false,
  earnedAt: json['earned_at'] == null
      ? null
      : DateTime.parse(json['earned_at'] as String),
);

Map<String, dynamic> _$$BadgeImplToJson(_$BadgeImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'title': instance.title,
      'description': instance.description,
      'icon_name': instance.iconName,
      'earned': instance.earned,
      'earned_at': instance.earnedAt?.toIso8601String(),
    };
