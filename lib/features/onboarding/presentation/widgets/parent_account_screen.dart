import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/auth_form_styles.dart';
import '../../../auth/presentation/providers/auth_state.dart';
import '../../domain/onboarding_quiz_state.dart';
import '../providers/onboarding_quiz_notifier.dart';
import 'onboarding_quiz_scaffold.dart';

/// Шаг onboarding-квиза: аккаунт родителя (регистрация или вход).
class ParentAccountScreen extends ConsumerStatefulWidget {
  /// Создаёт экран аккаунта родителя.
  const ParentAccountScreen({super.key});

  @override
  ConsumerState<ParentAccountScreen> createState() =>
      _ParentAccountScreenState();
}

class _ParentAccountScreenState extends ConsumerState<ParentAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _trySkipToLoading();
    });
  }

  void _trySkipToLoading() {
    ref
        .read(onboardingQuizNotifierProvider.notifier)
        .skipToLoadingIfAuthenticated();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitRegister() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    ref
        .read(onboardingQuizNotifierProvider.notifier)
        .setParentCredentials(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
    ref.read(onboardingQuizNotifierProvider.notifier).nextPage();
  }

  Future<void> _submitLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final success = await ref
        .read(onboardingQuizNotifierProvider.notifier)
        .loginAndContinue(
          email: _emailController.text,
          password: _passwordController.text,
        );

    if (!success && mounted) {
      final error = ref.read(onboardingQuizNotifierProvider).authError;
      if (error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quiz = ref.watch(onboardingQuizNotifierProvider);
    final notifier = ref.read(onboardingQuizNotifierProvider.notifier);

    ref.listen(authStateProvider, (previous, next) {
      if (next.valueOrNull == true && quiz.pageIndex == 4) {
        _trySkipToLoading();
      }
    });

    ref.listen(
      onboardingQuizNotifierProvider.select((state) => state.createError),
      (previous, next) {
        if (next != null && mounted && quiz.pageIndex == 4) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(next)));
        }
      },
    );

    final isRegister = quiz.authMode == OnboardingAuthMode.register;
    final childName = quiz.childName.trim().isEmpty
        ? 'ребёнка'
        : quiz.childName.trim();

    return OnboardingQuizScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Text(
            'Сохраните план для $childName',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Literata',
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Создайте семейный аккаунт — так прогресс сохранится и будет '
            'доступен на всех устройствах. Лимит профилей проверим после '
            'входа или регистрации.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          AuthTabs(
            isLogin: !isRegister,
            onLogin: quiz.isAuthenticating
                ? null
                : () => notifier.setAuthMode(OnboardingAuthMode.login),
            onRegister: quiz.isAuthenticating
                ? null
                : () => notifier.setAuthMode(OnboardingAuthMode.register),
          ),
          const SizedBox(height: 20),
          AuthFormCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isRegister) ...[
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      enabled: !quiz.isAuthenticating,
                      decoration: authFieldDecoration(
                        hint: 'Ваше имя',
                        icon: Icons.person_outline,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Введите имя';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                  ],
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    enabled: !quiz.isAuthenticating,
                    decoration: authFieldDecoration(
                      hint: 'Email родителя',
                      icon: Icons.mail_outline,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Введите email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    enabled: !quiz.isAuthenticating,
                    decoration: authFieldDecoration(
                      hint: 'Пароль',
                      icon: Icons.lock_outline,
                      suffix: IconButton(
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Введите пароль';
                      }
                      if (isRegister && value.length < 8) {
                        return 'Минимум 8 символов';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  PrimaryAuthButton(
                    label: isRegister ? 'Далее' : 'Войти',
                    isLoading: quiz.isAuthenticating,
                    onPressed: quiz.isAuthenticating
                        ? null
                        : isRegister
                        ? _submitRegister
                        : _submitLogin,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
