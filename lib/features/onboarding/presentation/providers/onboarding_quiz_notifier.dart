import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../auth/presentation/providers/auth_state.dart';
import '../../../../core/network/error_message_mapper.dart';
import '../../../parent/data/parent_pin_repository.dart';
import '../../../profiles/data/children_repository.dart';
import '../../../profiles/domain/child_profile_limits.dart';
import '../../../profiles/domain/models/child.dart';
import '../../../profiles/presentation/providers/avatars_catalog.dart';
import '../../../profiles/presentation/providers/children_list.dart';
import '../../data/child_learning_preferences.dart';
import '../../data/onboarding_preferences.dart';
import '../../domain/onboarding_quiz_state.dart';

part 'onboarding_quiz_notifier.g.dart';

/// Управляет шагами onboarding-квиза и созданием профиля ребёнка.
@Riverpod(keepAlive: true)
class OnboardingQuizNotifier extends _$OnboardingQuizNotifier {
  static const pageCount = 9;

  @override
  OnboardingQuizState build() => const OnboardingQuizState();

  /// Переходит на следующую страницу квиза.
  void nextPage() {
    if (state.pageIndex >= pageCount - 1) {
      return;
    }
    state = state.copyWith(
      pageIndex: state.pageIndex + 1,
      clearCreateError: true,
      clearAuthError: true,
    );
  }

  /// Переходит на указанную страницу.
  void goToPage(int index) {
    if (index < 0 || index >= pageCount) {
      return;
    }
    state = state.copyWith(
      pageIndex: index,
      clearCreateError: true,
      clearAuthError: true,
    );
  }

  /// После входа/регистрации: проверяет лимит профилей и ведёт дальше.
  Future<void> continueAfterAuthentication() async {
    ref.invalidate(childrenListProvider);

    try {
      final children = await ref.read(childrenRepositoryProvider).getChildren();
      if (!canCreateMoreChildProfiles(children.length)) {
        goToPage(OnboardingQuizState.profileLimitPageIndex);
        return;
      }
    } catch (_) {
      // Если список не загрузился — попробуем создать профиль на Loading.
    }

    goToPage(OnboardingQuizState.loadingPageIndex);
  }

  /// Пропускает шаги авторизации, если сессия уже активна.
  Future<void> skipToLoadingIfAuthenticated() async {
    if (state.pageIndex != 4) {
      return;
    }

    final auth = ref.read(authStateProvider);
    if (auth.isLoading) {
      return;
    }

    final isLoggedIn = auth.valueOrNull ?? false;
    if (isLoggedIn) {
      await continueAfterAuthentication();
    }
  }

  /// Сохраняет возраст и автоматически переходит дальше.
  void selectAge(int age) {
    state = state.copyWith(age: age);
    nextPage();
  }

  /// Сохраняет цель обучения и автоматически переходит дальше.
  void selectPreferredModule(String? moduleId) {
    state = state.copyWith(
      preferredModule: moduleId,
      clearPreferredModule: moduleId == null,
    );
    nextPage();
  }

  /// Обновляет имя ребёнка.
  void setChildName(String name) {
    state = state.copyWith(childName: name);
  }

  /// Сохраняет пол и подставляет первый подходящий аватар из каталога.
  void setChildGender(ChildGender gender) {
    final genderKey = gender.name;
    final currentId = state.avatarId;
    final stillValid =
        currentId != null && currentId.startsWith('${genderKey}_');

    String? nextAvatarId = stillValid ? currentId : null;
    if (nextAvatarId == null) {
      final avatars = ref.read(avatarsCatalogProvider).valueOrNull;
      if (avatars != null) {
        for (final avatar in avatars) {
          if (avatar.gender == genderKey) {
            nextAvatarId = avatar.id;
            break;
          }
        }
      }
    }

    state = state.copyWith(
      childGender: gender,
      clearAvatarId: nextAvatarId == null,
      avatarId: nextAvatarId,
    );
  }

  /// Сохраняет выбранный аватар.
  void setAvatarId(String avatarId) {
    state = state.copyWith(avatarId: avatarId);
  }

  /// Переключает режим «регистрация / вход».
  void setAuthMode(OnboardingAuthMode mode) {
    state = state.copyWith(authMode: mode, clearAuthError: true);
  }

  /// Сохраняет учётные данные родителя перед шагом PIN.
  void setParentCredentials({
    required String name,
    required String email,
    required String password,
  }) {
    state = state.copyWith(
      parentName: name,
      parentEmail: email,
      parentPassword: password,
      clearAuthError: true,
    );
  }

  /// Выполняет вход и переходит к формированию плана.
  Future<bool> loginAndContinue({
    required String email,
    required String password,
  }) async {
    if (state.isAuthenticating) {
      return false;
    }

    state = state.copyWith(
      isAuthenticating: true,
      parentEmail: email,
      parentPassword: password,
      clearAuthError: true,
    );

    try {
      await ref
          .read(authStateProvider.notifier)
          .login(email: email.trim(), password: password);
      state = state.copyWith(isAuthenticating: false);
      await continueAfterAuthentication();
      return true;
    } catch (error) {
      state = state.copyWith(
        isAuthenticating: false,
        authError: ErrorMessageMapper.map(error),
      );
      return false;
    }
  }

  /// Регистрирует родителя, сохраняет PIN и переходит к формированию плана.
  Future<bool> registerAndContinue({required String pin}) async {
    if (state.isAuthenticating || !state.canProceedToPin) {
      return false;
    }

    state = state.copyWith(isAuthenticating: true, clearAuthError: true);

    try {
      await ref
          .read(authStateProvider.notifier)
          .register(
            name: state.parentName.trim(),
            email: state.parentEmail.trim(),
            password: state.parentPassword,
          );
      await ref.read(parentPinRepositoryProvider).savePin(pin);
      state = state.copyWith(isAuthenticating: false);
      await continueAfterAuthentication();
      return true;
    } catch (error) {
      state = state.copyWith(
        isAuthenticating: false,
        authError: ErrorMessageMapper.map(error),
      );
      return false;
    }
  }

  /// Применяет настройки квиза к существующему профилю.
  Future<void> selectExistingChild(Child child) async {
    await ref
        .read(childLearningPreferencesProvider)
        .savePreferredModule(child.id, state.preferredModule);
    state = state.copyWith(
      createdChildId: child.id,
      childName: child.name,
      clearCreateError: true,
    );
    await ref.read(onboardingPreferencesProvider).markOnboardingSeen();
    goToPage(OnboardingQuizState.completionPageIndex);
  }

  /// Создаёт профиль ребёнка на сервере.
  Future<PendingOnboardingResumeAction> createChildProfile() async {
    if (state.pageIndex != OnboardingQuizState.loadingPageIndex) {
      return PendingOnboardingResumeAction.none;
    }

    if (state.isCreating || !state.canProceedToLoading) {
      return PendingOnboardingResumeAction.none;
    }

    final isLoggedIn = ref.read(authStateProvider).valueOrNull ?? false;
    if (!isLoggedIn) {
      return PendingOnboardingResumeAction.needsAuth;
    }

    state = state.copyWith(isCreating: true, clearCreateError: true);

    try {
      final children = await ref.read(childrenRepositoryProvider).getChildren();
      if (!canCreateMoreChildProfiles(children.length)) {
        state = state.copyWith(isCreating: false);
        return PendingOnboardingResumeAction.profileLimitReached;
      }

      final child = await ref
          .read(childrenRepositoryProvider)
          .createChild(
            name: state.childName.trim(),
            age: state.age!,
            avatarId: state.avatarId,
          );
      await ref
          .read(childLearningPreferencesProvider)
          .savePreferredModule(child.id, state.preferredModule);
      ref.invalidate(childrenListProvider);
      state = state.copyWith(isCreating: false, createdChildId: child.id);
      return PendingOnboardingResumeAction.completed;
    } catch (error) {
      if (ErrorMessageMapper.isChildProfileLimitError(error)) {
        state = state.copyWith(isCreating: false, clearCreateError: true);
        return PendingOnboardingResumeAction.profileLimitReached;
      }
      state = state.copyWith(
        isCreating: false,
        createError: ErrorMessageMapper.map(error),
      );
      return PendingOnboardingResumeAction.failed;
    }
  }

  /// Сбрасывает состояние квиза.
  void reset() {
    state = const OnboardingQuizState();
  }
}

/// Результат попытки создать профиль из квиза.
enum PendingOnboardingResumeAction {
  /// Ничего не произошло.
  none,

  /// Нужна авторизация — возвращаем на шаг аккаунта.
  needsAuth,

  /// Профиль успешно создан.
  completed,

  /// Лимит профилей — нужно выбрать существующий.
  profileLimitReached,

  /// Ошибка API.
  failed,
}
