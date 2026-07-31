// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'story_scene.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

StoryScene _$StorySceneFromJson(Map<String, dynamic> json) {
  return _StoryScene.fromJson(json);
}

/// @nodoc
mixin _$StoryScene {
  String get id => throw _privateConstructorUsedError;
  String get lessonId => throw _privateConstructorUsedError;
  int get sceneOrder => throw _privateConstructorUsedError;
  String get textRu => throw _privateConstructorUsedError;
  String get illustrationRef => throw _privateConstructorUsedError;
  String get audioFile => throw _privateConstructorUsedError;

  /// Serializes this StoryScene to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of StoryScene
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StorySceneCopyWith<StoryScene> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StorySceneCopyWith<$Res> {
  factory $StorySceneCopyWith(
    StoryScene value,
    $Res Function(StoryScene) then,
  ) = _$StorySceneCopyWithImpl<$Res, StoryScene>;
  @useResult
  $Res call({
    String id,
    String lessonId,
    int sceneOrder,
    String textRu,
    String illustrationRef,
    String audioFile,
  });
}

/// @nodoc
class _$StorySceneCopyWithImpl<$Res, $Val extends StoryScene>
    implements $StorySceneCopyWith<$Res> {
  _$StorySceneCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StoryScene
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? lessonId = null,
    Object? sceneOrder = null,
    Object? textRu = null,
    Object? illustrationRef = null,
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
            sceneOrder: null == sceneOrder
                ? _value.sceneOrder
                : sceneOrder // ignore: cast_nullable_to_non_nullable
                      as int,
            textRu: null == textRu
                ? _value.textRu
                : textRu // ignore: cast_nullable_to_non_nullable
                      as String,
            illustrationRef: null == illustrationRef
                ? _value.illustrationRef
                : illustrationRef // ignore: cast_nullable_to_non_nullable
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
abstract class _$$StorySceneImplCopyWith<$Res>
    implements $StorySceneCopyWith<$Res> {
  factory _$$StorySceneImplCopyWith(
    _$StorySceneImpl value,
    $Res Function(_$StorySceneImpl) then,
  ) = __$$StorySceneImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String lessonId,
    int sceneOrder,
    String textRu,
    String illustrationRef,
    String audioFile,
  });
}

/// @nodoc
class __$$StorySceneImplCopyWithImpl<$Res>
    extends _$StorySceneCopyWithImpl<$Res, _$StorySceneImpl>
    implements _$$StorySceneImplCopyWith<$Res> {
  __$$StorySceneImplCopyWithImpl(
    _$StorySceneImpl _value,
    $Res Function(_$StorySceneImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of StoryScene
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? lessonId = null,
    Object? sceneOrder = null,
    Object? textRu = null,
    Object? illustrationRef = null,
    Object? audioFile = null,
  }) {
    return _then(
      _$StorySceneImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        lessonId: null == lessonId
            ? _value.lessonId
            : lessonId // ignore: cast_nullable_to_non_nullable
                  as String,
        sceneOrder: null == sceneOrder
            ? _value.sceneOrder
            : sceneOrder // ignore: cast_nullable_to_non_nullable
                  as int,
        textRu: null == textRu
            ? _value.textRu
            : textRu // ignore: cast_nullable_to_non_nullable
                  as String,
        illustrationRef: null == illustrationRef
            ? _value.illustrationRef
            : illustrationRef // ignore: cast_nullable_to_non_nullable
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
class _$StorySceneImpl implements _StoryScene {
  const _$StorySceneImpl({
    required this.id,
    required this.lessonId,
    required this.sceneOrder,
    required this.textRu,
    this.illustrationRef = '',
    this.audioFile = '',
  });

  factory _$StorySceneImpl.fromJson(Map<String, dynamic> json) =>
      _$$StorySceneImplFromJson(json);

  @override
  final String id;
  @override
  final String lessonId;
  @override
  final int sceneOrder;
  @override
  final String textRu;
  @override
  @JsonKey()
  final String illustrationRef;
  @override
  @JsonKey()
  final String audioFile;

  @override
  String toString() {
    return 'StoryScene(id: $id, lessonId: $lessonId, sceneOrder: $sceneOrder, textRu: $textRu, illustrationRef: $illustrationRef, audioFile: $audioFile)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StorySceneImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.lessonId, lessonId) ||
                other.lessonId == lessonId) &&
            (identical(other.sceneOrder, sceneOrder) ||
                other.sceneOrder == sceneOrder) &&
            (identical(other.textRu, textRu) || other.textRu == textRu) &&
            (identical(other.illustrationRef, illustrationRef) ||
                other.illustrationRef == illustrationRef) &&
            (identical(other.audioFile, audioFile) ||
                other.audioFile == audioFile));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    lessonId,
    sceneOrder,
    textRu,
    illustrationRef,
    audioFile,
  );

  /// Create a copy of StoryScene
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StorySceneImplCopyWith<_$StorySceneImpl> get copyWith =>
      __$$StorySceneImplCopyWithImpl<_$StorySceneImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$StorySceneImplToJson(this);
  }
}

abstract class _StoryScene implements StoryScene {
  const factory _StoryScene({
    required final String id,
    required final String lessonId,
    required final int sceneOrder,
    required final String textRu,
    final String illustrationRef,
    final String audioFile,
  }) = _$StorySceneImpl;

  factory _StoryScene.fromJson(Map<String, dynamic> json) =
      _$StorySceneImpl.fromJson;

  @override
  String get id;
  @override
  String get lessonId;
  @override
  int get sceneOrder;
  @override
  String get textRu;
  @override
  String get illustrationRef;
  @override
  String get audioFile;

  /// Create a copy of StoryScene
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StorySceneImplCopyWith<_$StorySceneImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
