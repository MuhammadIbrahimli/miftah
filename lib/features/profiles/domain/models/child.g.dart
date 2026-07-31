// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ChildImpl _$$ChildImplFromJson(Map<String, dynamic> json) => _$ChildImpl(
  id: json['id'] as String,
  parentId: (json['parent_id'] as num).toInt(),
  name: json['name'] as String,
  ageGroup: json['age_group'] as String,
  avatarId: json['avatar_id'] as String,
  hasPin: json['has_pin'] as bool? ?? false,
  currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
  longestStreak: (json['longest_streak'] as num?)?.toInt() ?? 0,
  lastActivityDate: json['last_activity_date'] == null
      ? null
      : DateTime.parse(json['last_activity_date'] as String),
  totalPoints: (json['total_points'] as num?)?.toInt() ?? 0,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$$ChildImplToJson(_$ChildImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'parent_id': instance.parentId,
      'name': instance.name,
      'age_group': instance.ageGroup,
      'avatar_id': instance.avatarId,
      'has_pin': instance.hasPin,
      'current_streak': instance.currentStreak,
      'longest_streak': instance.longestStreak,
      'last_activity_date': instance.lastActivityDate?.toIso8601String(),
      'total_points': instance.totalPoints,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
