// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'story_block.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

StoryBlock _$StoryBlockFromJson(Map<String, dynamic> json) {
  return _StoryBlock.fromJson(json);
}

/// @nodoc
mixin _$StoryBlock {
  String get id => throw _privateConstructorUsedError;
  String get chapterId => throw _privateConstructorUsedError;
  int get order => throw _privateConstructorUsedError;
  StoryBlockType get blockType => throw _privateConstructorUsedError;
  String? get textContent => throw _privateConstructorUsedError;
  String get imageRef => throw _privateConstructorUsedError;
  StoryImagePosition? get imagePosition => throw _privateConstructorUsedError;

  /// Serializes this StoryBlock to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of StoryBlock
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StoryBlockCopyWith<StoryBlock> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StoryBlockCopyWith<$Res> {
  factory $StoryBlockCopyWith(
    StoryBlock value,
    $Res Function(StoryBlock) then,
  ) = _$StoryBlockCopyWithImpl<$Res, StoryBlock>;
  @useResult
  $Res call({
    String id,
    String chapterId,
    int order,
    StoryBlockType blockType,
    String? textContent,
    String imageRef,
    StoryImagePosition? imagePosition,
  });
}

/// @nodoc
class _$StoryBlockCopyWithImpl<$Res, $Val extends StoryBlock>
    implements $StoryBlockCopyWith<$Res> {
  _$StoryBlockCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StoryBlock
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? chapterId = null,
    Object? order = null,
    Object? blockType = null,
    Object? textContent = freezed,
    Object? imageRef = null,
    Object? imagePosition = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            chapterId: null == chapterId
                ? _value.chapterId
                : chapterId // ignore: cast_nullable_to_non_nullable
                      as String,
            order: null == order
                ? _value.order
                : order // ignore: cast_nullable_to_non_nullable
                      as int,
            blockType: null == blockType
                ? _value.blockType
                : blockType // ignore: cast_nullable_to_non_nullable
                      as StoryBlockType,
            textContent: freezed == textContent
                ? _value.textContent
                : textContent // ignore: cast_nullable_to_non_nullable
                      as String?,
            imageRef: null == imageRef
                ? _value.imageRef
                : imageRef // ignore: cast_nullable_to_non_nullable
                      as String,
            imagePosition: freezed == imagePosition
                ? _value.imagePosition
                : imagePosition // ignore: cast_nullable_to_non_nullable
                      as StoryImagePosition?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$StoryBlockImplCopyWith<$Res>
    implements $StoryBlockCopyWith<$Res> {
  factory _$$StoryBlockImplCopyWith(
    _$StoryBlockImpl value,
    $Res Function(_$StoryBlockImpl) then,
  ) = __$$StoryBlockImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String chapterId,
    int order,
    StoryBlockType blockType,
    String? textContent,
    String imageRef,
    StoryImagePosition? imagePosition,
  });
}

/// @nodoc
class __$$StoryBlockImplCopyWithImpl<$Res>
    extends _$StoryBlockCopyWithImpl<$Res, _$StoryBlockImpl>
    implements _$$StoryBlockImplCopyWith<$Res> {
  __$$StoryBlockImplCopyWithImpl(
    _$StoryBlockImpl _value,
    $Res Function(_$StoryBlockImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of StoryBlock
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? chapterId = null,
    Object? order = null,
    Object? blockType = null,
    Object? textContent = freezed,
    Object? imageRef = null,
    Object? imagePosition = freezed,
  }) {
    return _then(
      _$StoryBlockImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        chapterId: null == chapterId
            ? _value.chapterId
            : chapterId // ignore: cast_nullable_to_non_nullable
                  as String,
        order: null == order
            ? _value.order
            : order // ignore: cast_nullable_to_non_nullable
                  as int,
        blockType: null == blockType
            ? _value.blockType
            : blockType // ignore: cast_nullable_to_non_nullable
                  as StoryBlockType,
        textContent: freezed == textContent
            ? _value.textContent
            : textContent // ignore: cast_nullable_to_non_nullable
                  as String?,
        imageRef: null == imageRef
            ? _value.imageRef
            : imageRef // ignore: cast_nullable_to_non_nullable
                  as String,
        imagePosition: freezed == imagePosition
            ? _value.imagePosition
            : imagePosition // ignore: cast_nullable_to_non_nullable
                  as StoryImagePosition?,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$StoryBlockImpl implements _StoryBlock {
  const _$StoryBlockImpl({
    required this.id,
    required this.chapterId,
    required this.order,
    required this.blockType,
    this.textContent,
    this.imageRef = '',
    this.imagePosition,
  });

  factory _$StoryBlockImpl.fromJson(Map<String, dynamic> json) =>
      _$$StoryBlockImplFromJson(json);

  @override
  final String id;
  @override
  final String chapterId;
  @override
  final int order;
  @override
  final StoryBlockType blockType;
  @override
  final String? textContent;
  @override
  @JsonKey()
  final String imageRef;
  @override
  final StoryImagePosition? imagePosition;

  @override
  String toString() {
    return 'StoryBlock(id: $id, chapterId: $chapterId, order: $order, blockType: $blockType, textContent: $textContent, imageRef: $imageRef, imagePosition: $imagePosition)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StoryBlockImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.chapterId, chapterId) ||
                other.chapterId == chapterId) &&
            (identical(other.order, order) || other.order == order) &&
            (identical(other.blockType, blockType) ||
                other.blockType == blockType) &&
            (identical(other.textContent, textContent) ||
                other.textContent == textContent) &&
            (identical(other.imageRef, imageRef) ||
                other.imageRef == imageRef) &&
            (identical(other.imagePosition, imagePosition) ||
                other.imagePosition == imagePosition));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    chapterId,
    order,
    blockType,
    textContent,
    imageRef,
    imagePosition,
  );

  /// Create a copy of StoryBlock
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StoryBlockImplCopyWith<_$StoryBlockImpl> get copyWith =>
      __$$StoryBlockImplCopyWithImpl<_$StoryBlockImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$StoryBlockImplToJson(this);
  }
}

abstract class _StoryBlock implements StoryBlock {
  const factory _StoryBlock({
    required final String id,
    required final String chapterId,
    required final int order,
    required final StoryBlockType blockType,
    final String? textContent,
    final String imageRef,
    final StoryImagePosition? imagePosition,
  }) = _$StoryBlockImpl;

  factory _StoryBlock.fromJson(Map<String, dynamic> json) =
      _$StoryBlockImpl.fromJson;

  @override
  String get id;
  @override
  String get chapterId;
  @override
  int get order;
  @override
  StoryBlockType get blockType;
  @override
  String? get textContent;
  @override
  String get imageRef;
  @override
  StoryImagePosition? get imagePosition;

  /// Create a copy of StoryBlock
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StoryBlockImplCopyWith<_$StoryBlockImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
