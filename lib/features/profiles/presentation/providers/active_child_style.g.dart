// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_child_style.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$activeChildStyleHash() => r'fb01b9c64dd7addce55a72ec2038d926fcad2430';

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

/// Активный стиль профиля [childId] (палитра / тема / рамка).
///
/// Пока список грузится или ребёнок не найден — [ChildStylePrefs.defaults].
///
/// Copied from [activeChildStyle].
@ProviderFor(activeChildStyle)
const activeChildStyleProvider = ActiveChildStyleFamily();

/// Активный стиль профиля [childId] (палитра / тема / рамка).
///
/// Пока список грузится или ребёнок не найден — [ChildStylePrefs.defaults].
///
/// Copied from [activeChildStyle].
class ActiveChildStyleFamily extends Family<ChildStylePrefs> {
  /// Активный стиль профиля [childId] (палитра / тема / рамка).
  ///
  /// Пока список грузится или ребёнок не найден — [ChildStylePrefs.defaults].
  ///
  /// Copied from [activeChildStyle].
  const ActiveChildStyleFamily();

  /// Активный стиль профиля [childId] (палитра / тема / рамка).
  ///
  /// Пока список грузится или ребёнок не найден — [ChildStylePrefs.defaults].
  ///
  /// Copied from [activeChildStyle].
  ActiveChildStyleProvider call(String childId) {
    return ActiveChildStyleProvider(childId);
  }

  @override
  ActiveChildStyleProvider getProviderOverride(
    covariant ActiveChildStyleProvider provider,
  ) {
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
  String? get name => r'activeChildStyleProvider';
}

/// Активный стиль профиля [childId] (палитра / тема / рамка).
///
/// Пока список грузится или ребёнок не найден — [ChildStylePrefs.defaults].
///
/// Copied from [activeChildStyle].
class ActiveChildStyleProvider extends AutoDisposeProvider<ChildStylePrefs> {
  /// Активный стиль профиля [childId] (палитра / тема / рамка).
  ///
  /// Пока список грузится или ребёнок не найден — [ChildStylePrefs.defaults].
  ///
  /// Copied from [activeChildStyle].
  ActiveChildStyleProvider(String childId)
    : this._internal(
        (ref) => activeChildStyle(ref as ActiveChildStyleRef, childId),
        from: activeChildStyleProvider,
        name: r'activeChildStyleProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$activeChildStyleHash,
        dependencies: ActiveChildStyleFamily._dependencies,
        allTransitiveDependencies:
            ActiveChildStyleFamily._allTransitiveDependencies,
        childId: childId,
      );

  ActiveChildStyleProvider._internal(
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
  Override overrideWith(
    ChildStylePrefs Function(ActiveChildStyleRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ActiveChildStyleProvider._internal(
        (ref) => create(ref as ActiveChildStyleRef),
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
  AutoDisposeProviderElement<ChildStylePrefs> createElement() {
    return _ActiveChildStyleProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ActiveChildStyleProvider && other.childId == childId;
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
mixin ActiveChildStyleRef on AutoDisposeProviderRef<ChildStylePrefs> {
  /// The parameter `childId` of this provider.
  String get childId;
}

class _ActiveChildStyleProviderElement
    extends AutoDisposeProviderElement<ChildStylePrefs>
    with ActiveChildStyleRef {
  _ActiveChildStyleProviderElement(super.provider);

  @override
  String get childId => (origin as ActiveChildStyleProvider).childId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
