import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/badges_repository.dart';
import '../../domain/models/badge.dart';

part 'badges.g.dart';

/// Бейджи ребёнка (`GET /children/{childId}/badges`).
@riverpod
class Badges extends _$Badges {
  @override
  Future<List<Badge>> build(String childId) {
    var disposed = false;
    ref.onDispose(() => disposed = true);
    return ref
        .watch(badgesRepositoryProvider)
        .watchBadges(
          childId,
          onRevalidated: (fresh) {
            if (!disposed) {
              state = AsyncData(fresh);
            }
          },
        );
  }

  /// Перезагружает бейджи с сервера.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(badgesRepositoryProvider).getBadges(childId),
    );
  }
}
