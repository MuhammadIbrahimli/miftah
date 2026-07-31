// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lesson_detail.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$lessonDetailHash() => r'7a11c4cf4995c976d16117e693d9a144082d83b8';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$LessonDetail
    extends BuildlessAutoDisposeAsyncNotifier<Lesson> {
  late final String lessonId;

  FutureOr<Lesson> build(String lessonId);
}

/// Детали одного урока (`GET /lessons/{id}`) для экрана прохождения.
///
/// Stale-while-revalidate: сначала кэш Drift, затем фоновое обновление.
///
/// Copied from [LessonDetail].
@ProviderFor(LessonDetail)
const lessonDetailProvider = LessonDetailFamily();

/// Детали одного урока (`GET /lessons/{id}`) для экрана прохождения.
///
/// Stale-while-revalidate: сначала кэш Drift, затем фоновое обновление.
///
/// Copied from [LessonDetail].
class LessonDetailFamily extends Family<AsyncValue<Lesson>> {
  /// Детали одного урока (`GET /lessons/{id}`) для экрана прохождения.
  ///
  /// Stale-while-revalidate: сначала кэш Drift, затем фоновое обновление.
  ///
  /// Copied from [LessonDetail].
  const LessonDetailFamily();

  /// Детали одного урока (`GET /lessons/{id}`) для экрана прохождения.
  ///
  /// Stale-while-revalidate: сначала кэш Drift, затем фоновое обновление.
  ///
  /// Copied from [LessonDetail].
  LessonDetailProvider call(String lessonId) {
    return LessonDetailProvider(lessonId);
  }

  @override
  LessonDetailProvider getProviderOverride(
    covariant LessonDetailProvider provider,
  ) {
    return call(provider.lessonId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'lessonDetailProvider';
}

/// Детали одного урока (`GET /lessons/{id}`) для экрана прохождения.
///
/// Stale-while-revalidate: сначала кэш Drift, затем фоновое обновление.
///
/// Copied from [LessonDetail].
class LessonDetailProvider
    extends AutoDisposeAsyncNotifierProviderImpl<LessonDetail, Lesson> {
  /// Детали одного урока (`GET /lessons/{id}`) для экрана прохождения.
  ///
  /// Stale-while-revalidate: сначала кэш Drift, затем фоновое обновление.
  ///
  /// Copied from [LessonDetail].
  LessonDetailProvider(String lessonId)
    : this._internal(
        () => LessonDetail()..lessonId = lessonId,
        from: lessonDetailProvider,
        name: r'lessonDetailProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$lessonDetailHash,
        dependencies: LessonDetailFamily._dependencies,
        allTransitiveDependencies:
            LessonDetailFamily._allTransitiveDependencies,
        lessonId: lessonId,
      );

  LessonDetailProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.lessonId,
  }) : super.internal();

  final String lessonId;

  @override
  FutureOr<Lesson> runNotifierBuild(covariant LessonDetail notifier) {
    return notifier.build(lessonId);
  }

  @override
  Override overrideWith(LessonDetail Function() create) {
    return ProviderOverride(
      origin: this,
      override: LessonDetailProvider._internal(
        () => create()..lessonId = lessonId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        lessonId: lessonId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<LessonDetail, Lesson>
  createElement() {
    return _LessonDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is LessonDetailProvider && other.lessonId == lessonId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, lessonId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin LessonDetailRef on AutoDisposeAsyncNotifierProviderRef<Lesson> {
  /// The parameter `lessonId` of this provider.
  String get lessonId;
}

class _LessonDetailProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<LessonDetail, Lesson>
    with LessonDetailRef {
  _LessonDetailProviderElement(super.provider);

  @override
  String get lessonId => (origin as LessonDetailProvider).lessonId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
