import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/audio/lesson_audio_cache.dart';
import '../../../core/feedback/audio_volume_binding.dart';
import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/lesson_text_scale.dart';
import '../../../shared/widgets/skeletons/lesson_content_skeleton.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../../../theme/kids_ui.dart';
import '../domain/models/letter.dart';
import '../domain/models/lesson.dart';
import '../domain/models/quiz_question.dart';
import 'providers/lesson_detail.dart';
import 'quiz_screen.dart';
import 'widgets/letter_find_match_action.dart';

/// Экран прохождения урока модуля «Алфавит»: буквы по одной в [PageView].
class LetterLessonScreen extends ConsumerStatefulWidget {
  /// Создаёт экран для урока [lessonId] профиля [childId].
  const LetterLessonScreen({
    required this.childId,
    required this.lessonId,
    super.key,
  });

  /// Идентификатор профиля ребёнка из маршрута.
  final String childId;

  /// Идентификатор урока из маршрута.
  final String lessonId;

  @override
  ConsumerState<LetterLessonScreen> createState() => _LetterLessonScreenState();
}

class _LetterLessonScreenState extends ConsumerState<LetterLessonScreen> {
  final PageController _pageController = PageController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final Set<String> _completedLetterIds = {};
  int _currentIndex = 0;
  bool _isSaving = false;
  bool _isPlaying = false;
  String? _loadedAudioUrl;
  StreamSubscription<PlayerState>? _playerStateSub;

  @override
  void initState() {
    super.initState();
    bindAudioPlayerVolume(ref, _audioPlayer);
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

  Future<void> _playAudio(String audioFile) async {
    if (audioFile.isEmpty) {
      return;
    }
    try {
      final url = LessonAudioCache.resolveUrl(audioFile);
      await _audioPlayer.stop();
      if (_loadedAudioUrl != url) {
        final source = await ref
            .read(lessonAudioCacheProvider)
            .sourceFor(audioFile);
        await _audioPlayer.setAudioSource(source);
        _loadedAudioUrl = url;
      } else {
        await _audioPlayer.seek(Duration.zero);
      }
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

  bool _canAdvance(List<Letter> letters) {
    if (letters.isEmpty || _currentIndex >= letters.length) {
      return true;
    }
    return _completedLetterIds.contains(letters[_currentIndex].id);
  }

  Future<void> _goNext(Lesson lesson, int letterCount) async {
    final letters = lesson.content.letters ?? const <Letter>[];
    if (!_canAdvance(letters)) {
      return;
    }
    if (_currentIndex >= letterCount - 1) {
      await _completeLesson(lesson);
      return;
    }
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  /// Сохраняет прогресс (со звёздами по квизу) и показывает диалог результата.
  Future<void> _completeLesson(Lesson lesson) async {
    if (_isSaving) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      final questions = lesson.content.quizQuestions ?? const <QuizQuestion>[];
      await completeLessonWithOptionalQuiz(
        context: context,
        ref: ref,
        childId: widget.childId,
        lessonId: widget.lessonId,
        questions: questions,
        hadMicroAction: _completedLetterIds.isNotEmpty,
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
            final letters = lesson.content.letters ?? const <Letter>[];
            final letterCount = letters.length;
            final canAdvance = _canAdvance(letters);

            return Column(
              children: [
                LessonTopBar(
                  title: letters.isNotEmpty && _currentIndex < letters.length
                      ? 'Буква ${letters[_currentIndex].nameRu}'
                      : lesson.title,
                  subtitle: letterCount > 0
                      ? '${_currentIndex + 1} из $letterCount'
                      : null,
                  trailing: letterCount > 0
                      ? KidsPageDots(
                          count: letterCount,
                          currentIndex: _currentIndex,
                          onDotTap: (index) {
                            // Нельзя перепрыгнуть вперёд без микро-действия.
                            if (index > _currentIndex && !canAdvance) {
                              return;
                            }
                            _pageController.animateToPage(
                              index,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                            );
                          },
                        )
                      : null,
                ),
                Expanded(
                  child: _LetterLessonBody(
                    lesson: lesson,
                    pageController: _pageController,
                    currentIndex: _currentIndex,
                    isSaving: _isSaving,
                    isPlaying: _isPlaying,
                    canAdvance: canAdvance,
                    completedLetterIds: _completedLetterIds,
                    onPageChanged: (index) =>
                        setState(() => _currentIndex = index),
                    onPlayAudio: _playAudio,
                    onMicroActionCompleted: (letterId) {
                      setState(() => _completedLetterIds.add(letterId));
                    },
                    onNext: () => _goNext(lesson, letterCount),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LetterLessonBody extends StatelessWidget {
  const _LetterLessonBody({
    required this.lesson,
    required this.pageController,
    required this.currentIndex,
    required this.isSaving,
    required this.isPlaying,
    required this.canAdvance,
    required this.completedLetterIds,
    required this.onPageChanged,
    required this.onPlayAudio,
    required this.onMicroActionCompleted,
    required this.onNext,
  });

  final Lesson lesson;
  final PageController pageController;
  final int currentIndex;
  final bool isSaving;
  final bool isPlaying;
  final bool canAdvance;
  final Set<String> completedLetterIds;
  final ValueChanged<int> onPageChanged;
  final Future<void> Function(String audioFile) onPlayAudio;
  final ValueChanged<String> onMicroActionCompleted;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final letters = lesson.content.letters ?? const <Letter>[];

    if (letters.isEmpty) {
      return Center(
        child: Text(
          'В этом уроке пока нет букв',
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 16,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    final isLast = currentIndex >= letters.length - 1;

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: pageController,
            itemCount: letters.length,
            onPageChanged: onPageChanged,
            // Блокируем свайп вперёд до микро-действия.
            physics: canAdvance
                ? const BouncingScrollPhysics()
                : const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              return _LetterPage(
                letter: letters[index],
                allLetters: letters,
                isPlaying: isPlaying && currentIndex == index,
                microActionDone: completedLetterIds.contains(letters[index].id),
                onPlayAudio: onPlayAudio,
                onMicroActionCompleted: () =>
                    onMicroActionCompleted(letters[index].id),
              );
            },
          ),
        ),
        LessonBottomAction(
          label: isLast ? 'Завершить урок' : 'Далее',
          onPressed: isSaving || !canAdvance ? null : onNext,
          isLoading: isSaving && isLast,
        ),
      ],
    );
  }
}

class _LetterPage extends StatelessWidget {
  const _LetterPage({
    required this.letter,
    required this.allLetters,
    required this.isPlaying,
    required this.microActionDone,
    required this.onPlayAudio,
    required this.onMicroActionCompleted,
  });

  final Letter letter;
  final List<Letter> allLetters;
  final bool isPlaying;
  final bool microActionDone;
  final Future<void> Function(String audioFile) onPlayAudio;
  final VoidCallback onMicroActionCompleted;

  static const _formLabels = [
    ('Отдельная', 'formIsolated'),
    ('В начале', 'formInitial'),
    ('В середине', 'formMedial'),
    ('В конце', 'formFinal'),
  ];

  String _formValue(String key) {
    return switch (key) {
      'formIsolated' => letter.formIsolated,
      'formInitial' => letter.formInitial,
      'formMedial' => letter.formMedial,
      'formFinal' => letter.formFinal,
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final mainLetter = letter.formIsolated.isNotEmpty
        ? letter.formIsolated
        : letter.letter;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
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
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppRadius.cardLarge),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      mainLetter,
                      textAlign: TextAlign.center,
                      style: arabicLargeTextStyle(
                        fontSize: 112,
                        color: AppColors.primary,
                      ),
                      textScaler: LessonTextScale.arabicLargeOf(context),
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  letter.nameRu,
                  style: TextStyle(
                    fontFamily: 'Literata',
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Послушай и запомни написание',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                LessonAudioFab(
                  isPlaying: isPlaying,
                  size: 68,
                  onPressed: letter.audioFile.isEmpty
                      ? null
                      : () => onPlayAudio(letter.audioFile),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          if (microActionDone)
            Container(
              key: const ValueKey('letter_find_match_done'),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.cardLarge),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                'Буква найдена — можно дальше',
                style: kidsUiTextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
                textAlign: TextAlign.center,
              ),
            )
          else
            LetterFindMatchAction(
              key: ValueKey('find_match_${letter.id}'),
              target: letter,
              allLetters: allLetters,
              onCompleted: onMicroActionCompleted,
            ),
          const SizedBox(height: 22),
          Text(
            'Формы написания',
            style: TextStyle(
              fontFamily: 'Literata',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Как буква выглядит в слове',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.2,
            children: [
              for (final (label, key) in _formLabels)
                _FormCard(label: label, value: _formValue(key)),
            ],
          ),
        ],
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final display = value.isEmpty ? '—' : value;

    return KidsCard(
      border: Border.all(color: AppColors.border),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              display,
              style: arabicLargeTextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w400,
                color: AppColors.primary,
              ),
              textScaler: LessonTextScale.arabicLargeOf(context),
              textDirection: TextDirection.rtl,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: kidsUiTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
