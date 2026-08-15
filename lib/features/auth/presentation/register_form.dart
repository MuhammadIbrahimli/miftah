import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/pin_entry_dialog.dart';
import '../../parent/data/parent_pin_repository.dart';
import 'auth_form_styles.dart';
import 'providers/auth_state.dart';

/// Форма регистрации родителя: учётные данные, затем PIN-код.
class RegisterForm extends ConsumerStatefulWidget {
  /// Создаёт форму регистрации.
  const RegisterForm({
    required this.onBusyChanged,
    required this.onPinStepChanged,
    super.key,
  });

  /// Сообщает экрану о выполняющемся запросе.
  final ValueChanged<bool> onBusyChanged;

  /// Сообщает экрану о переходе на шаг ввода PIN-кода.
  final ValueChanged<bool> onPinStepChanged;

  @override
  ConsumerState<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends ConsumerState<RegisterForm> {
  final _accountFormKey = GlobalKey<FormState>();
  final _pinFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _pinController = TextEditingController();
  final _pinConfirmController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _isPinStep = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _pinController.dispose();
    _pinConfirmController.dispose();
    super.dispose();
  }

  void _setLoading(bool value) {
    setState(() => _isLoading = value);
    widget.onBusyChanged(value);
  }

  void _setPinStep(bool value) {
    setState(() => _isPinStep = value);
    widget.onPinStepChanged(value);
  }

  void _goToPinStep() {
    if (!_accountFormKey.currentState!.validate() || _isLoading) {
      return;
    }
    _setPinStep(true);
  }

  Future<void> _submit() async {
    if (!_pinFormKey.currentState!.validate() || _isLoading) {
      return;
    }

    _setLoading(true);
    try {
      await ref
          .read(authStateProvider.notifier)
          .register(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
      await ref.read(parentPinRepositoryProvider).savePin(_pinController.text);
      // Редирект на /profiles выполняет go_router по authStateProvider.
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(ErrorMessageMapper.map(error))));
    } finally {
      if (mounted) {
        _setLoading(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ключи форм различаются, поэтому шаги сменяются кросс-фейдом.
    return AuthContentSwitcher(
      child: _isPinStep ? _buildPinStep() : _buildAccountStep(),
    );
  }

  Widget _buildAccountStep() {
    return Form(
      key: _accountFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: authFieldDecoration(
              hint: 'Ваше имя',
              icon: Icons.person_outline,
            ),
            enabled: !_isLoading,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Введите имя';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: authFieldDecoration(
              hint: 'Email родителя',
              icon: Icons.mail_outline,
            ),
            enabled: !_isLoading,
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
            decoration: authFieldDecoration(
              hint: 'Пароль',
              icon: Icons.lock_outline,
              suffix: IconButton(
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            enabled: !_isLoading,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Введите пароль';
              }
              if (value.length < 8) {
                return 'Минимум 8 символов';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          PrimaryAuthButton(
            label: 'Далее',
            onPressed: _isLoading ? null : _goToPinStep,
          ),
          const SizedBox(height: 14),
          Text(
            'Вы сможете добавить профили детей после регистрации',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPinStep() {
    return Form(
      key: _pinFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: _isLoading ? null : () => _setPinStep(false),
                icon: const Icon(Icons.arrow_back),
                color: AppColors.primary,
              ),
              Expanded(
                child: Text(
                  'PIN-код родителя',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Придумайте 4-значный PIN для родительского кабинета. '
            'Дети не смогут открыть настройки без него.',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _pinController,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            enabled: !_isLoading,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: authFieldDecoration(
              hint: 'PIN-код',
              icon: Icons.lock_outline,
            ).copyWith(counterText: ''),
            validator: validateParentPin,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _pinConfirmController,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            enabled: !_isLoading,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: authFieldDecoration(
              hint: 'Повторите PIN-код',
              icon: Icons.lock_outline,
            ).copyWith(counterText: ''),
            validator: (value) {
              final base = validateParentPin(value);
              if (base != null) {
                return base;
              }
              if (value != _pinController.text) {
                return 'PIN-коды не совпадают';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          PrimaryAuthButton(
            label: 'Зарегистрироваться',
            onPressed: _isLoading ? null : _submit,
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }
}
