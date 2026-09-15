import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/islamic_decor.dart';
import '../../../shared/widgets/miftah_logo.dart';
import '../../../theme/kids_ui.dart';
import 'auth_form_styles.dart';
import 'login_form.dart';
import 'register_form.dart';

/// Экран аутентификации родителя с вкладками «Войти» и «Регистрация».
///
/// Шапка, декор и карточка общие для обеих вкладок: при переключении
/// меняется только содержимое формы.
class AuthScreen extends StatefulWidget {
  /// Создаёт экран на вкладке входа ([isLogin]) или регистрации.
  const AuthScreen({required this.isLogin, super.key});

  /// Показана ли вкладка входа.
  final bool isLogin;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isBusy = false;
  bool _isPinStep = false;

  @override
  void didUpdateWidget(covariant AuthScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLogin != widget.isLogin) {
      _isBusy = false;
      _isPinStep = false;
    }
  }

  void _setBusy(bool value) {
    if (_isBusy != value) {
      setState(() => _isBusy = value);
    }
  }

  void _setPinStep(bool value) {
    if (_isPinStep != value) {
      setState(() => _isPinStep = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const _AuthHeaderBackground(),
          const TopArchDecor(opacity: 0.18),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: KidsIconButton(
                      icon: Icons.chevron_left_rounded,
                      onPressed: _isBusy
                          ? null
                          : () => context.go('/auth-choice'),
                      size: 42,
                      iconSize: 28,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const MiftahLogo(size: 72),
                  const SizedBox(height: 12),
                  Text(
                    'Miftah',
                    style: TextStyle(
                      fontFamily: 'Literata',
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isPinStep
                        ? 'PIN-код родителя'
                        : 'Исламское обучение для детей',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary.withValues(alpha: 0.82),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  const SizedBox(height: AppSpacing.s),
                  AuthFormCard(
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!_isPinStep) ...[
                            AuthTabs(
                              isLogin: widget.isLogin,
                              onLogin: widget.isLogin || _isBusy
                                  ? null
                                  : () => context.go('/login'),
                              onRegister: !widget.isLogin || _isBusy
                                  ? null
                                  : () => context.go('/register'),
                            ),
                            const SizedBox(height: 24),
                          ],
                          AuthContentSwitcher(
                            slideFrom: widget.isLogin
                                ? const Offset(-0.14, 0)
                                : const Offset(0.14, 0),
                            child: widget.isLogin
                                ? LoginForm(
                                    key: const ValueKey('login-form'),
                                    onBusyChanged: _setBusy,
                                  )
                                : RegisterForm(
                                    key: const ValueKey('register-form'),
                                    onBusyChanged: _setBusy,
                                    onPinStepChanged: _setPinStep,
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Безопасное обучение для детей · بِسْمِ اللَّهِ',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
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

/// Мягкий градиентный хедер, который не затрагивает фон формы.
class _AuthHeaderBackground extends StatelessWidget {
  const _AuthHeaderBackground();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: 230,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primaryLight,
                AppColors.primaryLight.withValues(alpha: 0.55),
                AppColors.background.withValues(alpha: 0),
              ],
              stops: const [0, 0.58, 1],
            ),
          ),
        ),
      ),
    );
  }
}
