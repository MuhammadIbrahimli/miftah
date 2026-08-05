// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'story_chapter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

StoryChapter _$StoryChapterFromJson(Map<String, dynamic> json) {
  return _StoryChapter.fromJson(json);
}

/// @nodoc
mixin _$StoryChapter {
  String get id => throw _privateConstructorUsedError;
  String get lessonId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  int get order => throw _privateConstructorUsedError;
  String get audioFile => throw _privateConstructorUsedError;
  List<StoryBlock> get blocks => throw _privateConstructorUsedError;

  /// Serializes this StoryChapter to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of StoryChapter
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StoryChapterCopyWith<StoryChapter> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StoryChapterCopyWith<$Res> {
  factory $StoryChapterCopyWith(
    StoryChapter value,
    $Res Function(StoryChapter) then,
  ) = _$StoryChapterCopyWithImpl<$Res, StoryChapter>;
  @useResult
  $Res call({
    String id,
    String lessonId,
    String title,
    int order,
    String audioFile,
    List<StoryBlock> blocks,
  });
}

/// @nodoc
class _$StoryChapterCopyWithImpl<$Res, $Val extends StoryChapter>
    implements $StoryChapterCopyWith<$Res> {
  _$StoryChapterCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StoryChapter
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? lessonId = null,
    Object? title = null,
    Object? order = null,
    Object? audioFile = null,
    Object? blocks = null,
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
            order: null == order
                ? _value.order
                : order // ignore: cast_nullable_to_non_nullable
                      as int,
            audioFile: null == audioFile
                ? _value.audioFile
                : audioFile // ignore: cast_nullable_to_non_nullable
                      as String,
            blocks: null == blocks
                ? _value.blocks
                : blocks // ignore: cast_nullable_to_non_nullable
                      as List<StoryBlock>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$StoryChapterImplCopyWith<$Res>
    implements $StoryChapterCopyWith<$Res> {
  factory _$$StoryChapterImplCopyWith(
    _$StoryChapterImpl value,
    $Res Function(_$StoryChapterImpl) then,
  ) = __$$StoryChapterImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String lessonId,
    String title,
    int order,
    String audioFile,
    List<StoryBlock> blocks,
  });
}

/// @nodoc
class __$$StoryChapterImplCopyWithImpl<$Res>
    extends _$StoryChapterCopyWithImpl<$Res, _$StoryChapterImpl>
    implements _$$StoryChapterImplCopyWith<$Res> {
  __$$StoryChapterImplCopyWithImpl(
    _$StoryChapterImpl _value,
    $Res Function(_$StoryChapterImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of StoryChapter
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? lessonId = null,
    Object? title = null,
    Object? order = null,
    Object? audioFile = null,
    Object? blocks = null,
  }) {
    return _then(
      _$StoryChapterImpl(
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
        order: null == order
            ? _value.order
            : order // ignore: cast_nullable_to_non_nullable
                  as int,
        audioFile: null == audioFile
            ? _value.audioFile
            : audioFile // ignore: cast_nullable_to_non_nullable
                  as String,
        blocks: null == blocks
            ? _value._blocks
            : blocks // ignore: cast_nullable_to_non_nullable
                  as List<StoryBlock>,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class _$StoryChapterImpl implements _StoryChapter {
  const _$StoryChapterImpl({
    required this.id,
    required this.lessonId,
    required this.title,
    required this.order,
    this.audioFile = '',
    final List<StoryBlock> blocks = const <StoryBlock>[],
  }) : _blocks = blocks;

  factory _$StoryChapterImpl.fromJson(Map<String, dynamic> json) =>
      _$$StoryChapterImplFromJson(json);

  @override
  final String id;
  @override
  final String lessonId;
  @override
  final String title;
  @override
  final int order;
  @override
  @JsonKey()
  final String audioFile;
  final List<StoryBlock> _blocks;
  @override
  @JsonKey()
  List<StoryBlock> get blocks {
    if (_blocks is EqualUnmodifiableListView) return _blocks;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_blocks);
  }

  @override
  String toString() {
    return 'StoryChapter(id: $id, lessonId: $lessonId, title: $title, order: $order, audioFile: $audioFile, blocks: $blocks)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StoryChapterImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.lessonId, lessonId) ||
                other.lessonId == lessonId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.order, order) || other.order == order) &&
            (identical(other.audioFile, audioFile) ||
                other.audioFile == audioFile) &&
            const DeepCollectionEquality().equals(other._blocks, _blocks));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    lessonId,
    title,
    order,
    audioFile,
    const DeepCollectionEquality().hash(_blocks),
  );

  /// Create a copy of StoryChapter
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StoryChapterImplCopyWith<_$StoryChapterImpl> get copyWith =>
      __$$StoryChapterImplCopyWithImpl<_$StoryChapterImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$StoryChapterImplToJson(this);
  }
}

abstract class _StoryChapter implements StoryChapter {
  const factory _StoryChapter({
    required final String id,
    required final String lessonId,
    required final String title,
    required final int order,
    final String audioFile,
    final List<StoryBlock> blocks,
  }) = _$StoryChapterImpl;

  factory _StoryChapter.fromJson(Map<String, dynamic> json) =
      _$StoryChapterImpl.fromJson;

  @override
  String get id;
  @override
  String get lessonId;
  @override
  String get title;
  @override
  int get order;
  @override
  String get audioFile;
  @override
  List<StoryBlock> get blocks;

  /// Create a copy of StoryChapter
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StoryChapterImplCopyWith<_$StoryChapterImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
