// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'progress_list_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ProgressListResponse _$ProgressListResponseFromJson(Map<String, dynamic> json) {
  return _ProgressListResponse.fromJson(json);
}

/// @nodoc
mixin _$ProgressListResponse {
  List<Progress> get data => throw _privateConstructorUsedError;

  /// Serializes this ProgressListResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ProgressListResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ProgressListResponseCopyWith<ProgressListResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProgressListResponseCopyWith<$Res> {
  factory $ProgressListResponseCopyWith(
    ProgressListResponse value,
    $Res Function(ProgressListResponse) then,
  ) = _$ProgressListResponseCopyWithImpl<$Res, ProgressListResponse>;
  @useResult
  $Res call({List<Progress> data});
}

/// @nodoc
class _$ProgressListResponseCopyWithImpl<
  $Res,
  $Val extends ProgressListResponse
>
    implements $ProgressListResponseCopyWith<$Res> {
  _$ProgressListResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ProgressListResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? data = null}) {
    return _then(
      _value.copyWith(
            data: null == data
                ? _value.data
                : data // ignore: cast_nullable_to_non_nullable
                      as List<Progress>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ProgressListResponseImplCopyWith<$Res>
    implements $ProgressListResponseCopyWith<$Res> {
  factory _$$ProgressListResponseImplCopyWith(
    _$ProgressListResponseImpl value,
    $Res Function(_$ProgressListResponseImpl) then,
  ) = __$$ProgressListResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<Progress> data});
}

/// @nodoc
class __$$ProgressListResponseImplCopyWithImpl<$Res>
    extends _$ProgressListResponseCopyWithImpl<$Res, _$ProgressListResponseImpl>
    implements _$$ProgressListResponseImplCopyWith<$Res> {
  __$$ProgressListResponseImplCopyWithImpl(
    _$ProgressListResponseImpl _value,
    $Res Function(_$ProgressListResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ProgressListResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? data = null}) {
    return _then(
      _$ProgressListResponseImpl(
        data: null == data
            ? _value._data
            : data // ignore: cast_nullable_to_non_nullable
                  as List<Progress>,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _$ProgressListResponseImpl implements _ProgressListResponse {
  const _$ProgressListResponseImpl({required final List<Progress> data})
    : _data = data;

  factory _$ProgressListResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProgressListResponseImplFromJson(json);

  final List<Progress> _data;
  @override
  List<Progress> get data {
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_data);
  }

  @override
  String toString() {
    return 'ProgressListResponse(data: $data)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProgressListResponseImpl &&
            const DeepCollectionEquality().equals(other._data, _data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_data));

  /// Create a copy of ProgressListResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ProgressListResponseImplCopyWith<_$ProgressListResponseImpl>
  get copyWith =>
      __$$ProgressListResponseImplCopyWithImpl<_$ProgressListResponseImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ProgressListResponseImplToJson(this);
  }
}

abstract class _ProgressListResponse implements ProgressListResponse {
  const factory _ProgressListResponse({required final List<Progress> data}) =
      _$ProgressListResponseImpl;

  factory _ProgressListResponse.fromJson(Map<String, dynamic> json) =
      _$ProgressListResponseImpl.fromJson;

  @override
  List<Progress> get data;

  /// Create a copy of ProgressListResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ProgressListResponseImplCopyWith<_$ProgressListResponseImpl>
  get copyWith => throw _privateConstructorUsedError;
}
