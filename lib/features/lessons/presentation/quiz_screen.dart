import 'dart:async';
import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/audio/lesson_audio_cache.dart';
import '../../../core/feedback/audio_volume_binding.dart';
import '../../../core/feedback/ui_feedback.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../../../shared/widgets/lesson_text_scale.dart';
import '../../../shared/widgets/mascot_speech_bubble.dart';
import '../../../shared/widgets/presentation_scope.dart';
import '../../../shared/utils/child_age.dart';
import '../../../theme/kids_ui.dart';
import '../../achievements/presentation/new_badge_dialog.dart';
import '../../achievements/presentation/providers/badges.dart';
import '../../onboarding/data/child_learning_preferences.dart';
import '../../profiles/domain/child_presentation_mode.dart';
import '../../profiles/domain/models/child.dart';
import '../../profiles/presentation/providers/active_child_session.dart';
import '../../profiles/presentation/providers/children_list.dart';
import '../../profiles/presentation/providers/presentation_mode.dart';
import '../../progress/data/progress_repository.dart';
import '../../progress/presentation/providers/progress.dart';
import '../data/srs_queue_store.dart';
import '../domain/models/quiz_question.dart';
import '../domain/parent_share_card.dart';
import 'drag_match_quiz_widget.dart';
import 'modules_greeting.dart';
import 'parent_share_card.dart';
import 'providers/daily_goal.dart';
import 'quiz_result.dart';
/// Экран квиза после основного контента урока: один вопрос за раз.
class QuizScreen extends ConsumerStatefulWidget {
  /// Создаёт экран квиза для списка [questions].
  const QuizScreen({
    required this.questions,
    this.childId,
    this.title = 'Проверим знания',
    this.subtitle,
    super.key,
  });

  /// Вопросы квиза (непустой список).
  final List<QuizQuestion> questions;

  /// Профиль ребёнка: из него выводится [presentationModeProvider].
  final String? childId;

  /// Сюжетный заголовок для повторения знаний вне обычного урока.
  final String title;

  /// Необязательная короткая подводка под заголовком.
  final String? subtitle;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  static const int _maxAttempts = 3;
  static const Duration _correctNextDelay = Duration(milliseconds: 550);
  static const Duration _retryDelay = Duration(milliseconds: 1100);

  late final List<QuizQuestion> _questions;
  late List<String> _options;
  final AudioPlayer _questionAudioPlayer = AudioPlayer();
  int _index = 0;
  int _correctCount = 0;
  int _attemptsLeft = _maxAttempts;
  int _optionEpoch = 0;
  String? _selectedAnswer;
  bool _answered = false;
  bool _showNext = false;
  bool _revealCorrect = false;
  bool _lastWasCorrect = false;
  bool _isSpeaking = false;
  String? _loadedQuestionAudioUrl;
  MascotPose? _mascotPose;
  String? _mascotLine;
  Timer? _revealTimer;

  QuizQuestion get _current => _questions[_index];

  @override
  void initState() {
    super.initState();
    bindAudioPlayerVolume(ref, _questionAudioPlayer);
    _questions = List<QuizQuestion>.from(widget.questions)
      ..sort((a, b) => a.order.compareTo(b.order));
    _options = _current.isDragMatch
        ? const <String>[]
        : shuffledAnswersFor(_current);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _maybeAutoSpeak();
      }
    });
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    _questionAudioPlayer.dispose();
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
    _revealTimer?.cancel();

    if (isCorrect) {
      setState(() {
        _selectedAnswer = selectedAnswer;
        _answered = true;
        _lastWasCorrect = true;
        _revealCorrect = true;
        _correctCount++;
        _showNext = false;
        _mascotPose = MascotPose.happy;
        _mascotLine = MascotLines.correct;
      });
      _revealTimer = Timer(_correctNextDelay, () {
        if (!mounted) {
          return;
        }
        setState(() => _showNext = true);
      });
      return;
    }

    final remaining = _attemptsLeft > 0 ? _attemptsLeft - 1 : 0;
    final exhausted = remaining <= 0;

    setState(() {
      _selectedAnswer = selectedAnswer;
      _answered = true;
      _lastWasCorrect = false;
      _attemptsLeft = remaining;
      _revealCorrect = exhausted;
      _showNext = false;
      if (exhausted) {
        _mascotPose = null;
        _mascotLine = null;
      } else {
        _mascotPose = MascotPose.thinking;
        _mascotLine = MascotLines.tryAgain;
      }
    });

    if (exhausted) {
      _revealTimer = Timer(_correctNextDelay, () {
        if (!mounted) {
          return;
        }
        setState(() => _showNext = true);
      });
      return;
    }

    _revealTimer = Timer(_retryDelay, _retryCurrentQuestion);
  }

  void _retryCurrentQuestion() {
    if (!mounted) {
      return;
    }
    setState(() {
      _options = shuffledAnswersFor(_current);
      _selectedAnswer = null;
      _answered = false;
      _showNext = false;
      _revealCorrect = false;
      _lastWasCorrect = false;
      _mascotPose = null;
      _mascotLine = null;
      _optionEpoch++;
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

    unawaited(_questionAudioPlayer.stop());
    setState(() {
      _index++;
      _options = _current.isDragMatch
          ? const <String>[]
          : shuffledAnswersFor(_current);
      _selectedAnswer = null;
      _answered = false;
      _showNext = false;
      _revealCorrect = false;
      _lastWasCorrect = false;
      _mascotPose = null;
      _mascotLine = null;
      _optionEpoch++;
      _loadedQuestionAudioUrl = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _maybeAutoSpeak();
      }
    });
  }

  ChildPresentationMode _modeOf(WidgetRef ref) {
    final id = widget.childId ?? ref.watch(activeChildIdProvider);
    if (id == null) {
      return presentationModeFromAge(kChildAgeDefault);
    }
    return ref.watch(presentationModeProvider(id));
  }

  void _maybeAutoSpeak() {
    final id = widget.childId ?? ref.read(activeChildIdProvider);
    final mode = id == null
        ? presentationModeFromAge(kChildAgeDefault)
        : ref.read(presentationModeProvider(id));
    if (!PresentationDensity.of(mode).autoSpeakQuestion) {
      return;
    }
    _speakQuestion();
  }

  void _speakQuestion() {
    unawaited(_speakQuestionAsync());
  }

  /// Озвучка: `question_audio` с сервера, иначе короткий UI-клик (без TTS аятов).
  Future<void> _speakQuestionAsync() async {
    if (_isSpeaking) {
      return;
    }
    final audio = _current.questionAudio.trim();
    if (audio.isEmpty) {
      await ref.read(uiFeedbackProvider).questionPrompt();
      return;
    }

    setState(() => _isSpeaking = true);
    try {
      final url = LessonAudioCache.resolveUrl(audio);
      await _questionAudioPlayer.stop();
      if (_loadedQuestionAudioUrl != url) {
        final source = await ref
            .read(lessonAudioCacheProvider)
            .sourceFor(audio);
        await _questionAudioPlayer.setAudioSource(source);
        _loadedQuestionAudioUrl = url;
      } else {
        await _questionAudioPlayer.seek(Duration.zero);
      }
      await _questionAudioPlayer.play();
    } on Exception {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось воспроизвести аудио')),
      );
      await ref.read(uiFeedbackProvider).questionPrompt();
    } finally {
      if (mounted) {
        setState(() => _isSpeaking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = _questions.length;
    final isLast = _index >= total - 1;
    final mode = _modeOf(ref);
    final density = PresentationDensity.of(mode);

    return PresentationScope(
      mode: mode,
      child: LessonTextScale(
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              LessonTopBar(
                title: widget.title,
                subtitle: widget.subtitle ??
                    (density.showQuizAuxiliaryText
                        ? 'Страница ${_index + 1} из $total'
                        : null),
                trailing: _QuizAttemptsBadge(
                  attemptsLeft: _attemptsLeft,
                  maxAttempts: _maxAttempts,
                ),
              ),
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
                            if (density.showQuizAuxiliaryText) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.starBadge,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.card,
                                  ),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.5,
                                  ),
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
                            ],
                            Text(
                              _current.questionText,
                              style: TextStyle(
                                fontFamily: 'Literata',
                                fontSize: density.quizQuestionFontSize,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                                height: 1.35,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (mode.isJunior) ...[
                              const SizedBox(height: 18),
                              KidsButton.soft(
                                key: const ValueKey('quiz_listen_question'),
                                label: 'Послушать вопрос',
                                icon: Icons.volume_up_rounded,
                                onPressed: _speakQuestion,
                                height: 48,
                                fontSize: 15,
                                expand: true,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (_mascotPose != null && _mascotLine != null) ...[
                        MascotSpeechBubble(
                          pose: _mascotPose!,
                          text: _mascotLine!,
                          mascotSize: 64,
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (_current.isDragMatch)
                        DragMatchQuizWidget(
                          key: ValueKey(_current.id),
                          pairs: _current.matchPairs,
                          onCompleted: _onDragMatchCompleted,
                        )
                      else
                        for (var i = 0; i < _options.length; i++) ...[
                          _QuizOptionCard(
                            key: ValueKey('${_current.id}-$i-$_optionEpoch'),
                            label: _options[i],
                            state: _optionState(_options[i]),
                            fontSize: density.quizOptionFontSize,
                            verticalPadding: density.quizOptionVerticalPadding,
                            bouncePeak: density.quizCorrectBounce,
                            onTap: _answered
                                ? null
                                : () => _selectAnswer(_options[i]),
                          ),
                          SizedBox(height: mode.isJunior ? 14 : 10),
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
        ),
      ),
    );
  }

  _QuizOptionState _optionState(String option) {
    if (!_answered) {
      return _QuizOptionState.idle;
    }
    if (option == _selectedAnswer && !_lastWasCorrect) {
      return _QuizOptionState.wrong;
    }
    if (_revealCorrect && option == _current.correctAnswer) {
      return _QuizOptionState.correct;
    }
    if (_lastWasCorrect || _revealCorrect) {
      return _QuizOptionState.muted;
    }
    return _QuizOptionState.idle;
  }
}

/// Мягкий счётчик попыток: листья вместо bolt/«жизней».
class _QuizAttemptsBadge extends StatelessWidget {
  const _QuizAttemptsBadge({
    required this.attemptsLeft,
    required this.maxAttempts,
  });

  final int attemptsLeft;
  final int maxAttempts;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Осталось попыток',
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
        decoration: BoxDecoration(
          color: AppColors.softChip,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < maxAttempts; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Icon(
                Icons.spa_rounded,
                size: 16,
                color: i < attemptsLeft ? AppColors.success : AppColors.border,
              ),
            ],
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
    this.fontSize = 17,
    this.verticalPadding = 18,
    this.bouncePeak = 1.06,
    super.key,
  });

  final String label;
  final _QuizOptionState state;
  final VoidCallback? onTap;
  final double fontSize;
  final double verticalPadding;
  final double bouncePeak;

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
      duration: const Duration(milliseconds: 420),
    );
    // Спокойный shake ±5px (не arcade ±12).
    _shake = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -5), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -5, end: 5), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 5, end: -4), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -4, end: 3), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 3, end: 0), weight: 1),
    ]).animate(_controller);
    _bounce = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1, end: widget.bouncePeak),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(begin: widget.bouncePeak, end: 0.99),
        weight: 25,
      ),
      TweenSequenceItem(tween: Tween(begin: 0.99, end: 1), weight: 35),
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
            width:
                widget.state == _QuizOptionState.correct ||
                    widget.state == _QuizOptionState.wrong
                ? 2.5
                : 1.5,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: widget.verticalPadding,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.label,
                  style: kidsUiTextStyle(
                    fontSize: widget.fontSize,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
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
/// сохраняет прогресс и диалог результата.
///
/// Без playable-квиза нельзя получить 3★: максимум 1★, даже если
/// [hadMicroAction] = true. Без квиза и без микро-действия — тоже 1★.
///
/// Возвращает `false`, если пользователь вышел из квиза без завершения.
Future<bool> completeLessonWithOptionalQuiz({
  required BuildContext context,
  required WidgetRef ref,
  required String childId,
  required String lessonId,
  required List<QuizQuestion> questions,
  bool hadMicroAction = false,
  String? moduleId,
  String? lessonTitle,
}) async {
  // Без квиза — не больше 1★ (пролистывание больше не даёт 3★).
  var stars = 1;

  final goalBefore = ref.read(dailyGoalProvider(childId));
  final prefs = ref.read(childLearningPreferencesProvider);

  final playable = questions.where((q) => q.isPlayable).toList();
  if (playable.isNotEmpty) {
    // TODO(engagement): квиз открывается через Navigator.push, не go_router.
    // Перевод на маршрут не обязателен для удержания и может задеть completion-flow.
    final result = await Navigator.of(context).push<QuizResult>(
      MaterialPageRoute(
        builder: (_) => QuizScreen(questions: playable, childId: childId),
      ),
    );
    if (result == null) {
      return false;
    }
    stars = result.stars;
  } else if (!hadMicroAction) {
    // Нет квиза и нет микро-действия — всё равно не 3★.
    stars = 1;
  }

  final saveResult = await ref
      .read(progressRepositoryProvider)
      .saveProgress(childId: childId, lessonId: lessonId, stars: stars);
  ref.invalidate(progressProvider(childId));
  ref.invalidate(childrenListProvider);
  if (saveResult.newlyAwardedBadges.isNotEmpty) {
    ref.invalidate(badgesProvider(childId));
  }

  final resolvedModuleId = moduleId ?? saveResult.progress.lesson.moduleId;
  final resolvedTitle =
      (lessonTitle != null && lessonTitle.isNotEmpty)
      ? lessonTitle
      : saveResult.progress.lesson.title;
  if (resolvedModuleId.isNotEmpty) {
    await ref
        .read(srsQueueStoreProvider)
        .enqueueAfterLesson(
          childId: childId,
          lessonId: lessonId,
          moduleId: resolvedModuleId,
          title: resolvedTitle,
          stars: stars,
        );
    ref.invalidate(dueSrsCardProvider(childId));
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

  final goalJustCompleted = doesLessonCompleteDailyGoal(
    goalBefore: goalBefore,
    completedModuleId: resolvedModuleId,
  );
  final alreadyShown = await prefs.wasParentShareCardShownToday(childId);
  if (shouldShowParentShareCard(
    goalJustCompleted: goalJustCompleted,
    alreadyShownToday: alreadyShown,
  )) {
    if (!context.mounted) {
      return true;
    }
    final child = _childFromList(
      ref.read(childrenListProvider).valueOrNull,
      childId,
    );
    final moduleLabel = modulesGoalTitle(resolvedModuleId);
    final achievedTitle = resolvedTitle.isNotEmpty
        ? resolvedTitle
        : (moduleLabel.isNotEmpty ? moduleLabel : 'глава');
    await prefs.markParentShareCardShown(childId);
    if (!context.mounted) {
      return true;
    }
    await showParentShareCard(
      context: context,
      childName: child?.name,
      achievedTitle: achievedTitle,
      currentStreak: child?.currentStreak ?? 0,
    );
  }

  if (context.mounted) {
    context.pop();
  }
  return true;
}

Child? _childFromList(List<Child>? children, String childId) {
  if (children == null) {
    return null;
  }
  for (final item in children) {
    if (item.id == childId) {
      return item;
    }
  }
  return null;
}

/// Диалог «Страница открыта!» со звёздами и мягкой sunlight-пылью при 3★.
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
      duration: const Duration(milliseconds: 520),
    );
    _mascotScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.6, end: 1.08), weight: 60),
      TweenSequenceItem(tween: Tween(begin: 1.08, end: 1), weight: 40),
    ]).animate(CurvedAnimation(parent: _mascotPop, curve: Curves.easeOut));

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _confetti?.play();
      uiFeedbackOf(context)?.celebrate();
      await _mascotPop.forward();
      if (!mounted) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 160));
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
      3 => 'На странице засияли 3 звезды',
      2 => 'На странице засияли 2 звезды',
      _ => 'На странице засияла 1 звезда',
    };
  }

  Widget get _mascot {
    if (widget.stars >= 2) {
      return MascotSpeechBubble(
        pose: MascotPose.celebrate,
        text: MascotLines.lessonCelebrate,
        mascotSize: 100,
      );
    }
    return Image.asset(
      MascotAssets.happy,
      width: 140,
      height: 140,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Icon(
        Icons.auto_stories_rounded,
        size: 72,
        color: AppColors.secondary,
      ),
    );
  }

  String get _encourageLabel => widget.stars >= 2
      ? 'Продолжай открывать книгу'
      : 'МашAллах! Продолжай открывать книгу';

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
                ScaleTransition(scale: _mascotScale, child: _mascot),
                const SizedBox(height: 12),
                Text(
                  'Страница открыта!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Literata',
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
                  _encourageLabel,
                  textAlign: TextAlign.center,
                  style: kidsUiTextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                KidsButton(
                  label: 'К главам',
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
              colors: [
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
