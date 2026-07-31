// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'children_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ChildrenResponse _$ChildrenResponseFromJson(Map<String, dynamic> json) {
  return _ChildrenResponse.fromJson(json);
}

/// @nodoc
mixin _$ChildrenResponse {
  List<Child> get data => throw _privateConstructorUsedError;

  /// Serializes this ChildrenResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ChildrenResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChildrenResponseCopyWith<ChildrenResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChildrenResponseCopyWith<$Res> {
  factory $ChildrenResponseCopyWith(
    ChildrenResponse value,
    $Res Function(ChildrenResponse) then,
  ) = _$ChildrenResponseCopyWithImpl<$Res, ChildrenResponse>;
  @useResult
  $Res call({List<Child> data});
}

/// @nodoc
class _$ChildrenResponseCopyWithImpl<$Res, $Val extends ChildrenResponse>
    implements $ChildrenResponseCopyWith<$Res> {
  _$ChildrenResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChildrenResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? data = null}) {
    return _then(
      _value.copyWith(
            data: null == data
                ? _value.data
                : data // ignore: cast_nullable_to_non_nullable
                      as List<Child>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ChildrenResponseImplCopyWith<$Res>
    implements $ChildrenResponseCopyWith<$Res> {
  factory _$$ChildrenResponseImplCopyWith(
    _$ChildrenResponseImpl value,
    $Res Function(_$ChildrenResponseImpl) then,
  ) = __$$ChildrenResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<Child> data});
}

/// @nodoc
class __$$ChildrenResponseImplCopyWithImpl<$Res>
    extends _$ChildrenResponseCopyWithImpl<$Res, _$ChildrenResponseImpl>
    implements _$$ChildrenResponseImplCopyWith<$Res> {
  __$$ChildrenResponseImplCopyWithImpl(
    _$ChildrenResponseImpl _value,
    $Res Function(_$ChildrenResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ChildrenResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? data = null}) {
    return _then(
      _$ChildrenResponseImpl(
        data: null == data
            ? _value._data
            : data // ignore: cast_nullable_to_non_nullable
                  as List<Child>,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _$ChildrenResponseImpl implements _ChildrenResponse {
  const _$ChildrenResponseImpl({required final List<Child> data})
    : _data = data;

  factory _$ChildrenResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChildrenResponseImplFromJson(json);

  final List<Child> _data;
  @override
  List<Child> get data {
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_data);
  }

  @override
  String toString() {
    return 'ChildrenResponse(data: $data)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChildrenResponseImpl &&
            const DeepCollectionEquality().equals(other._data, _data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_data));

  /// Create a copy of ChildrenResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChildrenResponseImplCopyWith<_$ChildrenResponseImpl> get copyWith =>
      __$$ChildrenResponseImplCopyWithImpl<_$ChildrenResponseImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ChildrenResponseImplToJson(this);
  }
}

abstract class _ChildrenResponse implements ChildrenResponse {
  const factory _ChildrenResponse({required final List<Child> data}) =
      _$ChildrenResponseImpl;

  factory _ChildrenResponse.fromJson(Map<String, dynamic> json) =
      _$ChildrenResponseImpl.fromJson;

  @override
  List<Child> get data;

  /// Create a copy of ChildrenResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChildrenResponseImplCopyWith<_$ChildrenResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
