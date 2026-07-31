// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'badges.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$badgesHash() => r'8b347261c2bcb28ac209afbbbeaba39ab326e7c0';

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

abstract class _$Badges extends BuildlessAutoDisposeAsyncNotifier<List<Badge>> {
  late final String childId;

  FutureOr<List<Badge>> build(String childId);
}

/// Бейджи ребёнка (`GET /children/{childId}/badges`).
///
/// Copied from [Badges].
@ProviderFor(Badges)
const badgesProvider = BadgesFamily();

/// Бейджи ребёнка (`GET /children/{childId}/badges`).
///
/// Copied from [Badges].
class BadgesFamily extends Family<AsyncValue<List<Badge>>> {
  /// Бейджи ребёнка (`GET /children/{childId}/badges`).
  ///
  /// Copied from [Badges].
  const BadgesFamily();

  /// Бейджи ребёнка (`GET /children/{childId}/badges`).
  ///
  /// Copied from [Badges].
  BadgesProvider call(String childId) {
    return BadgesProvider(childId);
  }

  @override
  BadgesProvider getProviderOverride(covariant BadgesProvider provider) {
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
  String? get name => r'badgesProvider';
}

/// Бейджи ребёнка (`GET /children/{childId}/badges`).
///
/// Copied from [Badges].
class BadgesProvider
    extends AutoDisposeAsyncNotifierProviderImpl<Badges, List<Badge>> {
  /// Бейджи ребёнка (`GET /children/{childId}/badges`).
  ///
  /// Copied from [Badges].
  BadgesProvider(String childId)
    : this._internal(
        () => Badges()..childId = childId,
        from: badgesProvider,
        name: r'badgesProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$badgesHash,
        dependencies: BadgesFamily._dependencies,
        allTransitiveDependencies: BadgesFamily._allTransitiveDependencies,
        childId: childId,
      );

  BadgesProvider._internal(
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
  FutureOr<List<Badge>> runNotifierBuild(covariant Badges notifier) {
    return notifier.build(childId);
  }

  @override
  Override overrideWith(Badges Function() create) {
    return ProviderOverride(
      origin: this,
      override: BadgesProvider._internal(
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
  AutoDisposeAsyncNotifierProviderElement<Badges, List<Badge>> createElement() {
    return _BadgesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is BadgesProvider && other.childId == childId;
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
mixin BadgesRef on AutoDisposeAsyncNotifierProviderRef<List<Badge>> {
  /// The parameter `childId` of this provider.
  String get childId;
}

class _BadgesProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<Badges, List<Badge>>
    with BadgesRef {
  _BadgesProviderElement(super.provider);

  @override
  String get childId => (origin as BadgesProvider).childId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
