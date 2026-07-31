// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dua.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Dua _$DuaFromJson(Map<String, dynamic> json) {
  return _Dua.fromJson(json);
}

/// @nodoc
mixin _$Dua {
  String get id => throw _privateConstructorUsedError;
  String get lessonId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get arabicText => throw _privateConstructorUsedError;
  String get transliteration => throw _privateConstructorUsedError;
  String get translationRu => throw _privateConstructorUsedError;
  String get audioFile => throw _privateConstructorUsedError;

  /// Serializes this Dua to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Dua
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DuaCopyWith<Dua> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DuaCopyWith<$Res> {
  factory $DuaCopyWith(Dua value, $Res Function(Dua) then) =
      _$DuaCopyWithImpl<$Res, Dua>;
  @useResult
  $Res call({
    String id,
    String lessonId,
    String title,
    String arabicText,
    String transliteration,
    String translationRu,
    String audioFile,
  });
}

/// @nodoc
class _$DuaCopyWithImpl<$Res, $Val extends Dua> implements $DuaCopyWith<$Res> {
  _$DuaCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Dua
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? lessonId = null,
    Object? title = null,
    Object? arabicText = null,
    Object? transliteration = null,
    Object? translationRu = null,
    Object? audioFile = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            lessonId: null == lessonId
                ? _value.lessonId
                : lessonId // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            arabicText: null == arabicText
                ? _value.arabicText
                : arabicText // ignore: cast_nullable_to_non_nullable
                      as String,
            transliteration: null == transliteration
                ? _value.transliteration
                : transliteration // ignore: cast_nullable_to_non_nullable
                      as String,
            translationRu: null == translationRu
                ? _value.translationRu
                : translationRu // ignore: cast_nullable_to_non_nullable
                      as String,
            audioFile: null == audioFile
                ? _value.audioFile
                : audioFile // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$DuaImplCopyWith<$Res> implements $DuaCopyWith<$Res> {
  factory _$$DuaImplCopyWith(_$DuaImpl value, $Res Function(_$DuaImpl) then) =
      __$$DuaImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String lessonId,
    String title,
    String arabicText,
    String transliteration,
    String translationRu,
    String audioFile,
  });
}

/// @nodoc
class __$$DuaImplCopyWithImpl<$Res> extends _$DuaCopyWithImpl<$Res, _$DuaImpl>
    implements _$$DuaImplCopyWith<$Res> {
  __$$DuaImplCopyWithImpl(_$DuaImpl _value, $Res Function(_$DuaImpl) _then)
    : super(_value, _then);

  /// Create a copy of Dua
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? lessonId = null,
    Object? title = null,
    Object? arabicText = null,
    Object? transliteration = null,
    Object? translationRu = null,
    Object? audioFile = null,
  }) {
    return _then(
      _$DuaImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        lessonId: null == lessonId
            ? _value.lessonId
            : lessonId // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        arabicText: null == arabicText
            ? _value.arabicText
            : arabicText // ignore: cast_nullable_to_non_nullable
                  as String,
        transliteration: null == transliteration
            ? _value.transliteration
            : transliteration // ignore: cast_nullable_to_non_nullable
                  as String,
        translationRu: null == translationRu
            ? _value.translationRu
            : translationRu // ignore: cast_nullable_to_non_nullable
                  as String,
        audioFile: null == audioFile
            ? _value.audioFile
            : audioFile // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$DuaImpl implements _Dua {
  const _$DuaImpl({
    required this.id,
    required this.lessonId,
    required this.title,
    this.arabicText = '',
    this.transliteration = '',
    this.translationRu = '',
    this.audioFile = '',
  });

  factory _$DuaImpl.fromJson(Map<String, dynamic> json) =>
      _$$DuaImplFromJson(json);

  @override
  final String id;
  @override
  final String lessonId;
  @override
  final String title;
  @override
  @JsonKey()
  final String arabicText;
  @override
  @JsonKey()
  final String transliteration;
  @override
  @JsonKey()
  final String translationRu;
  @override
  @JsonKey()
  final String audioFile;

  @override
  String toString() {
    return 'Dua(id: $id, lessonId: $lessonId, title: $title, arabicText: $arabicText, transliteration: $transliteration, translationRu: $translationRu, audioFile: $audioFile)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DuaImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.lessonId, lessonId) ||
                other.lessonId == lessonId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.arabicText, arabicText) ||
                other.arabicText == arabicText) &&
            (identical(other.transliteration, transliteration) ||
                other.transliteration == transliteration) &&
            (identical(other.translationRu, translationRu) ||
                other.translationRu == translationRu) &&
            (identical(other.audioFile, audioFile) ||
                other.audioFile == audioFile));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    lessonId,
    title,
    arabicText,
    transliteration,
    translationRu,
    audioFile,
  );

  /// Create a copy of Dua
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DuaImplCopyWith<_$DuaImpl> get copyWith =>
      __$$DuaImplCopyWithImpl<_$DuaImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DuaImplToJson(this);
  }
}

abstract class _Dua implements Dua {
  const factory _Dua({
    required final String id,
    required final String lessonId,
    required final String title,
    final String arabicText,
    final String transliteration,
    final String translationRu,
    final String audioFile,
  }) = _$DuaImpl;

  factory _Dua.fromJson(Map<String, dynamic> json) = _$DuaImpl.fromJson;

  @override
  String get id;
  @override
  String get lessonId;
  @override
  String get title;
  @override
  String get arabicText;
  @override
  String get transliteration;
  @override
  String get translationRu;
  @override
  String get audioFile;

  /// Create a copy of Dua
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DuaImplCopyWith<_$DuaImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
