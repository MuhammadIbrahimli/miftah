// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'modules.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$modulesHash() => r'ef446fd9f4aa78b75b172582228b689e4281c486';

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

abstract class _$Modules
    extends BuildlessAutoDisposeAsyncNotifier<List<ModuleSummary>> {
  late final String childId;

  FutureOr<List<ModuleSummary>> build(String childId);
}

/// Список модулей с агрегированным прогрессом для профиля ребёнка.
///
/// Контент — `GET /lessons`; прогресс — [progressProvider].
///
/// Copied from [Modules].
@ProviderFor(Modules)
const modulesProvider = ModulesFamily();

/// Список модулей с агрегированным прогрессом для профиля ребёнка.
///
/// Контент — `GET /lessons`; прогресс — [progressProvider].
///
/// Copied from [Modules].
class ModulesFamily extends Family<AsyncValue<List<ModuleSummary>>> {
  /// Список модулей с агрегированным прогрессом для профиля ребёнка.
  ///
  /// Контент — `GET /lessons`; прогресс — [progressProvider].
  ///
  /// Copied from [Modules].
  const ModulesFamily();

  /// Список модулей с агрегированным прогрессом для профиля ребёнка.
  ///
  /// Контент — `GET /lessons`; прогресс — [progressProvider].
  ///
  /// Copied from [Modules].
  ModulesProvider call(String childId) {
    return ModulesProvider(childId);
  }

  @override
  ModulesProvider getProviderOverride(covariant ModulesProvider provider) {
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
  String? get name => r'modulesProvider';
}

/// Список модулей с агрегированным прогрессом для профиля ребёнка.
///
/// Контент — `GET /lessons`; прогресс — [progressProvider].
///
/// Copied from [Modules].
class ModulesProvider
    extends AutoDisposeAsyncNotifierProviderImpl<Modules, List<ModuleSummary>> {
  /// Список модулей с агрегированным прогрессом для профиля ребёнка.
  ///
  /// Контент — `GET /lessons`; прогресс — [progressProvider].
  ///
  /// Copied from [Modules].
  ModulesProvider(String childId)
    : this._internal(
        () => Modules()..childId = childId,
        from: modulesProvider,
        name: r'modulesProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$modulesHash,
        dependencies: ModulesFamily._dependencies,
        allTransitiveDependencies: ModulesFamily._allTransitiveDependencies,
        childId: childId,
      );

  ModulesProvider._internal(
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
  FutureOr<List<ModuleSummary>> runNotifierBuild(covariant Modules notifier) {
    return notifier.build(childId);
  }

  @override
  Override overrideWith(Modules Function() create) {
    return ProviderOverride(
      origin: this,
      override: ModulesProvider._internal(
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
  AutoDisposeAsyncNotifierProviderElement<Modules, List<ModuleSummary>>
  createElement() {
    return _ModulesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ModulesProvider && other.childId == childId;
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
mixin ModulesRef on AutoDisposeAsyncNotifierProviderRef<List<ModuleSummary>> {
  /// The parameter `childId` of this provider.
  String get childId;
}

class _ModulesProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<Modules, List<ModuleSummary>>
    with ModulesRef {
  _ModulesProviderElement(super.provider);

  @override
  String get childId => (origin as ModulesProvider).childId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
