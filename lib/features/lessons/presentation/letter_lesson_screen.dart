import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/config/env.dart';
import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/skeletons/lesson_content_skeleton.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../domain/models/letter.dart';
import '../domain/models/lesson.dart';
import '../domain/models/quiz_question.dart';
import 'providers/lesson_detail.dart';
import 'quiz_screen.dart';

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

  /// Собирает абсолютный URL аудио из относительного пути API.
  String _audioUrl(String audioFile) {
    if (audioFile.startsWith('http://') || audioFile.startsWith('https://')) {
      return audioFile;
    }
    final path = audioFile.startsWith('/') ? audioFile.substring(1) : audioFile;
    return '${Env.mediaBaseUrl}/$path';
  }

  Future<void> _playAudio(String audioFile) async {
    if (audioFile.isEmpty) {
      return;
    }
    try {
      await _audioPlayer.stop();
      await _audioPlayer.setUrl(_audioUrl(audioFile));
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

  Future<void> _goNext(Lesson lesson, int letterCount) async {
    if (_currentIndex >= letterCount - 1) {
      await _completeLesson(lesson);
      return;
    }
    await _pageController.nextPage(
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
          final progress = letterCount > 0
              ? (currentIndex) => (currentIndex + 1) / letterCount
              : (_) => 0.0;

          return Column(
            children: [
              LessonTopBar(
                title: letters.isNotEmpty && _currentIndex < letters.length
                    ? letters[_currentIndex].nameRu
                    : lesson.title,
                subtitle: letterCount > 0
                    ? 'Урок ${_currentIndex + 1} из $letterCount'
                    : null,
                trailing: letterCount > 0
                    ? _LessonProgressBar(progress: progress(_currentIndex))
                    : null,
              ),
              Expanded(
                child: _LetterLessonBody(
                  lesson: lesson,
                  pageController: _pageController,
                  currentIndex: _currentIndex,
                  isSaving: _isSaving,
                  isPlaying: _isPlaying,
                  onPageChanged: (index) =>
                      setState(() => _currentIndex = index),
                  onPlayAudio: _playAudio,
                  onNext: () => _goNext(lesson, letterCount),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Тонкая полоска прогресса урока (60×5).
class _LessonProgressBar extends StatelessWidget {
  const _LessonProgressBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      height: 5,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: ColoredBox(
          color: AppColors.primaryLight,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: progress.clamp(0.0, 1.0),
              child: const ColoredBox(color: AppColors.primary),
            ),
          ),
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
    required this.onPageChanged,
    required this.onPlayAudio,
    required this.onNext,
  });

  final Lesson lesson;
  final PageController pageController;
  final int currentIndex;
  final bool isSaving;
  final bool isPlaying;
  final ValueChanged<int> onPageChanged;
  final Future<void> Function(String audioFile) onPlayAudio;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final letters = lesson.content.letters ?? const <Letter>[];

    if (letters.isEmpty) {
      return Center(
        child: Text(
          'В этом уроке пока нет букв',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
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
            itemBuilder: (context, index) {
              return _LetterPage(
                letter: letters[index],
                isPlaying: isPlaying && currentIndex == index,
                onPlayAudio: onPlayAudio,
              );
            },
          ),
        ),
        _LetterBottomBar(
          label: isLast ? 'Завершить урок' : 'Далее',
          onPressed: isSaving ? null : onNext,
          isLoading: isSaving && isLast,
        ),
      ],
    );
  }
}

/// Нижняя панель с кнопкой «Далее» / «Завершить урок».
class _LetterBottomBar extends StatelessWidget {
  const _LetterBottomBar({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.primary.withValues(alpha: 0.08)),
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: isLoading ? null : onPressed,
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: Center(
                  child: isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          label,
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LetterPage extends StatelessWidget {
  const _LetterPage({
    required this.letter,
    required this.isPlaying,
    required this.onPlayAudio,
  });

  final Letter letter;
  final bool isPlaying;
  final Future<void> Function(String audioFile) onPlayAudio;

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
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.primaryLight, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  blurRadius: 24,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    mainLetter,
                    style: arabicLargeTextStyle(
                      fontSize: 120,
                      color: AppColors.primary,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    letter.nameRu,
                    style: GoogleFonts.nunito(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'ФОРМЫ НАПИСАНИЯ',
            style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.35,
            children: [
              for (final (label, key) in _formLabels)
                _FormCard(label: label, value: _formValue(key)),
            ],
          ),
          const SizedBox(height: 20),
          Center(
            child: LessonAudioFab(
              isPlaying: isPlaying,
              onPressed: letter.audioFile.isEmpty
                  ? null
                  : () => onPlayAudio(letter.audioFile),
            ),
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

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              display,
              style: arabicLargeTextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w400,
                color: AppColors.primary,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
