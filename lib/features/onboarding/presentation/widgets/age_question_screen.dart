import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_theme.dart';
import 'onboarding_quiz_scaffold.dart';

/// Вариант возрастной группы в квизе.
typedef AgeGroupOption = ({
  String value,
  String label,
  String? badge,
  bool badgeIsSuccess,
  String? caption,
});

/// Экран выбора возраста ребёнка.
class AgeQuestionScreen extends StatelessWidget {
  /// Создаёт экран выбора возраста.
  const AgeQuestionScreen({required this.onSelect, super.key});

  /// Обработчик выбора возрастной группы.
  final ValueChanged<String> onSelect;

  static const options = <AgeGroupOption>[
    (
      value: '3-5',
      label: '3–5 лет',
      badge: null,
      badgeIsSuccess: false,
      caption: 'Уроки для этого возраста готовятся',
    ),
    (
      value: '6-9',
      label: '6–9 лет',
      badge: 'Доступно сейчас',
      badgeIsSuccess: true,
      caption: null,
    ),
    (
      value: '10-13',
      label: '10–13 лет',
      badge: null,
      badgeIsSuccess: false,
      caption: 'Уроки для этого возраста готовятся',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return OnboardingQuizScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          Text(
            'Сколько лет вашему ребёнку?',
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
            _AgeGroupCard(
              label: option.label,
              badge: option.badge,
              badgeIsSuccess: option.badgeIsSuccess,
              caption: option.caption,
              onTap: () => onSelect(option.value),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _AgeGroupCard extends StatelessWidget {
  const _AgeGroupCard({
    required this.label,
    required this.onTap,
    this.badge,
    this.badgeIsSuccess = false,
    this.caption,
  });

  final String label;
  final VoidCallback onTap;
  final String? badge;
  final bool badgeIsSuccess;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 22,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: GoogleFonts.literata(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    if (badge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: badgeIsSuccess
                              ? AppColors.success.withValues(alpha: 0.14)
                              : AppColors.starBadge,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          badge!,
                          style: GoogleFonts.nunito(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: badgeIsSuccess
                                ? AppColors.success
                                : AppColors.secondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (caption != null) ...[
          const SizedBox(height: 6),
          Text(
            caption!,
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary.withValues(alpha: 0.85),
            ),
          ),
        ],
      ],
    );
  }
}
