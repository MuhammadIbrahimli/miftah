// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'presentation_mode.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$presentationModeHash() => r'b0c32ec35a9932650dc11ea5254d92d3377f7c5a';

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

/// Режим подачи UI для профиля [childId], выведенный из [Child.age].
///
/// Не хранится отдельно: пока список грузится или ребёнок не найден —
/// возраст по умолчанию ([kChildAgeDefault] → junior).
///
/// Copied from [presentationMode].
@ProviderFor(presentationMode)
const presentationModeProvider = PresentationModeFamily();

/// Режим подачи UI для профиля [childId], выведенный из [Child.age].
///
/// Не хранится отдельно: пока список грузится или ребёнок не найден —
/// возраст по умолчанию ([kChildAgeDefault] → junior).
///
/// Copied from [presentationMode].
class PresentationModeFamily extends Family<ChildPresentationMode> {
  /// Режим подачи UI для профиля [childId], выведенный из [Child.age].
  ///
  /// Не хранится отдельно: пока список грузится или ребёнок не найден —
  /// возраст по умолчанию ([kChildAgeDefault] → junior).
  ///
  /// Copied from [presentationMode].
  const PresentationModeFamily();

  /// Режим подачи UI для профиля [childId], выведенный из [Child.age].
  ///
  /// Не хранится отдельно: пока список грузится или ребёнок не найден —
  /// возраст по умолчанию ([kChildAgeDefault] → junior).
  ///
  /// Copied from [presentationMode].
  PresentationModeProvider call(String childId) {
    return PresentationModeProvider(childId);
  }

  @override
  PresentationModeProvider getProviderOverride(
    covariant PresentationModeProvider provider,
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
  String? get name => r'presentationModeProvider';
}

/// Режим подачи UI для профиля [childId], выведенный из [Child.age].
///
/// Не хранится отдельно: пока список грузится или ребёнок не найден —
/// возраст по умолчанию ([kChildAgeDefault] → junior).
///
/// Copied from [presentationMode].
class PresentationModeProvider
    extends AutoDisposeProvider<ChildPresentationMode> {
  /// Режим подачи UI для профиля [childId], выведенный из [Child.age].
  ///
  /// Не хранится отдельно: пока список грузится или ребёнок не найден —
  /// возраст по умолчанию ([kChildAgeDefault] → junior).
  ///
  /// Copied from [presentationMode].
  PresentationModeProvider(String childId)
    : this._internal(
        (ref) => presentationMode(ref as PresentationModeRef, childId),
        from: presentationModeProvider,
        name: r'presentationModeProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$presentationModeHash,
        dependencies: PresentationModeFamily._dependencies,
        allTransitiveDependencies:
            PresentationModeFamily._allTransitiveDependencies,
        childId: childId,
      );

  PresentationModeProvider._internal(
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
    ChildPresentationMode Function(PresentationModeRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: PresentationModeProvider._internal(
        (ref) => create(ref as PresentationModeRef),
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
  AutoDisposeProviderElement<ChildPresentationMode> createElement() {
    return _PresentationModeProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is PresentationModeProvider && other.childId == childId;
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
mixin PresentationModeRef on AutoDisposeProviderRef<ChildPresentationMode> {
  /// The parameter `childId` of this provider.
  String get childId;
}

class _PresentationModeProviderElement
    extends AutoDisposeProviderElement<ChildPresentationMode>
    with PresentationModeRef {
  _PresentationModeProviderElement(super.provider);

  @override
  String get childId => (origin as PresentationModeProvider).childId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
