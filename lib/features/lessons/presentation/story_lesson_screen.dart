import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/config/env.dart';
import '../../../core/feedback/ui_feedback.dart';
import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/skeletons/lesson_content_skeleton.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../domain/models/lesson.dart';
import '../domain/models/quiz_question.dart';
import '../domain/models/story_scene.dart';
import 'providers/lesson_detail.dart';
import 'quiz_screen.dart';

/// Экран прохождения урока модуля «Истории пророков»: сцены в [PageView].
///
/// Каждая сцена — страница книжки-картинки: иллюстрация сверху, текст снизу,
/// кнопка воспроизведения аудио сцены.
class StoryLessonScreen extends ConsumerStatefulWidget {
  /// Создаёт экран для урока [lessonId] профиля [childId].
  const StoryLessonScreen({
    required this.childId,
    required this.lessonId,
    super.key,
  });

  /// Идентификатор профиля ребёнка из маршрута.
  final String childId;

  /// Идентификатор урока из маршрута.
  final String lessonId;

  @override
  ConsumerState<StoryLessonScreen> createState() => _StoryLessonScreenState();
}

class _StoryLessonScreenState extends ConsumerState<StoryLessonScreen> {
  final PageController _pageController = PageController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _currentIndex = 0;
  bool _isSaving = false;
  bool _isPlaying = false;
  StreamSubscription<PlayerState>? _playerStateSub;

  @override
  void initState() {
    super.initState();
    _playerStateSub = _audioPlayer.playerStateStream.listen((state) {
      final playing =
          state.playing &&
          state.processingState != ProcessingState.completed &&
          state.processingState != ProcessingState.idle;
      if (mounted && playing != _isPlaying) {
        setState(() => _isPlaying = playing);
      }
    });
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    _pageController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  /// Собирает абсолютный URL медиа из относительного пути API.
  String _mediaUrl(String ref) {
    if (ref.startsWith('http://') || ref.startsWith('https://')) {
      return ref;
    }
    final path = ref.startsWith('/') ? ref.substring(1) : ref;
    return '${Env.mediaBaseUrl}/$path';
  }

  Future<void> _playAudio(String audioFile) async {
    if (audioFile.isEmpty) {
      return;
    }
    try {
      await _audioPlayer.stop();
      await _audioPlayer.setUrl(_mediaUrl(audioFile));
      await _audioPlayer.play();
    } on Exception {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось воспроизвести аудио')),
      );
    }
  }

  Future<void> _onPageChanged(int index) async {
    await _audioPlayer.stop();
    if (index != _currentIndex) {
      ref.read(uiFeedbackProvider).storySceneChanged();
    }
    setState(() => _currentIndex = index);
  }

  Future<void> _goNext(Lesson lesson, int sceneCount) async {
    if (_currentIndex >= sceneCount - 1) {
      await _completeLesson(lesson);
      return;
    }
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> _goPrev() async {
    if (_currentIndex <= 0) {
      return;
    }
    await _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  /// Сохраняет прогресс (со звёздами по квизу) и показывает диалог результата.
  Future<void> _completeLesson(Lesson lesson) async {
    if (_isSaving) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _audioPlayer.stop();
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

    return Scaffold(
      body: lessonAsync.when(
        loading: () => const LessonContentSkeleton(),
        error: (error, _) => ErrorView(
          message: ErrorMessageMapper.map(error),
          onRetry: () => ref
              .read(lessonDetailProvider(widget.lessonId).notifier)
              .refresh(),
        ),
        data: (lesson) => _StoryLessonBody(
          lesson: lesson,
          pageController: _pageController,
          currentIndex: _currentIndex,
          isSaving: _isSaving,
          isPlaying: _isPlaying,
          mediaUrl: _mediaUrl,
          onPageChanged: _onPageChanged,
          onPlayAudio: _playAudio,
          onNext: () =>
              _goNext(lesson, lesson.content.storyScenes?.length ?? 0),
          onPrev: _goPrev,
        ),
      ),
    );
  }
}

class _StoryLessonBody extends StatelessWidget {
  const _StoryLessonBody({
    required this.lesson,
    required this.pageController,
    required this.currentIndex,
    required this.isSaving,
    required this.isPlaying,
    required this.mediaUrl,
    required this.onPageChanged,
    required this.onPlayAudio,
    required this.onNext,
    required this.onPrev,
  });

  final Lesson lesson;
  final PageController pageController;
  final int currentIndex;
  final bool isSaving;
  final bool isPlaying;
  final String Function(String ref) mediaUrl;
  final ValueChanged<int> onPageChanged;
  final Future<void> Function(String audioFile) onPlayAudio;
  final VoidCallback onNext;
  final VoidCallback onPrev;

  @override
  Widget build(BuildContext context) {
    final scenes = lesson.content.storyScenes ?? const <StoryScene>[];

    if (scenes.isEmpty) {
      return Center(
        child: Text(
          'В этом уроке пока нет сцен',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
        ),
      );
    }

    final isLast = currentIndex >= scenes.length - 1;
    final currentScene = scenes[currentIndex];
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    // Панель ниже — больше картинки по центру; текст всё ещё прокручивается.
    final panelHeight = (MediaQuery.sizeOf(context).height * 0.38).clamp(
      240.0,
      380.0,
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: pageController,
          itemCount: scenes.length,
          onPageChanged: onPageChanged,
          itemBuilder: (context, index) {
            return _StorySceneBackground(
              scene: scenes[index],
              mediaUrl: mediaUrl,
              sceneIndex: index,
            );
          },
        ),

        // Затемнение сверху — заголовок читается на любой картинке
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.5),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),

        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: _StoryTopBar(
              title: lesson.title,
              sceneCount: scenes.length,
              currentIndex: currentIndex,
              onBack: () => context.pop(),
              onDotTap: (index) {
                pageController.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                );
              },
            ),
          ),
        ),

        // Полупрозрачный градиент: картинка видна сквозь текст
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: SizedBox(
            height: panelHeight + bottomInset,
            child: _StoryBottomPanel(
              sceneIndex: currentIndex,
              sceneCount: scenes.length,
              text: currentScene.textRu,
              isLast: isLast,
              isSaving: isSaving,
              showBack: currentIndex > 0,
              hasAudio: currentScene.audioFile.isNotEmpty,
              isPlaying: isPlaying,
              bottomInset: bottomInset,
              onPrev: onPrev,
              onNext: onNext,
              onPlayAudio: currentScene.audioFile.isEmpty
                  ? null
                  : () => onPlayAudio(currentScene.audioFile),
            ),
          ),
        ),
      ],
    );
  }
}

/// Фон сцены: градиент и иллюстрация на весь экран.
class _StorySceneBackground extends StatelessWidget {
  const _StorySceneBackground({
    required this.scene,
    required this.mediaUrl,
    required this.sceneIndex,
  });

  final StoryScene scene;
  final String Function(String ref) mediaUrl;
  final int sceneIndex;

  static const _gradientPairs = [
    (Color(0xFF1B4332), Color(0xFF2D6A4F)),
    (Color(0xFF2D6A4F), Color(0xFF40916C)),
    (Color(0xFF1B4332), Color(0xFF52B788)),
    (Color(0xFF2D6A4F), Color(0xFF74C69D)),
  ];

  @override
  Widget build(BuildContext context) {
    final pair = _gradientPairs[sceneIndex % _gradientPairs.length];

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [pair.$1, pair.$2],
        ),
      ),
      child: scene.illustrationRef.isEmpty
          ? const SizedBox.expand()
          : Image.network(
              mediaUrl(scene.illustrationRef),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, _, _) => const SizedBox.expand(),
              loadingBuilder: (context, child, progress) {
                if (progress == null) {
                  return child;
                }
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white54),
                );
              },
            ),
    );
  }
}

/// Верхняя панель: назад, название урока, точки страниц.
class _StoryTopBar extends StatelessWidget {
  const _StoryTopBar({
    required this.title,
    required this.sceneCount,
    required this.currentIndex,
    required this.onBack,
    required this.onDotTap,
  });

  final String title;
  final int sceneCount;
  final int currentIndex;
  final VoidCallback onBack;
  final ValueChanged<int> onDotTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          _StoryGlassButton(
            onTap: onBack,
            child: const Icon(
              Icons.chevron_left_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.2,
                shadows: const [
                  Shadow(
                    color: Color(0x99000000),
                    blurRadius: 8,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < sceneCount; i++)
                Padding(
                  padding: const EdgeInsets.only(left: 5),
                  child: GestureDetector(
                    onTap: () => onDotTap(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: i == currentIndex ? 18 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: i == currentIndex
                            ? AppColors.secondary
                            : Colors.white.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Нижняя панель: градиент поверх картинки + прокручиваемый текст + кнопки.
class _StoryBottomPanel extends StatelessWidget {
  const _StoryBottomPanel({
    required this.sceneIndex,
    required this.sceneCount,
    required this.text,
    required this.isLast,
    required this.isSaving,
    required this.showBack,
    required this.hasAudio,
    required this.isPlaying,
    required this.bottomInset,
    required this.onPrev,
    required this.onNext,
    this.onPlayAudio,
  });

  final int sceneIndex;
  final int sceneCount;
  final String text;
  final bool isLast;
  final bool isSaving;
  final bool showBack;
  final bool hasAudio;
  final bool isPlaying;
  final double bottomInset;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback? onPlayAudio;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.28, 0.65, 1.0],
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.35),
            Colors.black.withValues(alpha: 0.62),
            Colors.black.withValues(alpha: 0.78),
          ],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 28, 20, 12 + bottomInset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Страница ${sceneIndex + 1} из $sceneCount',
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withValues(alpha: 0.7),
                      shadows: const [
                        Shadow(color: Color(0x99000000), blurRadius: 6),
                      ],
                    ),
                  ),
                ),
                if (hasAudio && onPlayAudio != null)
                  LessonAudioFab(
                    size: 40,
                    isPlaying: isPlaying,
                    onPressed: onPlayAudio,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Text(
                  text,
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.6,
                    shadows: const [
                      Shadow(
                        color: Color(0xB3000000),
                        blurRadius: 8,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (showBack) ...[
                  Expanded(
                    child: _StoryGlassButton(
                      onTap: onPrev,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.chevron_left_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Назад',
                            style: GoogleFonts.nunito(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  flex: showBack ? 2 : 1,
                  child: Material(
                    color: isLast ? AppColors.secondary : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: isSaving ? null : onNext,
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (isSaving && isLast)
                              const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.textPrimary,
                                ),
                              )
                            else ...[
                              Text(
                                isLast ? 'Завершить' : 'Далее',
                                style: GoogleFonts.nunito(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              if (!isLast) ...[
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: AppColors.textPrimary,
                                  size: 18,
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Полупрозрачная «стеклянная» кнопка для навигации истории.
class _StoryGlassButton extends StatelessWidget {
  const _StoryGlassButton({
    required this.onTap,
    required this.child,
    this.padding,
  });

  final VoidCallback onTap;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          child: padding == null
              ? SizedBox(width: 40, height: 40, child: Center(child: child))
              : child,
        ),
      ),
    );
  }
}
