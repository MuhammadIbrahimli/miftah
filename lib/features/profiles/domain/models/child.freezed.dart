// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'child.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Child _$ChildFromJson(Map<String, dynamic> json) {
  return _Child.fromJson(json);
}

/// @nodoc
mixin _$Child {
  String get id => throw _privateConstructorUsedError;
  int get parentId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  int get age => throw _privateConstructorUsedError;
  String get avatarId => throw _privateConstructorUsedError;
  String get paletteId => throw _privateConstructorUsedError;
  String get themeId => throw _privateConstructorUsedError;
  String get avatarFrameId => throw _privateConstructorUsedError;
  bool get hasPin => throw _privateConstructorUsedError;
  int get currentStreak => throw _privateConstructorUsedError;
  int get longestStreak => throw _privateConstructorUsedError;
  DateTime? get lastActivityDate => throw _privateConstructorUsedError;
  int get totalPoints => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this Child to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Child
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChildCopyWith<Child> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChildCopyWith<$Res> {
  factory $ChildCopyWith(Child value, $Res Function(Child) then) =
      _$ChildCopyWithImpl<$Res, Child>;
  @useResult
  $Res call({
    String id,
    int parentId,
    String name,
    int age,
    String avatarId,
    String paletteId,
    String themeId,
    String avatarFrameId,
    bool hasPin,
    int currentStreak,
    int longestStreak,
    DateTime? lastActivityDate,
    int totalPoints,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$ChildCopyWithImpl<$Res, $Val extends Child>
    implements $ChildCopyWith<$Res> {
  _$ChildCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Child
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? parentId = null,
    Object? name = null,
    Object? age = null,
    Object? avatarId = null,
    Object? paletteId = null,
    Object? themeId = null,
    Object? avatarFrameId = null,
    Object? hasPin = null,
    Object? currentStreak = null,
    Object? longestStreak = null,
    Object? lastActivityDate = freezed,
    Object? totalPoints = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            parentId: null == parentId
                ? _value.parentId
                : parentId // ignore: cast_nullable_to_non_nullable
                      as int,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            age: null == age
                ? _value.age
                : age // ignore: cast_nullable_to_non_nullable
                      as int,
            avatarId: null == avatarId
                ? _value.avatarId
                : avatarId // ignore: cast_nullable_to_non_nullable
                      as String,
            paletteId: null == paletteId
                ? _value.paletteId
                : paletteId // ignore: cast_nullable_to_non_nullable
                      as String,
            themeId: null == themeId
                ? _value.themeId
                : themeId // ignore: cast_nullable_to_non_nullable
                      as String,
            avatarFrameId: null == avatarFrameId
                ? _value.avatarFrameId
                : avatarFrameId // ignore: cast_nullable_to_non_nullable
                      as String,
            hasPin: null == hasPin
                ? _value.hasPin
                : hasPin // ignore: cast_nullable_to_non_nullable
                      as bool,
            currentStreak: null == currentStreak
                ? _value.currentStreak
                : currentStreak // ignore: cast_nullable_to_non_nullable
                      as int,
            longestStreak: null == longestStreak
                ? _value.longestStreak
                : longestStreak // ignore: cast_nullable_to_non_nullable
                      as int,
            lastActivityDate: freezed == lastActivityDate
                ? _value.lastActivityDate
                : lastActivityDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            totalPoints: null == totalPoints
                ? _value.totalPoints
                : totalPoints // ignore: cast_nullable_to_non_nullable
                      as int,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            updatedAt: null == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ChildImplCopyWith<$Res> implements $ChildCopyWith<$Res> {
  factory _$$ChildImplCopyWith(
    _$ChildImpl value,
    $Res Function(_$ChildImpl) then,
  ) = __$$ChildImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    int parentId,
    String name,
    int age,
    String avatarId,
    String paletteId,
    String themeId,
    String avatarFrameId,
    bool hasPin,
    int currentStreak,
    int longestStreak,
    DateTime? lastActivityDate,
    int totalPoints,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class __$$ChildImplCopyWithImpl<$Res>
    extends _$ChildCopyWithImpl<$Res, _$ChildImpl>
    implements _$$ChildImplCopyWith<$Res> {
  __$$ChildImplCopyWithImpl(
    _$ChildImpl _value,
    $Res Function(_$ChildImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Child
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? parentId = null,
    Object? name = null,
    Object? age = null,
    Object? avatarId = null,
    Object? paletteId = null,
    Object? themeId = null,
    Object? avatarFrameId = null,
    Object? hasPin = null,
    Object? currentStreak = null,
    Object? longestStreak = null,
    Object? lastActivityDate = freezed,
    Object? totalPoints = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _$ChildImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        parentId: null == parentId
            ? _value.parentId
            : parentId // ignore: cast_nullable_to_non_nullable
                  as int,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        age: null == age
            ? _value.age
            : age // ignore: cast_nullable_to_non_nullable
                  as int,
        avatarId: null == avatarId
            ? _value.avatarId
            : avatarId // ignore: cast_nullable_to_non_nullable
                  as String,
        paletteId: null == paletteId
            ? _value.paletteId
            : paletteId // ignore: cast_nullable_to_non_nullable
                  as String,
        themeId: null == themeId
            ? _value.themeId
            : themeId // ignore: cast_nullable_to_non_nullable
                  as String,
        avatarFrameId: null == avatarFrameId
            ? _value.avatarFrameId
            : avatarFrameId // ignore: cast_nullable_to_non_nullable
                  as String,
        hasPin: null == hasPin
            ? _value.hasPin
            : hasPin // ignore: cast_nullable_to_non_nullable
                  as bool,
        currentStreak: null == currentStreak
            ? _value.currentStreak
            : currentStreak // ignore: cast_nullable_to_non_nullable
                  as int,
        longestStreak: null == longestStreak
            ? _value.longestStreak
            : longestStreak // ignore: cast_nullable_to_non_nullable
                  as int,
        lastActivityDate: freezed == lastActivityDate
            ? _value.lastActivityDate
            : lastActivityDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        totalPoints: null == totalPoints
            ? _value.totalPoints
            : totalPoints // ignore: cast_nullable_to_non_nullable
                  as int,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        updatedAt: null == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$ChildImpl implements _Child {
  const _$ChildImpl({
    required this.id,
    required this.parentId,
    required this.name,
    required this.age,
    required this.avatarId,
    this.paletteId = 'olive',
    this.themeId = 'book',
    this.avatarFrameId = 'plain',
    this.hasPin = false,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastActivityDate,
    this.totalPoints = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory _$ChildImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChildImplFromJson(json);

  @override
  final String id;
  @override
  final int parentId;
  @override
  final String name;
  @override
  final int age;
  @override
  final String avatarId;
  @override
  @JsonKey()
  final String paletteId;
  @override
  @JsonKey()
  final String themeId;
  @override
  @JsonKey()
  final String avatarFrameId;
  @override
  @JsonKey()
  final bool hasPin;
  @override
  @JsonKey()
  final int currentStreak;
  @override
  @JsonKey()
  final int longestStreak;
  @override
  final DateTime? lastActivityDate;
  @override
  @JsonKey()
  final int totalPoints;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'Child(id: $id, parentId: $parentId, name: $name, age: $age, avatarId: $avatarId, paletteId: $paletteId, themeId: $themeId, avatarFrameId: $avatarFrameId, hasPin: $hasPin, currentStreak: $currentStreak, longestStreak: $longestStreak, lastActivityDate: $lastActivityDate, totalPoints: $totalPoints, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChildImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.parentId, parentId) ||
                other.parentId == parentId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.age, age) || other.age == age) &&
            (identical(other.avatarId, avatarId) ||
                other.avatarId == avatarId) &&
            (identical(other.paletteId, paletteId) ||
                other.paletteId == paletteId) &&
            (identical(other.themeId, themeId) || other.themeId == themeId) &&
            (identical(other.avatarFrameId, avatarFrameId) ||
                other.avatarFrameId == avatarFrameId) &&
            (identical(other.hasPin, hasPin) || other.hasPin == hasPin) &&
            (identical(other.currentStreak, currentStreak) ||
                other.currentStreak == currentStreak) &&
            (identical(other.longestStreak, longestStreak) ||
                other.longestStreak == longestStreak) &&
            (identical(other.lastActivityDate, lastActivityDate) ||
                other.lastActivityDate == lastActivityDate) &&
            (identical(other.totalPoints, totalPoints) ||
                other.totalPoints == totalPoints) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    parentId,
    name,
    age,
    avatarId,
    paletteId,
    themeId,
    avatarFrameId,
    hasPin,
    currentStreak,
    longestStreak,
    lastActivityDate,
    totalPoints,
    createdAt,
    updatedAt,
  );

  /// Create a copy of Child
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChildImplCopyWith<_$ChildImpl> get copyWith =>
      __$$ChildImplCopyWithImpl<_$ChildImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ChildImplToJson(this);
  }
}

abstract class _Child implements Child {
  const factory _Child({
    required final String id,
    required final int parentId,
    required final String name,
    required final int age,
    required final String avatarId,
    final String paletteId,
    final String themeId,
    final String avatarFrameId,
    final bool hasPin,
    final int currentStreak,
    final int longestStreak,
    final DateTime? lastActivityDate,
    final int totalPoints,
    required final DateTime createdAt,
    required final DateTime updatedAt,
  }) = _$ChildImpl;

  factory _Child.fromJson(Map<String, dynamic> json) = _$ChildImpl.fromJson;

  @override
  String get id;
  @override
  int get parentId;
  @override
  String get name;
  @override
  int get age;
  @override
  String get avatarId;
  @override
  String get paletteId;
  @override
  String get themeId;
  @override
  String get avatarFrameId;
  @override
  bool get hasPin;
  @override
  int get currentStreak;
  @override
  int get longestStreak;
  @override
  DateTime? get lastActivityDate;
  @override
  int get totalPoints;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of Child
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChildImplCopyWith<_$ChildImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
