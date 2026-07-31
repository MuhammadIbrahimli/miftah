// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'modules_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ModulesResponse _$ModulesResponseFromJson(Map<String, dynamic> json) {
  return _ModulesResponse.fromJson(json);
}

/// @nodoc
mixin _$ModulesResponse {
  List<Module> get data => throw _privateConstructorUsedError;

  /// Serializes this ModulesResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ModulesResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ModulesResponseCopyWith<ModulesResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ModulesResponseCopyWith<$Res> {
  factory $ModulesResponseCopyWith(
    ModulesResponse value,
    $Res Function(ModulesResponse) then,
  ) = _$ModulesResponseCopyWithImpl<$Res, ModulesResponse>;
  @useResult
  $Res call({List<Module> data});
}

/// @nodoc
class _$ModulesResponseCopyWithImpl<$Res, $Val extends ModulesResponse>
    implements $ModulesResponseCopyWith<$Res> {
  _$ModulesResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ModulesResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? data = null}) {
    return _then(
      _value.copyWith(
            data: null == data
                ? _value.data
                : data // ignore: cast_nullable_to_non_nullable
                      as List<Module>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ModulesResponseImplCopyWith<$Res>
    implements $ModulesResponseCopyWith<$Res> {
  factory _$$ModulesResponseImplCopyWith(
    _$ModulesResponseImpl value,
    $Res Function(_$ModulesResponseImpl) then,
  ) = __$$ModulesResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<Module> data});
}

/// @nodoc
class __$$ModulesResponseImplCopyWithImpl<$Res>
    extends _$ModulesResponseCopyWithImpl<$Res, _$ModulesResponseImpl>
    implements _$$ModulesResponseImplCopyWith<$Res> {
  __$$ModulesResponseImplCopyWithImpl(
    _$ModulesResponseImpl _value,
    $Res Function(_$ModulesResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ModulesResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? data = null}) {
    return _then(
      _$ModulesResponseImpl(
        data: null == data
            ? _value._data
            : data // ignore: cast_nullable_to_non_nullable
                  as List<Module>,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _$ModulesResponseImpl implements _ModulesResponse {
  const _$ModulesResponseImpl({required final List<Module> data})
    : _data = data;

  factory _$ModulesResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$ModulesResponseImplFromJson(json);

  final List<Module> _data;
  @override
  List<Module> get data {
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_data);
  }

  @override
  String toString() {
    return 'ModulesResponse(data: $data)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ModulesResponseImpl &&
            const DeepCollectionEquality().equals(other._data, _data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_data));

  /// Create a copy of ModulesResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ModulesResponseImplCopyWith<_$ModulesResponseImpl> get copyWith =>
      __$$ModulesResponseImplCopyWithImpl<_$ModulesResponseImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ModulesResponseImplToJson(this);
  }
}

abstract class _ModulesResponse implements ModulesResponse {
  const factory _ModulesResponse({required final List<Module> data}) =
      _$ModulesResponseImpl;

  factory _ModulesResponse.fromJson(Map<String, dynamic> json) =
      _$ModulesResponseImpl.fromJson;

  @override
  List<Module> get data;

  /// Create a copy of ModulesResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ModulesResponseImplCopyWith<_$ModulesResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
