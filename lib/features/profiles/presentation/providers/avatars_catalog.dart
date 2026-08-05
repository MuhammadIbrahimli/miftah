import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/avatars_repository.dart';
import '../../domain/models/profile_avatar.dart';

part 'avatars_catalog.g.dart';

/// Каталог предустановленных аватаров.
@riverpod
class AvatarsCatalog extends _$AvatarsCatalog {
  @override
  Future<List<ProfileAvatar>> build() {
    return ref.watch(avatarsRepositoryProvider).getAvatars();
  }
}
