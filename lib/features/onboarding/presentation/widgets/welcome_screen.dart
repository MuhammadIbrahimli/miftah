import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/lesson_chrome.dart';
import 'onboarding_hero_image.dart';
import 'onboarding_quiz_scaffold.dart';

/// Экран приветствия onboarding-квиза.
class WelcomeScreen extends StatelessWidget {
  /// Создаёт экран приветствия.
  const WelcomeScreen({required this.onStart, super.key});

  /// Обработчик кнопки «Начать».
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return OnboardingQuizScaffold(
      body: Column(
        children: [
          const OnboardingHeroImage(
            assetPath: 'assets/images/onboarding_welcome.png',
            aspectRatio: 4 / 3,
            fallbackIcon: Icons.auto_stories_rounded,
          ),
          const SizedBox(height: 24),
          Text(
            'Обучение Исламу, которое действительно нравится детям',
            textAlign: TextAlign.center,
            style: GoogleFonts.literata(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Короткие уроки, добрые истории и спокойный темп — чтобы ребёнок '
            'открывал знания с радостью.',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
        ],
      ),
      bottom: LessonBottomAction(label: 'Начать', onPressed: onStart),
    );
  }
}
