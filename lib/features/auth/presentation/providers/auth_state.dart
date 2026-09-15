import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/dev/dev_auto_login.dart';
import '../../../onboarding/data/onboarding_preferences.dart';
import '../../data/auth_repository.dart';
import '../../domain/models/auth_response.dart';
import '../../../parent/data/parent_pin_repository.dart';
import '../../../profiles/presentation/providers/active_child_session.dart';

part 'auth_state.g.dart';

/// Состояние аутентификации: залогинен ли пользователь.
///
/// При старте читает наличие токена из secure storage.
/// В debug при [DevAutoLogin.isActive] выполняет вход без UI.
@Riverpod(keepAlive: true)
class AuthState extends _$AuthState {
  @override
  Future<bool> build() async {
    final repo = ref.read(authRepositoryProvider);
    if (await repo.hasToken()) {
      return true;
    }

    // TEMPORARY — remove via skill `remove-dev-auto-login`
    if (!DevAutoLogin.isActive) {
      return false;
    }

    try {
      await repo.login(
        email: DevAutoLogin.email,
        password: DevAutoLogin.password,
      );
      await ref.read(onboardingPreferencesProvider).markOnboardingSeen();
      return true;
    } catch (error, stackTrace) {
      debugPrint('DevAutoLogin failed: $error\n$stackTrace');
      return false;
    }
  }

  /// Регистрирует родителя и помечает сессию как активную.
  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final result = await ref
        .read(authRepositoryProvider)
        .register(name: name, email: email, password: password);
    state = const AsyncData(true);
    return result;
  }

  /// Выполняет вход и помечает сессию как активную.
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final result = await ref
        .read(authRepositoryProvider)
        .login(email: email, password: password);
    state = const AsyncData(true);
    return result;
  }

  /// Выходит из аккаунта и сбрасывает состояние на «не залогинен».
  Future<void> logout() async {
    await ref.read(parentPinRepositoryProvider).clearPin();
    ref.read(activeChildIdProvider.notifier).clear();
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(false);
  }
}
