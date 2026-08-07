import 'dart:async';
import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/feedback/ui_feedback.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../../../theme/kids_ui.dart';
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
  static const int _maxLives = 3;

  late final List<QuizQuestion> _questions;
  late List<String> _options;
  int _index = 0;
  int _correctCount = 0;
  int _lives = _maxLives;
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
      } else if (_lives > 0) {
        // Мягкий «игровой» счётчик: не блокируем квиз при 0 жизней.
        _lives--;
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

  @override
  Widget build(BuildContext context) {
    final total = _questions.length;
    final isLast = _index >= total - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          LessonTopBar(
            title: 'Проверим знания',
            subtitle: 'Вопрос ${_index + 1} из $total',
            trailing: _QuizAttemptsBadge(lives: _lives),
          ),
          // Как в Duolingo: одна общая полоса на всю ширину.
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 6),
            child: KidsStepProgress(
              current: _index + 1,
              total: total,
              width: null,
              height: 14,
              segmented: false,
              showLabel: false,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KidsCard(
                    padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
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
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: Text(
                            'Вопрос ${_index + 1}',
                            style: kidsUiTextStyle(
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
                        state: _optionState(option),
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

  _QuizOptionState _optionState(String option) {
    if (!_answered) {
      return _QuizOptionState.idle;
    }
    if (option == _current.correctAnswer) {
      return _QuizOptionState.correct;
    }
    if (option == _selectedAnswer) {
      return _QuizOptionState.wrong;
    }
    return _QuizOptionState.muted;
  }
}

/// Бейдж попыток: заметный счётчик справа в шапке квиза.
class _QuizAttemptsBadge extends StatelessWidget {
  const _QuizAttemptsBadge({required this.lives});

  final int lives;

  @override
  Widget build(BuildContext context) {
    final depleted = lives <= 0;
    final face = depleted
        ? const Color(0xFFF0EBE3)
        : const Color(0xFFFFE8D6);
    final accent = depleted
        ? AppColors.textSecondary
        : const Color(0xFFE67E22);

    return Tooltip(
      message: 'Осталось попыток',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        padding: const EdgeInsets.fromLTRB(10, 7, 12, 7),
        decoration: BoxDecoration(
          color: face,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x332F4F3E),
              blurRadius: 0,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bolt_rounded, size: 18, color: accent),
            const SizedBox(width: 4),
            Text(
              '$lives',
              style: kidsUiTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _QuizOptionState { idle, correct, wrong, muted }

class _QuizOptionCard extends StatefulWidget {
  const _QuizOptionCard({
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final _QuizOptionState state;
  final VoidCallback? onTap;

  @override
  State<_QuizOptionCard> createState() => _QuizOptionCardState();
}

class _QuizOptionCardState extends State<_QuizOptionCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _shake;
  late final Animation<double> _bounce;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _shake = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -12), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -12, end: 12), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 12, end: -9), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -9, end: 7), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 7, end: 0), weight: 1),
    ]).animate(_controller);
    _bounce = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.12), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.12, end: 0.98), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 0.98, end: 1), weight: 35),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(covariant _QuizOptionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state == widget.state) {
      return;
    }
    if (widget.state == _QuizOptionState.correct ||
        widget.state == _QuizOptionState.wrong) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _borderColor => switch (widget.state) {
    _QuizOptionState.idle => AppColors.border,
    _QuizOptionState.correct => AppColors.success,
    _QuizOptionState.wrong => AppColors.error,
    _QuizOptionState.muted => AppColors.border.withValues(alpha: 0.5),
  };

  Color get _fillColor => switch (widget.state) {
    _QuizOptionState.idle => AppColors.surface,
    _QuizOptionState.correct => AppColors.success.withValues(alpha: 0.14),
    _QuizOptionState.wrong => AppColors.error.withValues(alpha: 0.12),
    _QuizOptionState.muted => AppColors.surface.withValues(alpha: 0.7),
  };

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final dx = widget.state == _QuizOptionState.wrong ? _shake.value : 0.0;
        final scale = widget.state == _QuizOptionState.correct
            ? _bounce.value
            : 1.0;
        return Transform.translate(
          offset: Offset(dx, 0),
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: Opacity(
        opacity: widget.state == _QuizOptionState.muted ? 0.55 : 1,
        child: KidsCard(
          onTap: widget.onTap,
          color: _fillColor,
          border: Border.all(
            color: _borderColor,
            width: widget.state == _QuizOptionState.correct ||
                    widget.state == _QuizOptionState.wrong
                ? 2.5
                : 1.5,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.label,
                  style: kidsUiTextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (widget.state == _QuizOptionState.correct)
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                  size: 22,
                ),
              if (widget.state == _QuizOptionState.wrong)
                const Icon(
                  Icons.cancel_rounded,
                  color: AppColors.error,
                  size: 22,
                ),
            ],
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

class _LessonCompletedDialogState extends State<_LessonCompletedDialog>
    with SingleTickerProviderStateMixin {
  ConfettiController? _confetti;
  late final AnimationController _mascotPop;
  late final Animation<double> _mascotScale;
  bool _showStars = false;

  @override
  void initState() {
    super.initState();
    if (widget.stars >= 3) {
      _confetti = ConfettiController(duration: const Duration(seconds: 2));
    }
    _mascotPop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
    _mascotScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.6, end: 1.12), weight: 60),
      TweenSequenceItem(tween: Tween(begin: 1.12, end: 1), weight: 40),
    ]).animate(CurvedAnimation(parent: _mascotPop, curve: Curves.easeOut));

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _confetti?.play();
      uiFeedbackOf(context)?.celebrate();
      await _mascotPop.forward();
      if (!mounted) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 180));
      if (!mounted) {
        return;
      }
      setState(() => _showStars = true);
    });
  }

  @override
  void dispose() {
    _confetti?.dispose();
    _mascotPop.dispose();
    super.dispose();
  }

  String get _starsLabel {
    return switch (widget.stars) {
      3 => 'Ты заработал 3 звезды',
      2 => 'Ты заработал 2 звезды',
      _ => 'Ты заработал 1 звезду',
    };
  }

  String get _mascotAsset => widget.stars >= 2
      ? 'assets/images/mascot/mascot_celebrate.png'
      : 'assets/images/mascot/mascot_happy.png';

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: KidsCard(
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(
                  scale: _mascotScale,
                  child: Image.asset(
                    _mascotAsset,
                    width: 140,
                    height: 140,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.celebration_rounded,
                      size: 72,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Урок пройден!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.literata(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _starsLabel,
                  textAlign: TextAlign.center,
                  style: kidsUiTextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.m),
                SizedBox(
                  height: 52,
                  child: _showStars
                      ? AnimatedProgressStars(
                          count: widget.stars,
                          size: 48,
                          staggerMs: 280,
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: AppSpacing.s),
                Text(
                  'Машаллах! Продолжай в том же духе',
                  textAlign: TextAlign.center,
                  style: kidsUiTextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                KidsButton(
                  label: 'Вернуться к урокам',
                  onPressed: widget.onDone,
                  height: 52,
                  fontSize: 16,
                ),
              ],
            ),
          ),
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
