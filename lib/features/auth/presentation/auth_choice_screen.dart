import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/islamic_decor.dart';

/// Эмоциональная точка входа перед формами регистрации и авторизации.
class AuthChoiceScreen extends StatelessWidget {
  /// Создаёт экран выбора способа входа.
  const AuthChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const TopArchDecor(opacity: 0.12),
          const BottomArchDecor(opacity: 0.1),
          const Positioned(
            top: 132,
            left: 34,
            child: Star8Decor(size: 28, opacity: 0.28),
          ),
          const Positioned(
            right: 38,
            bottom: 170,
            child: Star8Decor(size: 38, opacity: 0.18),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CrescentLogo(size: 96),
                      const SizedBox(height: AppSpacing.m),
                      Text(
                        'Miftah',
                        style: GoogleFonts.amiri(
                          color: AppColors.primary,
                          fontSize: 42,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        'Откройте мир знаний вместе',
                        textAlign: TextAlign.center,
                        style: textTheme.displaySmall?.copyWith(height: 1.15),
                      ),
                      const SizedBox(height: AppSpacing.m),
                      Text(
                        'Создайте семейное пространство для добрых открытий и первых уверенных шагов в обучении.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl + AppSpacing.s),
                      ElevatedButton(
                        onPressed: () => context.go('/register'),
                        child: const Text('Создать аккаунт'),
                      ),
                      const SizedBox(height: AppSpacing.m),
                      OutlinedButton(
                        onPressed: () => context.go('/login'),
                        child: const Text('Войти'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
