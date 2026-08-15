import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/auth_repository.dart';
import '../../domain/models/auth_response.dart';
import '../../../parent/data/parent_pin_repository.dart';
import '../../../profiles/presentation/providers/active_child_session.dart';

part 'auth_state.g.dart';

/// Состояние аутентификации: залогинен ли пользователь.
///
/// При старте читает наличие токена из secure storage.
@Riverpod(keepAlive: true)
class AuthState extends _$AuthState {
  @override
  Future<bool> build() {
    return ref.read(authRepositoryProvider).hasToken();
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
