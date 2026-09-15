import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/utils/child_age.dart';
import '../../../../shared/widgets/age_slider.dart';
import '../../../../theme/kids_ui.dart';
import 'onboarding_hero_image.dart';
import 'onboarding_quiz_scaffold.dart';

/// Экран выбора возраста ребёнка (ползунок 3–13).
class AgeQuestionScreen extends StatefulWidget {
  /// Создаёт экран выбора возраста.
  const AgeQuestionScreen({required this.onSelect, super.key});

  /// Обработчик подтверждения точного возраста.
  final ValueChanged<int> onSelect;

  @override
  State<AgeQuestionScreen> createState() => _AgeQuestionScreenState();
}

class _AgeQuestionScreenState extends State<AgeQuestionScreen> {
  int _age = kChildAgeDefault;

  @override
  Widget build(BuildContext context) {
    return OnboardingQuizScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          const OnboardingHeroImage(
            assetPath: 'assets/images/ahmad_welcome_alphabet.png',
            aspectRatio: 16 / 10,
            fallbackIcon: Icons.cake_rounded,
          ),
          const SizedBox(height: 20),
          Text(
            'Сколько лет вашему ребёнку?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Literata',
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 28),
          AgeSlider(
            value: _age,
            onChanged: (age) => setState(() => _age = age),
          ),
        ],
      ),
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: KidsButton(
          label: 'Далее',
          onPressed: () => widget.onSelect(_age),
          height: 54,
          fontSize: 16,
        ),
      ),
    );
  }
}
