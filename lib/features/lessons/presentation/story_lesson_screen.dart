import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/config/env.dart';
import '../../../core/feedback/audio_volume_binding.dart';
import '../../../core/feedback/story_narration_preferences.dart';
import '../../../core/feedback/ui_feedback.dart';
import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/geometric_ornament.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../../../shared/widgets/optimized_network_image.dart';
import '../../../shared/widgets/skeletons/lesson_content_skeleton.dart';
import '../../../theme/kids_ui.dart';
import '../data/chapter_progress_store.dart';
import '../domain/models/lesson.dart';
import '../domain/models/quiz_question.dart';
import '../domain/models/story_block.dart';
import '../domain/models/story_chapter.dart';
import 'providers/lesson_detail.dart';
import 'quiz_screen.dart';

/// Акценты Picture Book историй — Sky Blue.
abstract final class _StoryColors {
  static const Color accent = Color(0xFF1A4080);
  static const Color accentSoft = Color(0xFF7BA3D4);
  static const Color accentBorder = Color(0xFFB0C4E8);
  static const Color panel = Color(0xFFFBF8F3);
  static const Color skyTop = Color(0xFF1A4080);
  static const Color skyBottom = Color(0xFFA8C4E8);
}

/// Разбирает блоки главы: первый image → hero, остальное → панель.
({String? heroImage, List<StoryBlock> panelBlocks}) _splitChapterBlocks(
  StoryChapter chapter,
) {
  final blocks = [...chapter.blocks]
    ..sort((a, b) => a.order.compareTo(b.order));
  String? heroImage;
  final panel = <StoryBlock>[];
  for (final block in blocks) {
    if (block.blockType == StoryBlockType.image &&
        heroImage == null &&
        block.imageRef.isNotEmpty) {
      heroImage = block.imageRef;
      continue;
    }
    panel.add(block);
  }
  return (heroImage: heroImage, panelBlocks: panel);
}

/// Picture Book: урок истории как перелистываемые страницы-главы.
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
  final PageController _pageController = PageController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final ValueNotifier<bool> _isPlaying = ValueNotifier<bool>(false);
  final ValueNotifier<double> _panelFraction = ValueNotifier<double>(0.46);
  int _currentIndex = 0;
  bool _isSaving = false;
  String? _loadedAudioUrl;

  /// После озвучки главы — перейти на следующую и продолжить.
  bool _autoNarration = false;

  /// Страница переключается программно (не свайп) — не сбрасывать озвучку.
  bool _autoAdvancing = false;
  bool _handlingAudioComplete = false;
  StreamSubscription<PlayerState>? _playerStateSub;

  static const double _minPanelFraction = 0.34;
  static const double _maxPanelFraction = 0.88;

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
      }
      if (state.processingState == ProcessingState.completed &&
          _autoNarration &&
          !state.playing) {
        unawaited(_onChapterAudioCompleted());
      }
    });
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    _isPlaying.dispose();
    _panelFraction.dispose();
    _pageController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  String _mediaUrl(String ref) {
    if (ref.startsWith('http://') || ref.startsWith('https://')) {
      return ref;
    }
    final path = ref.startsWith('/') ? ref.substring(1) : ref;
    return '${Env.mediaBaseUrl}/$path';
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
      final url = _mediaUrl(audioFile);
      if (_loadedAudioUrl != url) {
        await _audioPlayer.setUrl(url);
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

  Future<void> _toggleAudio(String audioFile) async {
    if (audioFile.isEmpty) {
      return;
    }
    try {
      if (_isPlaying.value) {
        _autoNarration = false;
        await _audioPlayer.pause();
        return;
      }
      await _playChapterAudio(audioFile, withAutoAdvance: true);
    } on Exception {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось воспроизвести аудио')),
      );
    }
  }

  List<StoryChapter> _sortedChapters(Lesson lesson) {
    final chapters = [...?lesson.content.storyChapters];
    chapters.sort((a, b) => a.order.compareTo(b.order));
    return chapters;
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

      if (idx >= chapters.length - 1) {
        _autoNarration = false;
        return;
      }

      _autoAdvancing = true;
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
      if (!mounted) {
        return;
      }

      final nextChapter = chapters[_currentIndex];
      if (nextChapter.audioFile.isNotEmpty) {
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
    setState(() => _currentIndex = index);
    if (!_autoAdvancing) {
      _autoNarration = false;
      unawaited(_stopAudio());
    }
    _autoAdvancing = false;
    if (previous != index && previous >= 0 && previous < chapters.length) {
      unawaited(_safeMarkRead(chapters[previous].id));
      ref.read(uiFeedbackProvider).storyChapterChanged();
    }
  }

  Future<void> _goNext(Lesson lesson, List<StoryChapter> chapters) async {
    if (_currentIndex >= chapters.length - 1) {
      unawaited(_safeMarkRead(chapters[_currentIndex].id));
      await _completeLesson(lesson);
      return;
    }
    unawaited(_safeMarkRead(chapters[_currentIndex].id));
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _goPrev() async {
    if (_currentIndex <= 0) {
      return;
    }
    await _pageController.previousPage(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  void _onPanelDrag(double deltaDy, double screenHeight) {
    // Тянем вверх → панель больше (delta отрицательный в Flutter вверх?).
    // onVerticalDragUpdate: dy > 0 = палец вниз = панель меньше.
    _panelFraction.value = (_panelFraction.value - deltaDy / screenHeight)
        .clamp(_minPanelFraction, _maxPanelFraction);
  }

  /// Скрывает плеер озвучки и останавливает воспроизведение.
  Future<void> _hideNarration() async {
    await _stopAudio();
    if (!mounted) {
      return;
    }
    await ref.read(storyNarrationVisibleProvider.notifier).setVisible(false);
  }

  /// Показывает плеер озвучки.
  Future<void> _showNarration() async {
    await ref.read(storyNarrationVisibleProvider.notifier).setVisible(true);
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
      await completeLessonWithOptionalQuiz(
        context: context,
        ref: ref,
        childId: widget.childId,
        lessonId: widget.lessonId,
        questions: questions,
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

  @override
  Widget build(BuildContext context) {
    final lessonAsync = ref.watch(lessonDetailProvider(widget.lessonId));
    final showNarration = ref.watch(storyNarrationVisibleProvider);

    return Scaffold(
      backgroundColor: _StoryColors.skyTop,
      body: lessonAsync.when(
        loading: () => ColoredBox(
          color: AppColors.background,
          child: const LessonContentSkeleton(),
        ),
        error: (error, _) => ColoredBox(
          color: AppColors.background,
          child: ErrorView(
            message: ErrorMessageMapper.map(error),
            onRetry: () => ref
                .read(lessonDetailProvider(widget.lessonId).notifier)
                .refresh(),
          ),
        ),
        data: (lesson) {
          final chapters = [...?lesson.content.storyChapters]
            ..sort((a, b) => a.order.compareTo(b.order));

          if (chapters.isEmpty) {
            return ColoredBox(
              color: AppColors.background,
              child: SafeArea(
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
                          iconColor: _StoryColors.accent,
                          borderColor: _StoryColors.accentSoft.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Center(child: Text('В этом уроке пока нет глав')),
                    ),
                  ],
                ),
              ),
            );
          }

          final screenHeight = MediaQuery.sizeOf(context).height;
          final bottomInset = MediaQuery.paddingOf(context).bottom;

          return _PictureBookBody(
            lessonTitle: lesson.title,
            chapters: chapters,
            pageController: _pageController,
            currentIndex: _currentIndex,
            isSaving: _isSaving,
            isPlaying: _isPlaying,
            showNarration: showNarration,
            audioPlayer: _audioPlayer,
            mediaUrl: _mediaUrl,
            panelFraction: _panelFraction,
            screenHeight: screenHeight,
            bottomInset: bottomInset,
            onPageChanged: (i) => _onPageChanged(i, chapters),
            onPlayAudio: _toggleAudio,
            onHideNarration: _hideNarration,
            onShowNarration: _showNarration,
            onNext: () => _goNext(lesson, chapters),
            onPrev: _goPrev,
            onBack: () => context.pop(),
            onPanelDrag: (dy) => _onPanelDrag(dy, screenHeight),
            onDotTap: (i) {
              _pageController.animateToPage(
                i,
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
              );
            },
          );
        },
      ),
    );
  }
}

class _PictureBookBody extends StatelessWidget {
  const _PictureBookBody({
    required this.lessonTitle,
    required this.chapters,
    required this.pageController,
    required this.currentIndex,
    required this.isSaving,
    required this.isPlaying,
    required this.showNarration,
    required this.audioPlayer,
    required this.mediaUrl,
    required this.panelFraction,
    required this.screenHeight,
    required this.bottomInset,
    required this.onPageChanged,
    required this.onPlayAudio,
    required this.onHideNarration,
    required this.onShowNarration,
    required this.onNext,
    required this.onPrev,
    required this.onBack,
    required this.onPanelDrag,
    required this.onDotTap,
  });

  final String lessonTitle;
  final List<StoryChapter> chapters;
  final PageController pageController;
  final int currentIndex;
  final bool isSaving;
  final ValueListenable<bool> isPlaying;
  final bool showNarration;
  final AudioPlayer audioPlayer;
  final String Function(String ref) mediaUrl;
  final ValueListenable<double> panelFraction;
  final double screenHeight;
  final double bottomInset;
  final ValueChanged<int> onPageChanged;
  final Future<void> Function(String audioFile) onPlayAudio;
  final VoidCallback onHideNarration;
  final VoidCallback onShowNarration;
  final VoidCallback onNext;
  final VoidCallback onPrev;
  final VoidCallback onBack;
  final ValueChanged<double> onPanelDrag;
  final ValueChanged<int> onDotTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: pageController,
          itemCount: chapters.length,
          onPageChanged: onPageChanged,
          itemBuilder: (context, index) {
            final chapter = chapters[index];
            final split = _splitChapterBlocks(chapter);
            return _BookPageTurn(
              pageController: pageController,
              index: index,
              child: _StoryPage(
                chapter: chapter,
                chapterIndex: index,
                heroImage: split.heroImage,
                panelBlocks: split.panelBlocks,
                mediaUrl: mediaUrl,
                panelFraction: panelFraction,
                screenHeight: screenHeight,
                bottomInset: bottomInset,
                isLast: index >= chapters.length - 1,
                isSaving: isSaving,
                isPlaying: isPlaying,
                showNarration: showNarration,
                hasAudio: chapter.audioFile.isNotEmpty,
                audioPlayer: audioPlayer,
                showBack: index > 0,
                onPrev: onPrev,
                onNext: onNext,
                onPanelDrag: onPanelDrag,
                onPlayAudio: chapter.audioFile.isEmpty
                    ? null
                    : () => onPlayAudio(chapter.audioFile),
                onHideNarration: onHideNarration,
                onShowNarration: onShowNarration,
              ),
            );
          },
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: _BookTopBar(
              title: lessonTitle,
              chapterCount: chapters.length,
              currentIndex: currentIndex,
              onBack: onBack,
              onDotTap: onDotTap,
            ),
          ),
        ),
      ],
    );
  }
}

/// Верхняя панель: назад, название истории, точки глав.
class _BookTopBar extends StatelessWidget {
  const _BookTopBar({
    required this.title,
    required this.chapterCount,
    required this.currentIndex,
    required this.onBack,
    required this.onDotTap,
  });

  final String title;
  final int chapterCount;
  final int currentIndex;
  final VoidCallback onBack;
  final ValueChanged<int> onDotTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          KidsIconButton(
            icon: Icons.chevron_left_rounded,
            onPressed: onBack,
            size: 42,
            iconSize: 28,
            iconColor: _StoryColors.accent,
            borderColor: _StoryColors.accentSoft.withValues(alpha: 0.4),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Literata',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.surface,
                height: 1.2,
                shadows: [
                  Shadow(
                    color: _StoryColors.accent.withValues(alpha: 0.55),
                    blurRadius: 10,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: _StoryColors.accent.withValues(alpha: 0.18),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: KidsPageDots(
              count: chapterCount,
              currentIndex: currentIndex,
              onDotTap: onDotTap,
              activeColor: _StoryColors.accent,
              inactiveColor: _StoryColors.accentBorder,
            ),
          ),
        ],
      ),
    );
  }
}

/// 3D page-turn при свайпе глав книги.
class _BookPageTurn extends StatelessWidget {
  const _BookPageTurn({
    required this.pageController,
    required this.index,
    required this.child,
  });

  final PageController pageController;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pageController,
      builder: (context, child) {
        var page = index.toDouble();
        if (pageController.hasClients &&
            pageController.position.haveDimensions) {
          page = pageController.page ?? index.toDouble();
        }
        final delta = (page - index).clamp(-1.0, 1.0);
        final isTurningAway = delta > 0;
        return Transform(
          alignment: isTurningAway
              ? Alignment.centerLeft
              : Alignment.centerRight,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateY(-delta * 0.72),
          child: child,
        );
      },
      child: child,
    );
  }
}

/// Одна страница книги: фон-иллюстрация + кремовая панель.
class _StoryPage extends StatelessWidget {
  const _StoryPage({
    required this.chapter,
    required this.chapterIndex,
    required this.heroImage,
    required this.panelBlocks,
    required this.mediaUrl,
    required this.panelFraction,
    required this.screenHeight,
    required this.bottomInset,
    required this.isLast,
    required this.isSaving,
    required this.isPlaying,
    required this.showNarration,
    required this.hasAudio,
    required this.audioPlayer,
    required this.showBack,
    required this.onPrev,
    required this.onNext,
    required this.onPanelDrag,
    required this.onHideNarration,
    required this.onShowNarration,
    this.onPlayAudio,
  });

  final StoryChapter chapter;
  final int chapterIndex;
  final String? heroImage;
  final List<StoryBlock> panelBlocks;
  final String Function(String ref) mediaUrl;
  final ValueListenable<double> panelFraction;
  final double screenHeight;
  final double bottomInset;
  final bool isLast;
  final bool isSaving;
  final ValueListenable<bool> isPlaying;
  final bool showNarration;
  final bool hasAudio;
  final AudioPlayer audioPlayer;
  final bool showBack;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final ValueChanged<double> onPanelDrag;
  final VoidCallback onHideNarration;
  final VoidCallback onShowNarration;
  final VoidCallback? onPlayAudio;

  static const _skyPairs = [
    (_StoryColors.skyTop, _StoryColors.skyBottom),
    (Color(0xFF163668), Color(0xFF8BB0D8)),
    (Color(0xFF244F82), Color(0xFFB0C4E8)),
    (Color(0xFF2A558F), Color(0xFF9BB8D9)),
  ];

  @override
  Widget build(BuildContext context) {
    final pair = _skyPairs[chapterIndex % _skyPairs.length];
    final hasHero = heroImage != null && heroImage!.isNotEmpty;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Фон на всю страницу: картинка cover или небо-градиент.
        Positioned.fill(
          child: _ChapterBackground(
            imageRef: heroImage,
            mediaUrl: mediaUrl,
            fallbackTop: pair.$1,
            fallbackBottom: pair.$2,
          ),
        ),
        ValueListenableBuilder<double>(
          valueListenable: panelFraction,
          builder: (context, fraction, _) {
            final panelHeight = (screenHeight * fraction).clamp(
              240.0,
              screenHeight * _StoryLessonScreenState._maxPanelFraction,
            );
            return Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: SizedBox(
                    height: panelHeight + bottomInset,
                    child: ValueListenableBuilder<bool>(
                      valueListenable: isPlaying,
                      builder: (context, playing, _) => _StoryTextPanel(
                        chapter: chapter,
                        blocks: panelBlocks,
                        mediaUrl: mediaUrl,
                        isLast: isLast,
                        isSaving: isSaving,
                        isPlaying: playing,
                        showNarration: showNarration,
                        hasAudio: hasAudio,
                        audioPlayer: audioPlayer,
                        showBack: showBack,
                        bottomInset: bottomInset,
                        onPrev: onPrev,
                        onNext: onNext,
                        onPanelDrag: onPanelDrag,
                        onPlayAudio: onPlayAudio,
                        onHideNarration: onHideNarration,
                        onShowNarration: onShowNarration,
                      ),
                    ),
                  ),
                ),
                if (hasHero)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: panelHeight + bottomInset - 48,
                    height: 72,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              _StoryColors.panel.withValues(alpha: 0.35),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Полноэкранный фон страницы: иллюстрация или градиент «неба».
class _ChapterBackground extends StatelessWidget {
  const _ChapterBackground({
    required this.imageRef,
    required this.mediaUrl,
    required this.fallbackTop,
    required this.fallbackBottom,
  });

  final String? imageRef;
  final String Function(String ref) mediaUrl;
  final Color fallbackTop;
  final Color fallbackBottom;

  @override
  Widget build(BuildContext context) {
    if (imageRef == null || imageRef!.isEmpty) {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [fallbackTop, fallbackBottom],
          ),
        ),
        child: Center(
          child: GeometricOrnament(
            size: 96,
            strokeColor: Colors.white.withValues(alpha: 0.85),
            backgroundOpacity: 0.45,
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        OptimizedNetworkImage(
          url: mediaUrl(imageRef!),
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          // Контент иллюстраций сверху: нижнюю часть закрывает текстовая панель.
          alignment: Alignment.topCenter,
          errorBuilder: (_, _) => DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [fallbackTop, fallbackBottom],
              ),
            ),
            child: Center(
              child: Icon(
                Icons.auto_stories_rounded,
                size: 72,
                color: Colors.white.withValues(alpha: 0.45),
              ),
            ),
          ),
          placeholderBuilder: (context) => ColoredBox(
            color: fallbackTop,
            child: Center(
              child: CircularProgressIndicator(
                color: Colors.white.withValues(alpha: 0.55),
                strokeWidth: 2.5,
              ),
            ),
          ),
        ),
        // Мягкая виньетка сверху — читаемость шапки.
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [
                  Colors.black.withValues(alpha: 0.28),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Кремовая «страница» с заголовком главы, блоками и навигацией.
class _StoryTextPanel extends StatelessWidget {
  const _StoryTextPanel({
    required this.chapter,
    required this.blocks,
    required this.mediaUrl,
    required this.isLast,
    required this.isSaving,
    required this.isPlaying,
    required this.showNarration,
    required this.hasAudio,
    required this.audioPlayer,
    required this.showBack,
    required this.bottomInset,
    required this.onPrev,
    required this.onNext,
    required this.onPanelDrag,
    required this.onHideNarration,
    required this.onShowNarration,
    this.onPlayAudio,
  });

  final StoryChapter chapter;
  final List<StoryBlock> blocks;
  final String Function(String ref) mediaUrl;
  final bool isLast;
  final bool isSaving;
  final bool isPlaying;
  final bool showNarration;
  final bool hasAudio;
  final AudioPlayer audioPlayer;
  final bool showBack;
  final double bottomInset;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final ValueChanged<double> onPanelDrag;
  final VoidCallback onHideNarration;
  final VoidCallback onShowNarration;
  final VoidCallback? onPlayAudio;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Стопка «листов» под текущей страницей.
        Positioned(
          left: 10,
          right: 6,
          top: 10,
          bottom: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFE8E0D2),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.hero - 4),
              ),
              border: Border.all(color: const Color(0xFFD4CBB8)),
            ),
          ),
        ),
        Positioned(
          left: 5,
          right: 3,
          top: 5,
          bottom: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFF3EDE3),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.hero - 2),
              ),
              border: Border.all(color: const Color(0xFFE0D8C8)),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: _StoryColors.panel,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.hero),
            ),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: _StoryColors.accent.withValues(alpha: 0.18),
                blurRadius: 28,
                offset: const Offset(0, -8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.hero),
            ),
            child: Stack(
              children: [
                // Тень корешка книги слева.
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 18,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            _StoryColors.accent.withValues(alpha: 0.10),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 10 + bottomInset),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onVerticalDragUpdate: (details) {
                          onPanelDrag(details.delta.dy);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: Container(
                              width: 44,
                              height: 5,
                              decoration: BoxDecoration(
                                color: _StoryColors.accentBorder,
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        chapter.title,
                        style: TextStyle(
                          fontFamily: 'Literata',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: _StoryColors.accent,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: _PanelBlocks(
                            blocks: blocks,
                            mediaUrl: mediaUrl,
                          ),
                        ),
                      ),
                      if (hasAudio && onPlayAudio != null) ...[
                        const SizedBox(height: 6),
                        if (showNarration)
                          _StoryAudioBar(
                            isPlaying: isPlaying,
                            audioPlayer: audioPlayer,
                            onPlayAudio: onPlayAudio!,
                            onHide: onHideNarration,
                          )
                        else
                          _StoryNarrationReveal(onShow: onShowNarration),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          if (showBack) ...[
                            Expanded(
                              child: KidsButton(
                                label: 'Назад',
                                onPressed: onPrev,
                                color: AppColors.surface,
                                foregroundColor: _StoryColors.accent,
                                borderColor: _StoryColors.accentBorder,
                                height: 50,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            flex: showBack ? 2 : 1,
                            child: KidsButton(
                              label: isLast ? 'Завершить историю' : 'Далее',
                              onPressed: isSaving ? null : onNext,
                              isLoading: isSaving,
                              color: isLast
                                  ? AppColors.secondary
                                  : _StoryColors.accent,
                              foregroundColor: isLast
                                  ? AppColors.primary
                                  : AppColors.surface,
                              height: 50,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Компактный плеер страницы: play/pause + seek + время + скрытие.
class _StoryAudioBar extends StatelessWidget {
  const _StoryAudioBar({
    required this.isPlaying,
    required this.audioPlayer,
    required this.onPlayAudio,
    required this.onHide,
  });

  final bool isPlaying;
  final AudioPlayer audioPlayer;
  final VoidCallback onPlayAudio;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        LessonAudioFab(size: 44, isPlaying: isPlaying, onPressed: onPlayAudio),
        const SizedBox(width: 8),
        Expanded(child: _AudioSeekBar(audioPlayer: audioPlayer)),
        const SizedBox(width: 4),
        IconButton(
          tooltip: 'Скрыть озвучку',
          onPressed: onHide,
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: _StoryColors.accent,
            size: 28,
          ),
        ),
      ],
    );
  }
}

/// Компактная кнопка «вернуть» плеер озвучки после скрытия.
class _StoryNarrationReveal extends StatelessWidget {
  const _StoryNarrationReveal({required this.onShow});

  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: onShow,
        style: TextButton.styleFrom(
          foregroundColor: _StoryColors.accent,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: const Icon(Icons.headphones_rounded, size: 20),
        label: Text(
          'Показать озвучку',
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _AudioSeekBar extends StatelessWidget {
  const _AudioSeekBar({required this.audioPlayer});

  final AudioPlayer audioPlayer;

  static String _format(Duration d) {
    final totalSec = d.inSeconds.clamp(0, 99 * 60);
    final m = totalSec ~/ 60;
    final s = totalSec % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Duration>(
      stream: audioPlayer.positionStream,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        final total = audioPlayer.duration ?? Duration.zero;
        final maxMs = total.inMilliseconds.toDouble().clamp(
          1.0,
          double.infinity,
        );
        final value = (position.inMilliseconds / maxMs).clamp(0.0, 1.0);
        final timeLabel = position > Duration.zero || total == Duration.zero
            ? _format(position)
            : _format(total);

        return Row(
          children: [
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 12,
                  ),
                  activeTrackColor: _StoryColors.accent,
                  inactiveTrackColor: _StoryColors.accentBorder,
                  thumbColor: _StoryColors.accent,
                ),
                child: Slider(
                  value: value,
                  onChanged: total == Duration.zero
                      ? null
                      : (v) {
                          audioPlayer.seek(
                            Duration(milliseconds: (v * maxMs).round()),
                          );
                        },
                ),
              ),
            ),
            const SizedBox(width: 4),
            SizedBox(
              width: 36,
              child: Text(
                timeLabel,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _StoryColors.accent.withValues(alpha: 0.7),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Блоки панели: текст + вторичные картинки-вставки.
class _PanelBlocks extends StatelessWidget {
  const _PanelBlocks({required this.blocks, required this.mediaUrl});

  final List<StoryBlock> blocks;
  final String Function(String ref) mediaUrl;

  @override
  Widget build(BuildContext context) {
    if (blocks.isEmpty) {
      return Text(
        'Эта страница скоро наполнится историей.',
        style: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
          height: 1.65,
        ),
      );
    }

    final children = <Widget>[];
    for (var i = 0; i < blocks.length; i++) {
      final block = blocks[i];
      if (i > 0 &&
          block.blockType == StoryBlockType.text &&
          blocks[i - 1].blockType == StoryBlockType.text) {
        children.add(
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: GeometricOrnament(
                size: 18,
                strokeColor: _StoryColors.accentSoft,
                backgroundOpacity: 0.35,
              ),
            ),
          ),
        );
      } else if (i > 0) {
        children.add(const SizedBox(height: 14));
      }

      switch (block.blockType) {
        case StoryBlockType.text:
          children.add(
            Text(
              block.textContent ?? '',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
                height: 1.65,
              ),
            ),
          );
        case StoryBlockType.image:
          children.add(
            _InlineCutout(
              imageRef: block.imageRef,
              position: block.imagePosition ?? StoryImagePosition.center,
              mediaUrl: mediaUrl,
            ),
          );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

class _InlineCutout extends StatelessWidget {
  const _InlineCutout({
    required this.imageRef,
    required this.position,
    required this.mediaUrl,
  });

  final String imageRef;
  final StoryImagePosition position;
  final String Function(String ref) mediaUrl;

  Alignment get _alignment => switch (position) {
    StoryImagePosition.left => Alignment.centerLeft,
    StoryImagePosition.right => Alignment.centerRight,
    StoryImagePosition.center => Alignment.center,
  };

  @override
  Widget build(BuildContext context) {
    if (imageRef.isEmpty) {
      return const SizedBox.shrink();
    }
    final maxWidth = MediaQuery.sizeOf(context).width * 0.42;

    return Align(
      alignment: _alignment,
      child: SizedBox(
        width: maxWidth,
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              bottom: 2,
              left: maxWidth * 0.15,
              right: maxWidth * 0.15,
              child: Container(
                height: 12,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.22),
                      blurRadius: 16,
                      spreadRadius: 1,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            OptimizedNetworkImage(
              url: mediaUrl(imageRef),
              fit: BoxFit.contain,
              width: maxWidth,
              cacheLogicalWidth: maxWidth,
              errorBuilder: (_, _) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
