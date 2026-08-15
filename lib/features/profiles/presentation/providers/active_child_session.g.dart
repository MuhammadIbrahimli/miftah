// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_child_session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$activeAppPaletteHash() => r'20c2e26aff7ed821729f0aaf5149279560ffb23e';

/// Палитра активного ребёнка; без сессии — [ChildPalette.olive].
///
/// Copied from [activeAppPalette].
@ProviderFor(activeAppPalette)
final activeAppPaletteProvider = AutoDisposeProvider<ChildPalette>.internal(
  activeAppPalette,
  name: r'activeAppPaletteProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$activeAppPaletteHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ActiveAppPaletteRef = AutoDisposeProviderRef<ChildPalette>;
String _$activeChildIdHash() => r'd03a72472f414d868c2c93e04f8aac3c4e4deb12';

/// Id активного детского профиля (после выбора на /profiles).
///
/// `null` — снаружи детской сессии (логин, список профилей, кабинет родителя).
///
/// Copied from [ActiveChildId].
@ProviderFor(ActiveChildId)
final activeChildIdProvider = NotifierProvider<ActiveChildId, String?>.internal(
  ActiveChildId.new,
  name: r'activeChildIdProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$activeChildIdHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$ActiveChildId = Notifier<String?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
