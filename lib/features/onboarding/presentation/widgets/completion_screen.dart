import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/feedback/ui_feedback.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/lesson_chrome.dart';
import '../../../../theme/kids_ui.dart';
import 'onboarding_quiz_scaffold.dart';

/// Экран завершения onboarding: confetti + маскот + большая CTA.
class CompletionScreen extends StatefulWidget {
  /// Создаёт экран завершения.
  const CompletionScreen({
    required this.childName,
    required this.onStartLearning,
    super.key,
  });

  /// Имя ребёнка для заголовка.
  final String childName;

  /// Обработчик кнопки «Начать обучение».
  final VoidCallback onStartLearning;

  @override
  State<CompletionScreen> createState() => _CompletionScreenState();
}

class _CompletionScreenState extends State<CompletionScreen> {
  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _confetti.play();
      uiFeedbackOf(context)?.celebrate();
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.childName.trim().isEmpty
        ? 'ребёнка'
        : widget.childName.trim();

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        OnboardingQuizScaffold(
          body: Column(
            children: [
              const SizedBox(height: 24),
              Image.asset(
                'assets/images/mascot/mascot_celebrate.png',
                width: 148,
                height: 148,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.starBadge,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.secondary.withValues(alpha: 0.25),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.celebration_rounded,
                    size: 52,
                    color: AppColors.secondary,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'План для $name готов!',
                textAlign: TextAlign.center,
                style: GoogleFonts.literata(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Можно начинать первый урок — мы подготовили всё заранее.',
                textAlign: TextAlign.center,
                style: kidsUiTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
            ],
          ),
          bottom: LessonBottomAction(
            label: 'Начать обучение',
            onPressed: widget.onStartLearning,
            accentColor: AppColors.success,
          ),
        ),
        ConfettiWidget(
          confettiController: _confetti,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          numberOfParticles: 24,
          maxBlastForce: 18,
          minBlastForce: 8,
          gravity: 0.2,
          colors: const [
            AppColors.primary,
            AppColors.secondary,
            AppColors.success,
            AppColors.primaryLight,
          ],
        ),
      ],
    );
  }
}
