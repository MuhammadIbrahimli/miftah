import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/islamic_decor.dart';

/// Общая обёртка шагов onboarding-квиза с декоративным фоном.
class OnboardingQuizScaffold extends StatelessWidget {
  /// Создаёт обёртку шага квиза.
  const OnboardingQuizScaffold({
    required this.body,
    this.bottom,
    super.key,
  });

  /// Основное содержимое шага.
  final Widget body;

  /// Нижняя зона (кнопка действия).
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const TopArchDecor(opacity: 0.07),
          const BottomArchDecor(opacity: 0.06),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                    child: body,
                  ),
                ),
                if (bottom != null) bottom!,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
