import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/module_icons.dart';
import 'onboarding_hero_image.dart';
import 'onboarding_quiz_scaffold.dart';

/// Вариант цели обучения в квизе.
typedef GoalOption = ({
  String? moduleId,
  String label,
  IconData icon,
  String? iconAsset,
  Color color,
});

/// Экран выбора первого модуля для изучения.
class GoalQuestionScreen extends StatelessWidget {
  /// Создаёт экран выбора цели.
  const GoalQuestionScreen({required this.onSelect, super.key});

  /// Обработчик выбора цели (`moduleId` = `null` для «всё по шагам»).
  final ValueChanged<String?> onSelect;

  static final options = <GoalOption>[
    (
      moduleId: 'alphabet',
      label: 'Арабский алфавит',
      icon: ModuleIcons.fallbackIconFor('alphabet'),
      iconAsset: ModuleIcons.assetFor('alphabet'),
      color: ModuleIcons.accentColorFor('alphabet'),
    ),
    (
      moduleId: 'surahs',
      label: 'Суры',
      icon: ModuleIcons.fallbackIconFor('surahs'),
      iconAsset: ModuleIcons.assetFor('surahs'),
      color: ModuleIcons.accentColorFor('surahs'),
    ),
    (
      moduleId: 'dua',
      label: 'Дуа и адабы',
      icon: ModuleIcons.fallbackIconFor('dua'),
      iconAsset: ModuleIcons.assetFor('dua'),
      color: ModuleIcons.accentColorFor('dua'),
    ),
    (
      moduleId: null,
      label: 'Всё по шагам',
      icon: Icons.auto_stories_rounded,
      iconAsset: null,
      color: const Color(0xFF1A4080),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return OnboardingQuizScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          const OnboardingHeroImage(
            assetPath: 'assets/images/onboarding_goals.png',
            aspectRatio: 16 / 10,
            fallbackIcon: Icons.explore_rounded,
          ),
          const SizedBox(height: 20),
          Text(
            'Что хотите изучить в первую очередь?',
            textAlign: TextAlign.center,
            style: GoogleFonts.literata(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 28),
          for (final option in options) ...[
            _GoalCard(
              label: option.label,
              icon: option.icon,
              iconAsset: option.iconAsset,
              color: option.color,
              onTap: () => onSelect(option.moduleId),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.iconAsset,
  });

  final String label;
  final IconData icon;
  final String? iconAsset;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.cardLarge),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.cardLarge),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: color.withValues(alpha: 0.25)),
                  ),
                  alignment: Alignment.center,
                  child: iconAsset != null
                      ? Image.asset(
                          iconAsset!,
                          width: 26,
                          height: 26,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) =>
                              Icon(icon, color: color, size: 24),
                        )
                      : Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: GoogleFonts.literata(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
