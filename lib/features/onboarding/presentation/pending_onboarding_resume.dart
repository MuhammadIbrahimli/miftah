import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../auth/presentation/providers/auth_state.dart';
import '../../profiles/data/children_repository.dart';
import '../../profiles/presentation/providers/active_child_session.dart';
import '../../profiles/presentation/providers/children_list.dart';
import '../data/child_learning_preferences.dart';
import '../data/onboarding_preferences.dart';
import '../data/pending_onboarding_storage.dart';

/// После авторизации создаёт профиль из отложенного onboarding-квиза.
class PendingOnboardingResume extends ConsumerStatefulWidget {
  /// Создаёт слушатель отложенного квиза.
  const PendingOnboardingResume({required this.child, super.key});

  /// Дочерний виджет приложения.
  final Widget child;

  @override
  ConsumerState<PendingOnboardingResume> createState() =>
      _PendingOnboardingResumeState();
}

class _PendingOnboardingResumeState
    extends ConsumerState<PendingOnboardingResume> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    ref.listen(authStateProvider, (previous, next) {
      final wasLoggedIn = previous?.valueOrNull ?? false;
      final isLoggedIn = next.valueOrNull ?? false;
      if (!wasLoggedIn && isLoggedIn) {
        _resumePendingOnboarding();
      }
    });

    return widget.child;
  }

  Future<void> _resumePendingOnboarding() async {
    if (_isProcessing) {
      return;
    }

    final router = ref.read(appRouterProvider);
    if (router.state.matchedLocation == '/onboarding') {
      return;
    }

    _isProcessing = true;

    try {
      final pending = await ref.read(pendingOnboardingStorageProvider).read();
      if (pending == null) {
        return;
      }

      final child = await ref
          .read(childrenRepositoryProvider)
          .createChild(
            name: pending.name,
            age: pending.age,
            avatarId: pending.avatarId,
          );

      await ref
          .read(childLearningPreferencesProvider)
          .savePreferredModule(child.id, pending.preferredModule);
      await ref.read(pendingOnboardingStorageProvider).clear();
      await ref.read(onboardingPreferencesProvider).markOnboardingSeen();
      ref.invalidate(childrenListProvider);
      ref.read(activeChildIdProvider.notifier).select(child.id);

      final router = ref.read(appRouterProvider);
      router.go('/child/${child.id}/learn');
    } catch (_) {
      // Профили останутся доступны на /profiles — пользователь может создать вручную.
    } finally {
      _isProcessing = false;
    }
  }
}
