// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$progressHash() => r'cd5e74a56198f9f3cd72a4f461e6e24c9e4b641d';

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

abstract class _$Progress
    extends BuildlessAutoDisposeAsyncNotifier<List<models.Progress>> {
  late final String childId;

  FutureOr<List<models.Progress>> build(String childId);
}

/// Прогресс ребёнка по урокам (`GET /children/{childId}/progress`).
///
/// Stale-while-revalidate через локальный кэш Drift.
///
/// Copied from [Progress].
@ProviderFor(Progress)
const progressProvider = ProgressFamily();

/// Прогресс ребёнка по урокам (`GET /children/{childId}/progress`).
///
/// Stale-while-revalidate через локальный кэш Drift.
///
/// Copied from [Progress].
class ProgressFamily extends Family<AsyncValue<List<models.Progress>>> {
  /// Прогресс ребёнка по урокам (`GET /children/{childId}/progress`).
  ///
  /// Stale-while-revalidate через локальный кэш Drift.
  ///
  /// Copied from [Progress].
  const ProgressFamily();

  /// Прогресс ребёнка по урокам (`GET /children/{childId}/progress`).
  ///
  /// Stale-while-revalidate через локальный кэш Drift.
  ///
  /// Copied from [Progress].
  ProgressProvider call(String childId) {
    return ProgressProvider(childId);
  }

  @override
  ProgressProvider getProviderOverride(covariant ProgressProvider provider) {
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
  String? get name => r'progressProvider';
}

/// Прогресс ребёнка по урокам (`GET /children/{childId}/progress`).
///
/// Stale-while-revalidate через локальный кэш Drift.
///
/// Copied from [Progress].
class ProgressProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<Progress, List<models.Progress>> {
  /// Прогресс ребёнка по урокам (`GET /children/{childId}/progress`).
  ///
  /// Stale-while-revalidate через локальный кэш Drift.
  ///
  /// Copied from [Progress].
  ProgressProvider(String childId)
    : this._internal(
        () => Progress()..childId = childId,
        from: progressProvider,
        name: r'progressProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$progressHash,
        dependencies: ProgressFamily._dependencies,
        allTransitiveDependencies: ProgressFamily._allTransitiveDependencies,
        childId: childId,
      );

  ProgressProvider._internal(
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
  FutureOr<List<models.Progress>> runNotifierBuild(
    covariant Progress notifier,
  ) {
    return notifier.build(childId);
  }

  @override
  Override overrideWith(Progress Function() create) {
    return ProviderOverride(
      origin: this,
      override: ProgressProvider._internal(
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
  AutoDisposeAsyncNotifierProviderElement<Progress, List<models.Progress>>
  createElement() {
    return _ProgressProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ProgressProvider && other.childId == childId;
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
mixin ProgressRef
    on AutoDisposeAsyncNotifierProviderRef<List<models.Progress>> {
  /// The parameter `childId` of this provider.
  String get childId;
}

class _ProgressProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<Progress, List<models.Progress>>
    with ProgressRef {
  _ProgressProviderElement(super.provider);

  @override
  String get childId => (origin as ProgressProvider).childId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
