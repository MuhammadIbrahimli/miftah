import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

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

  /// Обработчик кнопки «Открыть первую главу».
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
                  child: Icon(
                    Icons.auto_stories_rounded,
                    size: 52,
                    color: AppColors.secondary,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Книга для $name готова!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Literata',
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Можно открыть первую главу — мы подготовили всё заранее.',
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
            label: 'Открыть первую главу',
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
          colors: [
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
