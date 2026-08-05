import 'dart:async';
import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/feedback/ui_feedback.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../../../shared/widgets/progress_stars.dart';
import '../../achievements/presentation/new_badge_dialog.dart';
import '../../achievements/presentation/providers/badges.dart';
import '../../profiles/presentation/providers/children_list.dart';
import '../../progress/data/progress_repository.dart';
import '../../progress/presentation/providers/progress.dart';
import '../domain/models/quiz_question.dart';
import 'drag_match_quiz_widget.dart';
import 'quiz_result.dart';

/// Экран квиза после основного контента урока: один вопрос за раз.
class QuizScreen extends ConsumerStatefulWidget {
  /// Создаёт экран квиза для списка [questions].
  const QuizScreen({required this.questions, super.key});

  /// Вопросы квиза (непустой список).
  final List<QuizQuestion> questions;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  late final List<QuizQuestion> _questions;
  late List<String> _options;
  int _index = 0;
  int _correctCount = 0;
  String? _selectedAnswer;
  bool _answered = false;
  bool _showNext = false;
  Timer? _revealTimer;

  QuizQuestion get _current => _questions[_index];

  @override
  void initState() {
    super.initState();
    _questions = List<QuizQuestion>.from(widget.questions)
      ..sort((a, b) => a.order.compareTo(b.order));
    _options = _current.isDragMatch
        ? const <String>[]
        : shuffledAnswersFor(_current);
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    super.dispose();
  }

  void _selectAnswer(String answer) {
    if (_answered) {
      return;
    }

    final isCorrect = answer == _current.correctAnswer;
    ref.read(uiFeedbackProvider).quizAnswerSelected(isCorrect: isCorrect);
    _markAnswered(isCorrect: isCorrect, selectedAnswer: answer);
  }

  void _onDragMatchCompleted() {
    if (_answered) {
      return;
    }
    ref.read(uiFeedbackProvider).quizAnswerSelected(isCorrect: true);
    _markAnswered(isCorrect: true);
  }

  void _markAnswered({required bool isCorrect, String? selectedAnswer}) {
    setState(() {
      _selectedAnswer = selectedAnswer;
      _answered = true;
      if (isCorrect) {
        _correctCount++;
      }
    });

    _revealTimer?.cancel();
    _revealTimer = Timer(const Duration(milliseconds: 550), () {
      if (!mounted) {
        return;
      }
      setState(() => _showNext = true);
    });
  }

  void _goNext() {
    if (_index >= _questions.length - 1) {
      final stars = starsFromQuizScore(
        correctCount: _correctCount,
        totalCount: _questions.length,
      );
      Navigator.of(context).pop(
        QuizResult(
          correctCount: _correctCount,
          totalCount: _questions.length,
          stars: stars,
        ),
      );
      return;
    }

    setState(() {
      _index++;
      _options = _current.isDragMatch
          ? const <String>[]
          : shuffledAnswersFor(_current);
      _selectedAnswer = null;
      _answered = false;
      _showNext = false;
    });
  }

  Color _optionBorderColor(String option) {
    if (!_answered) {
      return AppColors.border;
    }
    if (option == _current.correctAnswer) {
      return AppColors.success;
    }
    if (option == _selectedAnswer) {
      return AppColors.error;
    }
    return AppColors.border;
  }

  Color _optionFillColor(String option) {
    if (!_answered) {
      return AppColors.surface;
    }
    if (option == _current.correctAnswer) {
      return AppColors.success.withValues(alpha: 0.12);
    }
    if (option == _selectedAnswer) {
      return AppColors.error.withValues(alpha: 0.12);
    }
    return AppColors.surface;
  }

  @override
  Widget build(BuildContext context) {
    final total = _questions.length;
    final isLast = _index >= total - 1;
    final progress = ((_index + 1) / total).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          LessonTopBar(
            title: 'Проверим знания',
            subtitle: 'Вопрос ${_index + 1} из $total',
            trailing: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${_index + 1}/$total',
                  style: GoogleFonts.nunito(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: 72,
                  height: 8,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: AppColors.primaryLight,
                      valueColor: const AlwaysStoppedAnimation(
                        AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.hero),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          blurRadius: 22,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.starBadge,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Вопрос ${_index + 1}',
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _current.questionText,
                          style: GoogleFonts.literata(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                            height: 1.35,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_current.isDragMatch)
                    DragMatchQuizWidget(
                      key: ValueKey(_current.id),
                      pairs: _current.matchPairs,
                      onCompleted: _onDragMatchCompleted,
                    )
                  else
                    for (final option in _options) ...[
                      _QuizOptionCard(
                        label: option,
                        borderColor: _optionBorderColor(option),
                        fillColor: _optionFillColor(option),
                        onTap: _answered ? null : () => _selectAnswer(option),
                      ),
                      const SizedBox(height: 10),
                    ],
                ],
              ),
            ),
          ),
          if (_showNext)
            LessonBottomAction(
              label: isLast ? 'Узнать результат' : 'Далее',
              onPressed: _goNext,
            ),
        ],
      ),
    );
  }
}

class _QuizOptionCard extends StatelessWidget {
  const _QuizOptionCard({
    required this.label,
    required this.borderColor,
    required this.fillColor,
    required this.onTap,
  });

  final String label;
  final Color borderColor;
  final Color fillColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: fillColor,
      borderRadius: BorderRadius.circular(AppRadius.cardLarge),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        child: Ink(
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(AppRadius.cardLarge),
            border: Border.all(color: borderColor, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

/// Завершает урок: при наличии вопросов показывает [QuizScreen], затем
/// сохраняет прогресс и диалог результата (с конфетти при 3 звёздах).
///
/// Возвращает `false`, если пользователь вышел из квиза без завершения.
Future<bool> completeLessonWithOptionalQuiz({
  required BuildContext context,
  required WidgetRef ref,
  required String childId,
  required String lessonId,
  required List<QuizQuestion> questions,
}) async {
  var stars = 3;

  if (questions.isNotEmpty) {
    final result = await Navigator.of(context).push<QuizResult>(
      MaterialPageRoute(builder: (_) => QuizScreen(questions: questions)),
    );
    if (result == null) {
      return false;
    }
    stars = result.stars;
  }

  final saveResult = await ref
      .read(progressRepositoryProvider)
      .saveProgress(childId: childId, lessonId: lessonId, stars: stars);
  ref.invalidate(progressProvider(childId));
  ref.invalidate(childrenListProvider);
  if (saveResult.newlyAwardedBadges.isNotEmpty) {
    ref.invalidate(badgesProvider(childId));
  }

  if (!context.mounted) {
    return true;
  }

  await showLessonCompletedDialog(
    context: context,
    stars: stars,
    popRoute: false,
  );

  if (!context.mounted) {
    return true;
  }

  await showNewlyAwardedBadges(
    context: context,
    badges: saveResult.newlyAwardedBadges,
  );

  if (context.mounted) {
    context.pop();
  }
  return true;
}

/// Диалог «Урок пройден!» с звёздами и конфетти при [stars] == 3.
///
/// Если [popRoute] = true (по умолчанию), после закрытия диалога
/// выполняется `context.pop()` (возврат к списку уроков).
Future<void> showLessonCompletedDialog({
  required BuildContext context,
  required int stars,
  bool popRoute = true,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return _LessonCompletedDialog(
        stars: stars,
        onDone: () {
          Navigator.of(dialogContext).pop();
          if (popRoute && context.mounted) {
            context.pop();
          }
        },
      );
    },
  );
}

class _LessonCompletedDialog extends StatefulWidget {
  const _LessonCompletedDialog({required this.stars, required this.onDone});

  final int stars;
  final VoidCallback onDone;

  @override
  State<_LessonCompletedDialog> createState() => _LessonCompletedDialogState();
}

class _LessonCompletedDialogState extends State<_LessonCompletedDialog> {
  ConfettiController? _confetti;

  @override
  void initState() {
    super.initState();
    if (widget.stars >= 3) {
      _confetti = ConfettiController(duration: const Duration(seconds: 2));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _confetti?.play();
      uiFeedbackOf(context)?.celebrate();
    });
  }

  @override
  void dispose() {
    _confetti?.dispose();
    super.dispose();
  }

  String get _starsLabel {
    return switch (widget.stars) {
      3 => 'Ты заработал 3 звезды',
      2 => 'Ты заработал 2 звезды',
      _ => 'Ты заработал 1 звезду',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.cardLarge),
          ),
          title: Text(
            'Урок пройден!',
            textAlign: TextAlign.center,
            style: GoogleFonts.literata(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _starsLabel,
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.m),
              ProgressStars(count: widget.stars, size: 40),
              const SizedBox(height: AppSpacing.s),
              Text(
                'Машаллах! Продолжай в том же духе',
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          actions: [
            SizedBox(
              width: double.infinity,
              child: AppButton(
                label: 'Вернуться к урокам',
                onPressed: widget.onDone,
              ),
            ),
          ],
        ),
        if (_confetti != null)
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti!,
              blastDirection: -pi / 2,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.05,
              numberOfParticles: 18,
              maxBlastForce: 25,
              minBlastForce: 8,
              gravity: 0.2,
              colors: const [
                AppColors.secondary,
                AppColors.success,
                AppColors.primary,
                AppColors.starBadge,
              ],
            ),
          ),
      ],
    );
  }
}
