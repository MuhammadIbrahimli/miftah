// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'badges_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

BadgesResponse _$BadgesResponseFromJson(Map<String, dynamic> json) {
  return _BadgesResponse.fromJson(json);
}

/// @nodoc
mixin _$BadgesResponse {
  List<Badge> get data => throw _privateConstructorUsedError;

  /// Serializes this BadgesResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BadgesResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BadgesResponseCopyWith<BadgesResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BadgesResponseCopyWith<$Res> {
  factory $BadgesResponseCopyWith(
    BadgesResponse value,
    $Res Function(BadgesResponse) then,
  ) = _$BadgesResponseCopyWithImpl<$Res, BadgesResponse>;
  @useResult
  $Res call({List<Badge> data});
}

/// @nodoc
class _$BadgesResponseCopyWithImpl<$Res, $Val extends BadgesResponse>
    implements $BadgesResponseCopyWith<$Res> {
  _$BadgesResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BadgesResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? data = null}) {
    return _then(
      _value.copyWith(
            data: null == data
                ? _value.data
                : data // ignore: cast_nullable_to_non_nullable
                      as List<Badge>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$BadgesResponseImplCopyWith<$Res>
    implements $BadgesResponseCopyWith<$Res> {
  factory _$$BadgesResponseImplCopyWith(
    _$BadgesResponseImpl value,
    $Res Function(_$BadgesResponseImpl) then,
  ) = __$$BadgesResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<Badge> data});
}

/// @nodoc
class __$$BadgesResponseImplCopyWithImpl<$Res>
    extends _$BadgesResponseCopyWithImpl<$Res, _$BadgesResponseImpl>
    implements _$$BadgesResponseImplCopyWith<$Res> {
  __$$BadgesResponseImplCopyWithImpl(
    _$BadgesResponseImpl _value,
    $Res Function(_$BadgesResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of BadgesResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? data = null}) {
    return _then(
      _$BadgesResponseImpl(
        data: null == data
            ? _value._data
            : data // ignore: cast_nullable_to_non_nullable
                  as List<Badge>,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _$BadgesResponseImpl implements _BadgesResponse {
  const _$BadgesResponseImpl({required final List<Badge> data}) : _data = data;

  factory _$BadgesResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$BadgesResponseImplFromJson(json);

  final List<Badge> _data;
  @override
  List<Badge> get data {
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_data);
  }

  @override
  String toString() {
    return 'BadgesResponse(data: $data)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BadgesResponseImpl &&
            const DeepCollectionEquality().equals(other._data, _data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_data));

  /// Create a copy of BadgesResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BadgesResponseImplCopyWith<_$BadgesResponseImpl> get copyWith =>
      __$$BadgesResponseImplCopyWithImpl<_$BadgesResponseImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$BadgesResponseImplToJson(this);
  }
}

abstract class _BadgesResponse implements BadgesResponse {
  const factory _BadgesResponse({required final List<Badge> data}) =
      _$BadgesResponseImpl;

  factory _BadgesResponse.fromJson(Map<String, dynamic> json) =
      _$BadgesResponseImpl.fromJson;

  @override
  List<Badge> get data;

  /// Create a copy of BadgesResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BadgesResponseImplCopyWith<_$BadgesResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
