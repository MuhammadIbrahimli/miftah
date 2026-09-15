import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/feedback/ui_feedback.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/mascot_speech_bubble.dart';
import '../../../../theme/kids_ui.dart';
import '../../domain/models/quiz_question.dart';
import '../quiz_result.dart';

/// Встроенный мини-вопрос из существующих [QuizQuestion] урока.
///
/// Не выдумывает формулировки: только playable multiple-choice.
class MicroQuizPrompt extends ConsumerStatefulWidget {
  /// Создаёт мини-вопрос по [question].
  const MicroQuizPrompt({
    required this.question,
    required this.onCompleted,
    this.title = 'Вспомни',
    super.key,
  });

  /// Вопрос из данных урока.
  final QuizQuestion question;

  /// Заголовок блока.
  final String title;

  /// Вызывается после верного ответа (или исчерпания попыток с показом верного).
  final VoidCallback onCompleted;

  @override
  ConsumerState<MicroQuizPrompt> createState() => _MicroQuizPromptState();
}

class _MicroQuizPromptState extends ConsumerState<MicroQuizPrompt> {
  static const _maxAttempts = 3;

  late List<String> _options;
  int _attemptsLeft = _maxAttempts;
  bool _done = false;
  String? _selected;
  bool _revealCorrect = false;
  MascotPose? _mascotPose;
  String? _mascotLine;

  @override
  void initState() {
    super.initState();
    _options = shuffledAnswersFor(widget.question);
  }

  @override
  void didUpdateWidget(covariant MicroQuizPrompt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.question.id != widget.question.id) {
      _options = shuffledAnswersFor(widget.question);
      _attemptsLeft = _maxAttempts;
      _done = false;
      _selected = null;
      _revealCorrect = false;
      _mascotPose = null;
      _mascotLine = null;
    }
  }

  void _select(String answer) {
    if (_done) {
      return;
    }
    final correct = answer == widget.question.correctAnswer;
    if (correct) {
      ref.read(uiFeedbackProvider).quizAnswerSelected(isCorrect: true);
      setState(() {
        _selected = answer;
        _done = true;
        _revealCorrect = true;
        _mascotPose = MascotPose.happy;
        _mascotLine = MascotLines.correct;
      });
      widget.onCompleted();
      return;
    }

    ref.read(uiFeedbackProvider).quizAnswerWrong();
    final remaining = _attemptsLeft - 1;
    final exhausted = remaining <= 0;
    setState(() {
      _selected = answer;
      _attemptsLeft = remaining;
      _revealCorrect = exhausted;
      if (exhausted) {
        _done = true;
        _mascotPose = null;
        _mascotLine = null;
      } else {
        _mascotPose = MascotPose.thinking;
        _mascotLine = MascotLines.tryAgain;
      }
    });
    if (exhausted) {
      widget.onCompleted();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.question.isDragMatch || _options.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      key: ValueKey('micro_quiz_${widget.question.id}'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: TextStyle(
              fontFamily: 'Literata',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.question.questionText,
            style: kidsUiTextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          for (final option in _options) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: _optionColor(option),
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: InkWell(
                  onTap: _done && !_revealCorrect
                      ? null
                      : (_done ? null : () => _select(option)),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Text(
                      option,
                      style: kidsUiTextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                      textScaler: MediaQuery.textScalerOf(context).clamp(
                        minScaleFactor: 1,
                        maxScaleFactor: 1.35,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (_mascotPose != null && _mascotLine != null) ...[
            const SizedBox(height: 4),
            MascotSpeechBubble(
              pose: _mascotPose!,
              text: _mascotLine!,
              mascotSize: 56,
            ),
          ],
        ],
      ),
    );
  }

  Color _optionColor(String option) {
    if (_selected == option && option != widget.question.correctAnswer) {
      return AppColors.error.withValues(alpha: 0.18);
    }
    if (_revealCorrect && option == widget.question.correctAnswer) {
      return AppColors.success.withValues(alpha: 0.18);
    }
    return AppColors.inputFill;
  }
}
