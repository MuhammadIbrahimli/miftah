// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quiz_question.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

QuizMatchPair _$QuizMatchPairFromJson(Map<String, dynamic> json) {
  return _QuizMatchPair.fromJson(json);
}

/// @nodoc
mixin _$QuizMatchPair {
  String get item => throw _privateConstructorUsedError;
  String get target => throw _privateConstructorUsedError;

  /// Serializes this QuizMatchPair to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of QuizMatchPair
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $QuizMatchPairCopyWith<QuizMatchPair> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $QuizMatchPairCopyWith<$Res> {
  factory $QuizMatchPairCopyWith(
    QuizMatchPair value,
    $Res Function(QuizMatchPair) then,
  ) = _$QuizMatchPairCopyWithImpl<$Res, QuizMatchPair>;
  @useResult
  $Res call({String item, String target});
}

/// @nodoc
class _$QuizMatchPairCopyWithImpl<$Res, $Val extends QuizMatchPair>
    implements $QuizMatchPairCopyWith<$Res> {
  _$QuizMatchPairCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of QuizMatchPair
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? item = null, Object? target = null}) {
    return _then(
      _value.copyWith(
            item: null == item
                ? _value.item
                : item // ignore: cast_nullable_to_non_nullable
                      as String,
            target: null == target
                ? _value.target
                : target // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$QuizMatchPairImplCopyWith<$Res>
    implements $QuizMatchPairCopyWith<$Res> {
  factory _$$QuizMatchPairImplCopyWith(
    _$QuizMatchPairImpl value,
    $Res Function(_$QuizMatchPairImpl) then,
  ) = __$$QuizMatchPairImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String item, String target});
}

/// @nodoc
class __$$QuizMatchPairImplCopyWithImpl<$Res>
    extends _$QuizMatchPairCopyWithImpl<$Res, _$QuizMatchPairImpl>
    implements _$$QuizMatchPairImplCopyWith<$Res> {
  __$$QuizMatchPairImplCopyWithImpl(
    _$QuizMatchPairImpl _value,
    $Res Function(_$QuizMatchPairImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of QuizMatchPair
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? item = null, Object? target = null}) {
    return _then(
      _$QuizMatchPairImpl(
        item: null == item
            ? _value.item
            : item // ignore: cast_nullable_to_non_nullable
                  as String,
        target: null == target
            ? _value.target
            : target // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$QuizMatchPairImpl implements _QuizMatchPair {
  const _$QuizMatchPairImpl({required this.item, required this.target});

  factory _$QuizMatchPairImpl.fromJson(Map<String, dynamic> json) =>
      _$$QuizMatchPairImplFromJson(json);

  @override
  final String item;
  @override
  final String target;

  @override
  String toString() {
    return 'QuizMatchPair(item: $item, target: $target)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$QuizMatchPairImpl &&
            (identical(other.item, item) || other.item == item) &&
            (identical(other.target, target) || other.target == target));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, item, target);

  /// Create a copy of QuizMatchPair
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$QuizMatchPairImplCopyWith<_$QuizMatchPairImpl> get copyWith =>
      __$$QuizMatchPairImplCopyWithImpl<_$QuizMatchPairImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$QuizMatchPairImplToJson(this);
  }
}

abstract class _QuizMatchPair implements QuizMatchPair {
  const factory _QuizMatchPair({
    required final String item,
    required final String target,
  }) = _$QuizMatchPairImpl;

  factory _QuizMatchPair.fromJson(Map<String, dynamic> json) =
      _$QuizMatchPairImpl.fromJson;

  @override
  String get item;
  @override
  String get target;

  /// Create a copy of QuizMatchPair
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$QuizMatchPairImplCopyWith<_$QuizMatchPairImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

QuizQuestion _$QuizQuestionFromJson(Map<String, dynamic> json) {
  return _QuizQuestion.fromJson(json);
}

/// @nodoc
mixin _$QuizQuestion {
  String get id => throw _privateConstructorUsedError;
  String get lessonId => throw _privateConstructorUsedError;
  String get questionText => throw _privateConstructorUsedError;

  /// Относительный путь или URL озвучки вопроса (`question_audio`).
  String get questionAudio => throw _privateConstructorUsedError;
  String get questionType => throw _privateConstructorUsedError;
  String get correctAnswer => throw _privateConstructorUsedError;
  List<String> get wrongAnswers => throw _privateConstructorUsedError;
  List<QuizMatchPair> get matchPairs => throw _privateConstructorUsedError;
  int get order => throw _privateConstructorUsedError;

  /// Serializes this QuizQuestion to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of QuizQuestion
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $QuizQuestionCopyWith<QuizQuestion> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $QuizQuestionCopyWith<$Res> {
  factory $QuizQuestionCopyWith(
    QuizQuestion value,
    $Res Function(QuizQuestion) then,
  ) = _$QuizQuestionCopyWithImpl<$Res, QuizQuestion>;
  @useResult
  $Res call({
    String id,
    String lessonId,
    String questionText,
    String questionAudio,
    String questionType,
    String correctAnswer,
    List<String> wrongAnswers,
    List<QuizMatchPair> matchPairs,
    int order,
  });
}

/// @nodoc
class _$QuizQuestionCopyWithImpl<$Res, $Val extends QuizQuestion>
    implements $QuizQuestionCopyWith<$Res> {
  _$QuizQuestionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of QuizQuestion
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? lessonId = null,
    Object? questionText = null,
    Object? questionAudio = null,
    Object? questionType = null,
    Object? correctAnswer = null,
    Object? wrongAnswers = null,
    Object? matchPairs = null,
    Object? order = null,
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
            questionText: null == questionText
                ? _value.questionText
                : questionText // ignore: cast_nullable_to_non_nullable
                      as String,
            questionAudio: null == questionAudio
                ? _value.questionAudio
                : questionAudio // ignore: cast_nullable_to_non_nullable
                      as String,
            questionType: null == questionType
                ? _value.questionType
                : questionType // ignore: cast_nullable_to_non_nullable
                      as String,
            correctAnswer: null == correctAnswer
                ? _value.correctAnswer
                : correctAnswer // ignore: cast_nullable_to_non_nullable
                      as String,
            wrongAnswers: null == wrongAnswers
                ? _value.wrongAnswers
                : wrongAnswers // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            matchPairs: null == matchPairs
                ? _value.matchPairs
                : matchPairs // ignore: cast_nullable_to_non_nullable
                      as List<QuizMatchPair>,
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
abstract class _$$QuizQuestionImplCopyWith<$Res>
    implements $QuizQuestionCopyWith<$Res> {
  factory _$$QuizQuestionImplCopyWith(
    _$QuizQuestionImpl value,
    $Res Function(_$QuizQuestionImpl) then,
  ) = __$$QuizQuestionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String lessonId,
    String questionText,
    String questionAudio,
    String questionType,
    String correctAnswer,
    List<String> wrongAnswers,
    List<QuizMatchPair> matchPairs,
    int order,
  });
}

/// @nodoc
class __$$QuizQuestionImplCopyWithImpl<$Res>
    extends _$QuizQuestionCopyWithImpl<$Res, _$QuizQuestionImpl>
    implements _$$QuizQuestionImplCopyWith<$Res> {
  __$$QuizQuestionImplCopyWithImpl(
    _$QuizQuestionImpl _value,
    $Res Function(_$QuizQuestionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of QuizQuestion
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? lessonId = null,
    Object? questionText = null,
    Object? questionAudio = null,
    Object? questionType = null,
    Object? correctAnswer = null,
    Object? wrongAnswers = null,
    Object? matchPairs = null,
    Object? order = null,
  }) {
    return _then(
      _$QuizQuestionImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        lessonId: null == lessonId
            ? _value.lessonId
            : lessonId // ignore: cast_nullable_to_non_nullable
                  as String,
        questionText: null == questionText
            ? _value.questionText
            : questionText // ignore: cast_nullable_to_non_nullable
                  as String,
        questionAudio: null == questionAudio
            ? _value.questionAudio
            : questionAudio // ignore: cast_nullable_to_non_nullable
                  as String,
        questionType: null == questionType
            ? _value.questionType
            : questionType // ignore: cast_nullable_to_non_nullable
                  as String,
        correctAnswer: null == correctAnswer
            ? _value.correctAnswer
            : correctAnswer // ignore: cast_nullable_to_non_nullable
                  as String,
        wrongAnswers: null == wrongAnswers
            ? _value._wrongAnswers
            : wrongAnswers // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        matchPairs: null == matchPairs
            ? _value._matchPairs
            : matchPairs // ignore: cast_nullable_to_non_nullable
                  as List<QuizMatchPair>,
        order: null == order
            ? _value.order
            : order // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class _$QuizQuestionImpl extends _QuizQuestion {
  const _$QuizQuestionImpl({
    required this.id,
    required this.lessonId,
    required this.questionText,
    this.questionAudio = '',
    required this.questionType,
    this.correctAnswer = '',
    final List<String> wrongAnswers = const [],
    final List<QuizMatchPair> matchPairs = const [],
    required this.order,
  }) : _wrongAnswers = wrongAnswers,
       _matchPairs = matchPairs,
       super._();

  factory _$QuizQuestionImpl.fromJson(Map<String, dynamic> json) =>
      _$$QuizQuestionImplFromJson(json);

  @override
  final String id;
  @override
  final String lessonId;
  @override
  final String questionText;

  /// Относительный путь или URL озвучки вопроса (`question_audio`).
  @override
  @JsonKey()
  final String questionAudio;
  @override
  final String questionType;
  @override
  @JsonKey()
  final String correctAnswer;
  final List<String> _wrongAnswers;
  @override
  @JsonKey()
  List<String> get wrongAnswers {
    if (_wrongAnswers is EqualUnmodifiableListView) return _wrongAnswers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_wrongAnswers);
  }

  final List<QuizMatchPair> _matchPairs;
  @override
  @JsonKey()
  List<QuizMatchPair> get matchPairs {
    if (_matchPairs is EqualUnmodifiableListView) return _matchPairs;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_matchPairs);
  }

  @override
  final int order;

  @override
  String toString() {
    return 'QuizQuestion(id: $id, lessonId: $lessonId, questionText: $questionText, questionAudio: $questionAudio, questionType: $questionType, correctAnswer: $correctAnswer, wrongAnswers: $wrongAnswers, matchPairs: $matchPairs, order: $order)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$QuizQuestionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.lessonId, lessonId) ||
                other.lessonId == lessonId) &&
            (identical(other.questionText, questionText) ||
                other.questionText == questionText) &&
            (identical(other.questionAudio, questionAudio) ||
                other.questionAudio == questionAudio) &&
            (identical(other.questionType, questionType) ||
                other.questionType == questionType) &&
            (identical(other.correctAnswer, correctAnswer) ||
                other.correctAnswer == correctAnswer) &&
            const DeepCollectionEquality().equals(
              other._wrongAnswers,
              _wrongAnswers,
            ) &&
            const DeepCollectionEquality().equals(
              other._matchPairs,
              _matchPairs,
            ) &&
            (identical(other.order, order) || other.order == order));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    lessonId,
    questionText,
    questionAudio,
    questionType,
    correctAnswer,
    const DeepCollectionEquality().hash(_wrongAnswers),
    const DeepCollectionEquality().hash(_matchPairs),
    order,
  );

  /// Create a copy of QuizQuestion
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$QuizQuestionImplCopyWith<_$QuizQuestionImpl> get copyWith =>
      __$$QuizQuestionImplCopyWithImpl<_$QuizQuestionImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$QuizQuestionImplToJson(this);
  }
}

abstract class _QuizQuestion extends QuizQuestion {
  const factory _QuizQuestion({
    required final String id,
    required final String lessonId,
    required final String questionText,
    final String questionAudio,
    required final String questionType,
    final String correctAnswer,
    final List<String> wrongAnswers,
    final List<QuizMatchPair> matchPairs,
    required final int order,
  }) = _$QuizQuestionImpl;
  const _QuizQuestion._() : super._();

  factory _QuizQuestion.fromJson(Map<String, dynamic> json) =
      _$QuizQuestionImpl.fromJson;

  @override
  String get id;
  @override
  String get lessonId;
  @override
  String get questionText;

  /// Относительный путь или URL озвучки вопроса (`question_audio`).
  @override
  String get questionAudio;
  @override
  String get questionType;
  @override
  String get correctAnswer;
  @override
  List<String> get wrongAnswers;
  @override
  List<QuizMatchPair> get matchPairs;
  @override
  int get order;

  /// Create a copy of QuizQuestion
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$QuizQuestionImplCopyWith<_$QuizQuestionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
