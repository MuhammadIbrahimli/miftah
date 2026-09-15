import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:real_page_flip/real_page_flip.dart';

import '../../../core/audio/lesson_audio_cache.dart';
import '../../../core/feedback/audio_volume_binding.dart';
import '../../../core/feedback/ui_feedback.dart';
import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/lesson_text_scale.dart';
import '../../../shared/widgets/mascot_speech_bubble.dart';
import '../../../shared/widgets/skeletons/lesson_content_skeleton.dart';
import '../../../theme/kids_ui.dart';
import '../data/chapter_progress_store.dart';
import '../domain/models/lesson.dart';
import '../domain/models/quiz_question.dart';
import '../domain/models/story_chapter.dart';
import 'providers/lesson_detail.dart';
import 'quiz_screen.dart';
import 'widgets/story_book/story_book_page.dart';

/// Soft Storybook: урок истории как перелистываемые страницы книги.
class StoryLessonScreen extends ConsumerStatefulWidget {
  /// Создаёт экран книжки для урока [lessonId].
  const StoryLessonScreen({
    required this.childId,
    required this.lessonId,
    super.key,
  });

  /// Идентификатор профиля ребёнка.
  final String childId;

  /// Идентификатор урока.
  final String lessonId;

  @override
  ConsumerState<StoryLessonScreen> createState() => _StoryLessonScreenState();
}

class _StoryLessonScreenState extends ConsumerState<StoryLessonScreen> {
  final PageFlipController _flipController = PageFlipController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final ValueNotifier<bool> _isPlaying = ValueNotifier<bool>(false);
  int _currentIndex = 0;
  bool _isSaving = false;
  String? _loadedAudioUrl;
  final Set<String> _engagedChapterIds = {};
  final Set<String> _audioStartedChapterIds = {};
  bool _lastChapterMicroDone = false;
  bool _showSwipeHint = true;
  Timer? _swipeHintTimer;
  Completer<void>? _pageTurnCompleter;
  int? _indexAtFlipStart;
  bool _engageHintVisible = false;
  bool _revertingIllegalForward = false;

  /// После озвучки главы — перейти на следующую и продолжить.
  bool _autoNarration = false;

  /// Страница переключается программно (не свайп) — не сбрасывать озвучку.
  bool _autoAdvancing = false;
  bool _handlingAudioComplete = false;
  StreamSubscription<PlayerState>? _playerStateSub;

  static const Duration _flipDuration = Duration(milliseconds: 480);

  @override
  void initState() {
    super.initState();
    bindAudioPlayerVolume(ref, _audioPlayer);
    _playerStateSub = _audioPlayer.playerStateStream.listen((state) {
      final playing =
          state.playing &&
          state.processingState != ProcessingState.completed &&
          state.processingState != ProcessingState.idle;
      if (playing != _isPlaying.value) {
        _isPlaying.value = playing;
        _flipController.markCurrentPageDirty(prewarm: false);
      }
      if (state.processingState == ProcessingState.completed &&
          !state.playing) {
        _markCurrentChapterEngaged();
        if (_autoNarration) {
          unawaited(_onChapterAudioCompleted());
        }
      }
    });
    _swipeHintTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _showSwipeHint) {
        setState(() => _showSwipeHint = false);
      }
    });
  }

  /// Глава «пройдена»: дослушал озвучку или дочитал текст до конца.
  void _markChapterEngaged(String chapterId) {
    if (_engagedChapterIds.contains(chapterId)) {
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() => _engagedChapterIds.add(chapterId));
  }

  void _markCurrentChapterEngaged() {
    final lesson = ref.read(lessonDetailProvider(widget.lessonId)).valueOrNull;
    if (lesson == null) {
      return;
    }
    final chapters = _sortedChapters(lesson);
    if (_currentIndex < 0 || _currentIndex >= chapters.length) {
      return;
    }
    _markChapterEngaged(chapters[_currentIndex].id);
  }

  @override
  void dispose() {
    _swipeHintTimer?.cancel();
    _pageTurnCompleter = null;
    _playerStateSub?.cancel();
    _isPlaying.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _stopAudio() async {
    try {
      await _audioPlayer.stop();
    } on Object {
      // ignore
    }
    _loadedAudioUrl = null;
    _autoNarration = false;
    if (_isPlaying.value) {
      _isPlaying.value = false;
    }
  }

  Future<void> _playChapterAudio(
    String audioFile, {
    bool withAutoAdvance = false,
  }) async {
    if (audioFile.isEmpty) {
      return;
    }
    try {
      final url = LessonAudioCache.resolveUrl(audioFile);
      if (_loadedAudioUrl != url) {
        final source = await ref
            .read(lessonAudioCacheProvider)
            .sourceFor(audioFile);
        await _audioPlayer.setAudioSource(source);
        _loadedAudioUrl = url;
      }
      _autoNarration = withAutoAdvance;
      await _audioPlayer.play();
    } on Exception {
      _autoNarration = false;
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось воспроизвести аудио')),
      );
    }
  }

  Future<void> _toggleAudio(String chapterId, String audioFile) async {
    if (audioFile.isEmpty) {
      return;
    }
    try {
      if (_isPlaying.value) {
        _autoNarration = false;
        await _audioPlayer.pause();
        _flipController.markCurrentPageDirty(prewarm: false);
        return;
      }
      if (!_audioStartedChapterIds.contains(chapterId)) {
        setState(() => _audioStartedChapterIds.add(chapterId));
      }
      await _playChapterAudio(audioFile, withAutoAdvance: true);
      _flipController.markCurrentPageDirty(prewarm: false);
    } on Exception {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось воспроизвести аудио')),
      );
    }
  }

  Future<void> _dismissAudio(String chapterId) async {
    await _stopAudio();
    if (!mounted) {
      return;
    }
    setState(() => _audioStartedChapterIds.remove(chapterId));
    _flipController.markCurrentPageDirty(prewarm: false);
  }

  List<StoryChapter> _sortedChapters(Lesson lesson) {
    final chapters = [...?lesson.content.storyChapters];
    chapters.sort((a, b) => a.order.compareTo(b.order));
    return chapters;
  }

  Future<void> _animateToPage(int index) async {
    if (!_flipController.isAttached) {
      return;
    }
    final completer = Completer<void>();
    _pageTurnCompleter = completer;
    _autoAdvancing = true;
    await _flipController.goToPage(index);
    // goToPage без жестовой анимации, но onPageChanged всё равно приходит.
    // Для визуального page-curl используем nextPage/previousPage.
    if (!completer.isCompleted) {
      completer.complete();
    }
    _pageTurnCompleter = null;
  }

  Future<void> _flipNextAnimated() async {
    if (!_flipController.isAttached) {
      return;
    }
    final completer = Completer<void>();
    _pageTurnCompleter = completer;
    _autoAdvancing = true;
    _flipController.nextPage();
    try {
      await completer.future.timeout(
        _flipDuration + const Duration(milliseconds: 400),
      );
    } on TimeoutException {
      // Страница могла уже смениться; продолжаем с текущим индексом.
    } finally {
      _pageTurnCompleter = null;
    }
  }

  Future<void> _onChapterAudioCompleted() async {
    if (!mounted || !_autoNarration || _handlingAudioComplete) {
      return;
    }
    _handlingAudioComplete = true;
    try {
      final lessonAsync = ref.read(lessonDetailProvider(widget.lessonId));
      final lesson = lessonAsync.valueOrNull;
      if (lesson == null) {
        return;
      }
      final chapters = _sortedChapters(lesson);
      if (chapters.isEmpty) {
        return;
      }

      final idx = _currentIndex;
      unawaited(_safeMarkRead(chapters[idx].id));
      _markChapterEngaged(chapters[idx].id);

      if (idx >= chapters.length - 1) {
        _autoNarration = false;
        return;
      }

      await _flipNextAnimated();
      if (!mounted) {
        return;
      }

      final nextChapter = chapters[_currentIndex];
      if (nextChapter.audioFile.isNotEmpty) {
        setState(() => _audioStartedChapterIds.add(nextChapter.id));
        await _playChapterAudio(nextChapter.audioFile, withAutoAdvance: true);
      } else {
        _autoNarration = false;
      }
    } finally {
      _handlingAudioComplete = false;
    }
  }

  Future<void> _safeMarkRead(String chapterId) async {
    try {
      await ref
          .read(chapterProgressStoreProvider)
          .markRead(
            childId: widget.childId,
            lessonId: widget.lessonId,
            chapterId: chapterId,
          );
      ref.invalidate(
        readChaptersProvider((
          childId: widget.childId,
          lessonId: widget.lessonId,
        )),
      );
    } on Object {
      // Прогресс глав не должен блокировать навигацию.
    }
  }

  void _onPageChanged(int index, List<StoryChapter> chapters) {
    final previous = _currentIndex;

    // Запрет вперёд без engagement; назад всегда можно.
    if (!_revertingIllegalForward &&
        !_autoAdvancing &&
        index > previous &&
        previous >= 0 &&
        previous < chapters.length &&
        !_engagedChapterIds.contains(chapters[previous].id)) {
      _revertingIllegalForward = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          await _flipController.goToPage(previous);
          if (mounted) {
            _showEngageHint(chapters[previous]);
          }
        } finally {
          _revertingIllegalForward = false;
        }
      });
      return;
    }

    if (index == previous) {
      final pending = _pageTurnCompleter;
      if (pending != null && !pending.isCompleted) {
        pending.complete();
      }
      return;
    }

    setState(() {
      _currentIndex = index;
      if (_showSwipeHint) {
        _showSwipeHint = false;
        _swipeHintTimer?.cancel();
      }
    });
    final pending = _pageTurnCompleter;
    if (pending != null && !pending.isCompleted) {
      pending.complete();
    }
    if (!_autoAdvancing) {
      _autoNarration = false;
      unawaited(_stopAudio());
      // Сбрасываем «запущенный» плеер при уходе со страницы.
      if (previous >= 0 && previous < chapters.length) {
        _audioStartedChapterIds.remove(chapters[previous].id);
      }
    }
    _autoAdvancing = false;
    if (previous != index && previous >= 0 && previous < chapters.length) {
      unawaited(_safeMarkRead(chapters[previous].id));
      ref.read(uiFeedbackProvider).storyChapterChanged();
    }
  }

  Future<void> _showEngageHint(StoryChapter chapter) async {
    if (!mounted || _engageHintVisible) {
      return;
    }
    _engageHintVisible = true;
    final text = chapter.audioFile.isNotEmpty
        ? MascotLines.finishReadingOrListen
        : MascotLines.finishReading;
    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 28),
            child: KidsCard(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MascotSpeechBubble(
                    pose: MascotPose.thinking,
                    text: text,
                    mascotSize: 88,
                  ),
                  const SizedBox(height: AppSpacing.l),
                  KidsButton(
                    label: 'Хорошо!',
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    height: 52,
                    fontSize: 16,
                  ),
                ],
              ),
            ),
          );
        },
      );
    } finally {
      _engageHintVisible = false;
    }
  }

  Future<void> _showMicroQuizHint() async {
    if (!mounted || _engageHintVisible) {
      return;
    }
    _engageHintVisible = true;
    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 28),
            child: KidsCard(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const MascotSpeechBubble(
                    pose: MascotPose.thinking,
                    text: MascotLines.answerPageQuestion,
                    mascotSize: 88,
                  ),
                  const SizedBox(height: AppSpacing.l),
                  KidsButton(
                    label: 'Хорошо!',
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    height: 52,
                    fontSize: 16,
                  ),
                ],
              ),
            ),
          );
        },
      );
    } finally {
      _engageHintVisible = false;
    }
  }

  Future<void> _tryAdvance(Lesson lesson, List<StoryChapter> chapters) async {
    if (chapters.isEmpty || _currentIndex >= chapters.length) {
      return;
    }
    final chapter = chapters[_currentIndex];
    if (!_engagedChapterIds.contains(chapter.id)) {
      if (!mounted) {
        return;
      }
      _showEngageHint(chapter);
      return;
    }

    final isLast = _currentIndex >= chapters.length - 1;
    if (isLast) {
      final micro = _firstPlayableQuiz(lesson);
      if (micro != null && !_lastChapterMicroDone) {
        if (!mounted) {
          return;
        }
        unawaited(_showMicroQuizHint());
        return;
      }
      unawaited(_safeMarkRead(chapter.id));
      await _completeLesson(lesson);
      return;
    }
    unawaited(_safeMarkRead(chapter.id));
    await _flipNextAnimated();
  }

  QuizQuestion? _firstPlayableQuiz(Lesson lesson) {
    final questions = lesson.content.quizQuestions ?? const <QuizQuestion>[];
    for (final q in questions) {
      if (q.isPlayable && !q.isDragMatch) {
        return q;
      }
    }
    return null;
  }

  Future<void> _completeLesson(Lesson lesson) async {
    if (_isSaving) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      await _stopAudio();
      if (!mounted) {
        return;
      }
      final questions = lesson.content.quizQuestions ?? const <QuizQuestion>[];
      final micro = _firstPlayableQuiz(lesson);
      final endQuestions = micro != null && _lastChapterMicroDone
          ? questions.where((q) => q.id != micro.id).toList()
          : questions;
      final hadAction = _engagedChapterIds.isNotEmpty || _lastChapterMicroDone;
      await completeLessonWithOptionalQuiz(
        context: context,
        ref: ref,
        childId: widget.childId,
        lessonId: widget.lessonId,
        questions: endQuestions,
        hadMicroAction: hadAction,
        moduleId: lesson.moduleId,
        lessonTitle: lesson.title,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(ErrorMessageMapper.map(error))));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  PageFlipConfig _flipConfig({required bool canAdvanceForward}) {
    return PageFlipConfig(
      duration: _flipDuration,
      // Свайп всегда включён: назад свободен, вперёд режется cutoff / revert.
      enableSwipe: true,
      // Звук rustle выключен — не перекрывает озвучку истории.
      enableSound: false,
      enableHaptics: true,
      skipTapAnimation: false,
      backgroundColor: AppColors.background,
      thinPaperStrength: 0.12,
      singlePageBackContentOpacity: 0.28,
      performanceProfile: DevicePerformanceProfile.medium,
      snapshotRefreshPolicy: PageFlipSnapshotRefreshPolicy.whenDirty,
      // 1.0 = вперёд не коммитится, пока страница не «пройдена».
      cutoffForward: canAdvanceForward ? 0.32 : 1.0,
      cutoffPrevious: 0.28,
      sensitivity: 0.55,
      edgeTapWidthRatio: 0.1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lessonAsync = ref.watch(lessonDetailProvider(widget.lessonId));

    return LessonTextScale(
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: lessonAsync.when(
          loading: () => const LessonContentSkeleton(),
          error: (error, _) => ErrorView(
            message: ErrorMessageMapper.map(error),
            onRetry: () => ref
                .read(lessonDetailProvider(widget.lessonId).notifier)
                .refresh(),
          ),
          data: (lesson) {
            final chapters = _sortedChapters(lesson);

            if (chapters.isEmpty) {
              return SafeArea(
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: KidsIconButton(
                          icon: Icons.chevron_left_rounded,
                          onPressed: () => context.pop(),
                          size: 42,
                          iconSize: 28,
                          iconColor: AppColors.primary,
                          borderColor: AppColors.border,
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Center(child: Text('В этом уроке пока нет глав')),
                    ),
                  ],
                ),
              );
            }

            final microQuiz = _firstPlayableQuiz(lesson);
            final current = chapters[_currentIndex];
            final canAdvanceCurrent = _engagedChapterIds.contains(current.id);
            final isLast = _currentIndex >= chapters.length - 1;
            final canComplete =
                isLast &&
                canAdvanceCurrent &&
                (microQuiz == null || _lastChapterMicroDone);

            return SafeArea(
              child: Column(
                children: [
                  _BookTopBar(
                    title: lesson.title,
                    currentIndex: _currentIndex,
                    chapterCount: chapters.length,
                    onBack: () => context.pop(),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                      child: Stack(
                        children: [
                          PageFlipWidget(
                            controller: _flipController,
                            itemCount: chapters.length,
                            initialIndex: _currentIndex.clamp(
                              0,
                              chapters.length - 1,
                            ),
                            contentRevision: Object.hash(
                              Object.hashAll(_audioStartedChapterIds),
                              _lastChapterMicroDone,
                              Object.hashAll(_engagedChapterIds),
                            ),
                            config: _flipConfig(
                              canAdvanceForward: canAdvanceCurrent,
                            ),
                            onFlipStart: () {
                              _indexAtFlipStart = _currentIndex;
                            },
                            onFlipEnd: () {
                              final start = _indexAtFlipStart;
                              _indexAtFlipStart = null;
                              if (!mounted ||
                                  _autoAdvancing ||
                                  _revertingIllegalForward ||
                                  start == null) {
                                return;
                              }
                              // Жест вперёд отменён (страница ещё не дочитана).
                              if (_currentIndex == start &&
                                  start < chapters.length &&
                                  !_engagedChapterIds.contains(
                                    chapters[start].id,
                                  )) {
                                unawaited(_showEngageHint(chapters[start]));
                              }
                            },
                            onPageChanged: (i) => _onPageChanged(i, chapters),
                            itemBuilder: (context, index) {
                              final chapter = chapters[index];
                              final pageData = storyBookPageFromChapter(
                                id: chapter.id,
                                title: chapter.title,
                                blocks: chapter.blocks,
                                audioFile: chapter.audioFile,
                              );
                              final pageIsLast = index >= chapters.length - 1;

                              return StoryBookPage(
                                data: pageData,
                                mediaUrl: LessonAudioCache.resolveUrl,
                                isPlaying: _isPlaying,
                                audioStarted: _audioStartedChapterIds.contains(
                                  chapter.id,
                                ),
                                audioPlayer: _audioPlayer,
                                onFullyRead: () =>
                                    _markChapterEngaged(chapter.id),
                                onToggleAudio: chapter.audioFile.isEmpty
                                    ? null
                                    : () => _toggleAudio(
                                        chapter.id,
                                        chapter.audioFile,
                                      ),
                                onDismissAudio: chapter.audioFile.isEmpty
                                    ? null
                                    : () =>
                                          unawaited(_dismissAudio(chapter.id)),
                                microQuiz:
                                    pageIsLast &&
                                        microQuiz != null &&
                                        !_lastChapterMicroDone
                                    ? microQuiz
                                    : null,
                                onMicroActionCompleted:
                                    pageIsLast && microQuiz != null
                                    ? () {
                                        setState(
                                          () => _lastChapterMicroDone = true,
                                        );
                                        _flipController.markCurrentPageDirty(
                                          prewarm: false,
                                        );
                                      }
                                    : null,
                              );
                            },
                          ),
                          if (_showSwipeHint && chapters.length > 1)
                            const Positioned(
                              left: 0,
                              right: 0,
                              bottom: 8,
                              child: _SwipeHint(),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        KidsPageDots(
                          count: chapters.length,
                          currentIndex: _currentIndex,
                          onDotTap: (i) {
                            if (i == _currentIndex) {
                              return;
                            }
                            if (i > _currentIndex && !canAdvanceCurrent) {
                              unawaited(_showEngageHint(current));
                              return;
                            }
                            unawaited(() async {
                              _autoAdvancing = false;
                              if ((i - _currentIndex).abs() == 1) {
                                if (i > _currentIndex) {
                                  await _flipNextAnimated();
                                } else {
                                  final completer = Completer<void>();
                                  _pageTurnCompleter = completer;
                                  _flipController.previousPage();
                                  try {
                                    await completer.future.timeout(
                                      _flipDuration +
                                          const Duration(milliseconds: 400),
                                    );
                                  } on TimeoutException {
                                    // ignore
                                  } finally {
                                    _pageTurnCompleter = null;
                                  }
                                }
                              } else {
                                await _animateToPage(i);
                              }
                            }());
                          },
                        ),
                        if (canComplete) ...[
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: _isSaving
                                ? null
                                : () => _tryAdvance(lesson, chapters),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                            ),
                            child: _isSaving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    'Завершить историю',
                                    style: TextStyle(
                                      fontFamily: 'Fredoka',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Компактная шапка: назад, название, индикатор «N/M».
class _BookTopBar extends StatelessWidget {
  const _BookTopBar({
    required this.title,
    required this.currentIndex,
    required this.chapterCount,
    required this.onBack,
  });

  final String title;
  final int currentIndex;
  final int chapterCount;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
      child: Row(
        children: [
          KidsIconButton(
            icon: Icons.chevron_left_rounded,
            onPressed: onBack,
            size: 40,
            iconSize: 26,
            iconColor: AppColors.primary,
            borderColor: AppColors.border,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Literata',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${currentIndex + 1}/$chapterCount',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Разовая подсказка свайпа.
class _SwipeHint extends StatelessWidget {
  const _SwipeHint();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              'Смахни, чтобы продолжить →',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
