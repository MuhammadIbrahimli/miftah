// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lessons.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$lessonsHash() => r'0e3b88772f3310d49f22ae3edc5e56ef4a00d82e';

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

abstract class _$Lessons
    extends BuildlessAutoDisposeAsyncNotifier<List<Module>> {
  late final String childId;

  FutureOr<List<Module>> build(String childId);
}

/// Список модулей с уроками для профиля ребёнка.
///
/// Контент общий (`GET /lessons`); [childId] — ключ family для будущего
/// прогресса и кэша на экране уроков.
///
/// Stale-while-revalidate: сначала кэш Drift, затем фоновое обновление.
///
/// Copied from [Lessons].
@ProviderFor(Lessons)
const lessonsProvider = LessonsFamily();

/// Список модулей с уроками для профиля ребёнка.
///
/// Контент общий (`GET /lessons`); [childId] — ключ family для будущего
/// прогресса и кэша на экране уроков.
///
/// Stale-while-revalidate: сначала кэш Drift, затем фоновое обновление.
///
/// Copied from [Lessons].
class LessonsFamily extends Family<AsyncValue<List<Module>>> {
  /// Список модулей с уроками для профиля ребёнка.
  ///
  /// Контент общий (`GET /lessons`); [childId] — ключ family для будущего
  /// прогресса и кэша на экране уроков.
  ///
  /// Stale-while-revalidate: сначала кэш Drift, затем фоновое обновление.
  ///
  /// Copied from [Lessons].
  const LessonsFamily();

  /// Список модулей с уроками для профиля ребёнка.
  ///
  /// Контент общий (`GET /lessons`); [childId] — ключ family для будущего
  /// прогресса и кэша на экране уроков.
  ///
  /// Stale-while-revalidate: сначала кэш Drift, затем фоновое обновление.
  ///
  /// Copied from [Lessons].
  LessonsProvider call(String childId) {
    return LessonsProvider(childId);
  }

  @override
  LessonsProvider getProviderOverride(covariant LessonsProvider provider) {
    return call(provider.childId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'lessonsProvider';
}

/// Список модулей с уроками для профиля ребёнка.
///
/// Контент общий (`GET /lessons`); [childId] — ключ family для будущего
/// прогресса и кэша на экране уроков.
///
/// Stale-while-revalidate: сначала кэш Drift, затем фоновое обновление.
///
/// Copied from [Lessons].
class LessonsProvider
    extends AutoDisposeAsyncNotifierProviderImpl<Lessons, List<Module>> {
  /// Список модулей с уроками для профиля ребёнка.
  ///
  /// Контент общий (`GET /lessons`); [childId] — ключ family для будущего
  /// прогресса и кэша на экране уроков.
  ///
  /// Stale-while-revalidate: сначала кэш Drift, затем фоновое обновление.
  ///
  /// Copied from [Lessons].
  LessonsProvider(String childId)
    : this._internal(
        () => Lessons()..childId = childId,
        from: lessonsProvider,
        name: r'lessonsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$lessonsHash,
        dependencies: LessonsFamily._dependencies,
        allTransitiveDependencies: LessonsFamily._allTransitiveDependencies,
        childId: childId,
      );

  LessonsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.childId,
  }) : super.internal();

  final String childId;

  @override
  FutureOr<List<Module>> runNotifierBuild(covariant Lessons notifier) {
    return notifier.build(childId);
  }

  @override
  Override overrideWith(Lessons Function() create) {
    return ProviderOverride(
      origin: this,
      override: LessonsProvider._internal(
        () => create()..childId = childId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        childId: childId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<Lessons, List<Module>>
  createElement() {
    return _LessonsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is LessonsProvider && other.childId == childId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, childId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin LessonsRef on AutoDisposeAsyncNotifierProviderRef<List<Module>> {
  /// The parameter `childId` of this provider.
  String get childId;
}

class _LessonsProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<Lessons, List<Module>>
    with LessonsRef {
  _LessonsProviderElement(super.provider);

  @override
  String get childId => (origin as LessonsProvider).childId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
