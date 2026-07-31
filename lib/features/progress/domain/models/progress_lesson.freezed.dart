// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'progress_lesson.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ProgressLesson _$ProgressLessonFromJson(Map<String, dynamic> json) {
  return _ProgressLesson.fromJson(json);
}

/// @nodoc
mixin _$ProgressLesson {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get moduleId => throw _privateConstructorUsedError;
  int get order => throw _privateConstructorUsedError;

  /// Serializes this ProgressLesson to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ProgressLesson
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ProgressLessonCopyWith<ProgressLesson> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProgressLessonCopyWith<$Res> {
  factory $ProgressLessonCopyWith(
    ProgressLesson value,
    $Res Function(ProgressLesson) then,
  ) = _$ProgressLessonCopyWithImpl<$Res, ProgressLesson>;
  @useResult
  $Res call({String id, String title, String moduleId, int order});
}

/// @nodoc
class _$ProgressLessonCopyWithImpl<$Res, $Val extends ProgressLesson>
    implements $ProgressLessonCopyWith<$Res> {
  _$ProgressLessonCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ProgressLesson
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? moduleId = null,
    Object? order = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            moduleId: null == moduleId
                ? _value.moduleId
                : moduleId // ignore: cast_nullable_to_non_nullable
                      as String,
            order: null == order
                ? _value.order
                : order // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ProgressLessonImplCopyWith<$Res>
    implements $ProgressLessonCopyWith<$Res> {
  factory _$$ProgressLessonImplCopyWith(
    _$ProgressLessonImpl value,
    $Res Function(_$ProgressLessonImpl) then,
  ) = __$$ProgressLessonImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id, String title, String moduleId, int order});
}

/// @nodoc
class __$$ProgressLessonImplCopyWithImpl<$Res>
    extends _$ProgressLessonCopyWithImpl<$Res, _$ProgressLessonImpl>
    implements _$$ProgressLessonImplCopyWith<$Res> {
  __$$ProgressLessonImplCopyWithImpl(
    _$ProgressLessonImpl _value,
    $Res Function(_$ProgressLessonImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ProgressLesson
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? moduleId = null,
    Object? order = null,
  }) {
    return _then(
      _$ProgressLessonImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        moduleId: null == moduleId
            ? _value.moduleId
            : moduleId // ignore: cast_nullable_to_non_nullable
                  as String,
        order: null == order
            ? _value.order
            : order // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$ProgressLessonImpl implements _ProgressLesson {
  const _$ProgressLessonImpl({
    required this.id,
    required this.title,
    required this.moduleId,
    required this.order,
  });

  factory _$ProgressLessonImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProgressLessonImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String moduleId;
  @override
  final int order;

  @override
  String toString() {
    return 'ProgressLesson(id: $id, title: $title, moduleId: $moduleId, order: $order)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProgressLessonImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.moduleId, moduleId) ||
                other.moduleId == moduleId) &&
            (identical(other.order, order) || other.order == order));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, title, moduleId, order);

  /// Create a copy of ProgressLesson
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ProgressLessonImplCopyWith<_$ProgressLessonImpl> get copyWith =>
      __$$ProgressLessonImplCopyWithImpl<_$ProgressLessonImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ProgressLessonImplToJson(this);
  }
}

abstract class _ProgressLesson implements ProgressLesson {
  const factory _ProgressLesson({
    required final String id,
    required final String title,
    required final String moduleId,
    required final int order,
  }) = _$ProgressLessonImpl;

  factory _ProgressLesson.fromJson(Map<String, dynamic> json) =
      _$ProgressLessonImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get moduleId;
  @override
  int get order;

  /// Create a copy of ProgressLesson
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ProgressLessonImplCopyWith<_$ProgressLessonImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
