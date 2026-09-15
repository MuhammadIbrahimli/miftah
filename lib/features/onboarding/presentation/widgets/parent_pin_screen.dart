import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/error_message_mapper.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/pin_entry_dialog.dart';
import '../../../auth/presentation/auth_form_styles.dart';
import '../providers/onboarding_quiz_notifier.dart';
import 'onboarding_quiz_scaffold.dart';

/// Шаг onboarding-квиза: PIN-код родительского кабинета.
class ParentPinScreen extends ConsumerStatefulWidget {
  /// Создаёт экран PIN-кода.
  const ParentPinScreen({super.key});

  @override
  ConsumerState<ParentPinScreen> createState() => _ParentPinScreenState();
}

class _ParentPinScreenState extends ConsumerState<ParentPinScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pinController = TextEditingController();
  final _pinConfirmController = TextEditingController();

  @override
  void dispose() {
    _pinController.dispose();
    _pinConfirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final success = await ref
        .read(onboardingQuizNotifierProvider.notifier)
        .registerAndContinue(pin: _pinController.text);

    if (!success && mounted) {
      final error = ref.read(onboardingQuizNotifierProvider).authError;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErrorMessageMapper.map(Exception(error)))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quiz = ref.watch(onboardingQuizNotifierProvider);
    final notifier = ref.read(onboardingQuizNotifierProvider.notifier);

    return OnboardingQuizScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: quiz.isAuthenticating
                  ? null
                  : () => notifier.goToPage(4),
              icon: const Icon(Icons.arrow_back_rounded),
              color: AppColors.primary,
            ),
          ),
          Text(
            'PIN-код родителя',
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
            'Придумайте 4-значный PIN для родительского кабинета. '
            'Дети не смогут открыть настройки без него.',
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
          AuthFormCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _pinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    enabled: !quiz.isAuthenticating,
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
                    enabled: !quiz.isAuthenticating,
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
                    label: 'Создать аккаунт',
                    isLoading: quiz.isAuthenticating,
                    onPressed: quiz.isAuthenticating ? null : _submit,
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
