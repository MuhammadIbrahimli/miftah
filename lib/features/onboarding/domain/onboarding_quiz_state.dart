/// Режим авторизации на шаге onboarding-квиза.
enum OnboardingAuthMode {
  /// Регистрация нового родителя.
  register,

  /// Вход в существующий аккаунт.
  login,
}

/// Пол ребёнка для фильтрации аватаров.
enum ChildGender {
  /// Мальчик.
  boy,

  /// Девочка.
  girl,
}

/// Состояние интерактивного onboarding-квиза.
class OnboardingQuizState {
  /// Создаёт состояние квиза.
  const OnboardingQuizState({
    this.ageGroup,
    this.preferredModule,
    this.childName = '',
    this.childGender,
    this.avatarId,
    this.pageIndex = 0,
    this.authMode = OnboardingAuthMode.register,
    this.parentName = '',
    this.parentEmail = '',
    this.parentPassword = '',
    this.createdChildId,
    this.isCreating = false,
    this.isAuthenticating = false,
    this.createError,
    this.authError,
  });

  /// Возрастная группа ребёнка (`3-5`, `6-9`, `10-13`).
  final String? ageGroup;

  /// Предпочитаемый модуль (`alphabet`, `surahs`, `dua`) или `null` для «всё».
  final String? preferredModule;

  /// Имя ребёнка из формы.
  final String childName;

  /// Пол ребёнка для каталога аватаров.
  final ChildGender? childGender;

  /// Id аватара из каталога (`boy_1`, `girl_2`, …).
  final String? avatarId;

  /// Текущая страница PageView (0–8).
  final int pageIndex;

  /// Регистрация или вход на шаге аккаунта родителя.
  final OnboardingAuthMode authMode;

  /// Имя родителя (регистрация).
  final String parentName;

  /// Email родителя.
  final String parentEmail;

  /// Пароль родителя.
  final String parentPassword;

  /// Id созданного профиля после LoadingScreen.
  final String? createdChildId;

  /// Идёт ли создание профиля на сервере.
  final bool isCreating;

  /// Идёт ли запрос регистрации / входа.
  final bool isAuthenticating;

  /// Текст ошибки создания профиля.
  final String? createError;

  /// Текст ошибки авторизации.
  final String? authError;

  /// Индекс экрана загрузки в PageView.
  static const loadingPageIndex = 6;

  /// Индекс экрана выбора профиля при лимите.
  static const profileLimitPageIndex = 7;

  /// Индекс экрана завершения.
  static const completionPageIndex = 8;

  /// Можно ли перейти к шагу аккаунта родителя.
  bool get canProceedToAccount =>
      ageGroup != null &&
      childName.trim().isNotEmpty &&
      childGender != null &&
      avatarId != null &&
      !isCreating;

  /// Можно ли перейти к экрану загрузки.
  bool get canProceedToLoading => canProceedToAccount && !isAuthenticating;

  /// Можно ли перейти к шагу PIN после заполнения регистрации.
  bool get canProceedToPin =>
      parentName.trim().isNotEmpty &&
      parentEmail.trim().isNotEmpty &&
      parentPassword.length >= 8;

  /// Копия с изменёнными полями.
  OnboardingQuizState copyWith({
    String? ageGroup,
    String? preferredModule,
    bool clearPreferredModule = false,
    String? childName,
    ChildGender? childGender,
    String? avatarId,
    bool clearAvatarId = false,
    int? pageIndex,
    OnboardingAuthMode? authMode,
    String? parentName,
    String? parentEmail,
    String? parentPassword,
    String? createdChildId,
    bool? isCreating,
    bool? isAuthenticating,
    String? createError,
    bool clearCreateError = false,
    String? authError,
    bool clearAuthError = false,
  }) {
    return OnboardingQuizState(
      ageGroup: ageGroup ?? this.ageGroup,
      preferredModule: clearPreferredModule
          ? null
          : preferredModule ?? this.preferredModule,
      childName: childName ?? this.childName,
      childGender: childGender ?? this.childGender,
      avatarId: clearAvatarId ? null : avatarId ?? this.avatarId,
      pageIndex: pageIndex ?? this.pageIndex,
      authMode: authMode ?? this.authMode,
      parentName: parentName ?? this.parentName,
      parentEmail: parentEmail ?? this.parentEmail,
      parentPassword: parentPassword ?? this.parentPassword,
      createdChildId: createdChildId ?? this.createdChildId,
      isCreating: isCreating ?? this.isCreating,
      isAuthenticating: isAuthenticating ?? this.isAuthenticating,
      createError: clearCreateError ? null : createError ?? this.createError,
      authError: clearAuthError ? null : authError ?? this.authError,
    );
  }
}
