import 'dart:async';
import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/audio/lesson_audio_cache.dart';
import '../../../core/feedback/audio_volume_binding.dart';
import '../../../core/feedback/ui_feedback.dart';
import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/skeletons/lesson_content_skeleton.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../../../shared/widgets/lesson_text_scale.dart';
import '../../../theme/kids_ui.dart';
import '../../recitation/data/on_device_whisper_service.dart';
import '../../recitation/data/recitation_audio_recorder.dart';
import '../../recitation/data/recitation_providers.dart';
import '../../recitation/data/recitation_repository.dart';
import '../../recitation/domain/models/recitation_check_result.dart';
import '../../recitation/domain/recitation_exceptions.dart';
import '../../recitation/presentation/model_download_sheet.dart';
import '../domain/models/ayah.dart';
import '../domain/models/lesson.dart';
import '../domain/models/quiz_question.dart';
import 'providers/lesson_detail.dart';
import 'quiz_screen.dart';
import 'widgets/listen_again_checkpoint.dart';
import 'widgets/micro_quiz_prompt.dart';
import 'widgets/surah_audio_dock.dart';
import 'widgets/surah_ayah_card.dart';
import 'widgets/surah_lesson_style.dart';
import 'widgets/surah_star_progress.dart';

String _ayahCountLabel(int count) {
  if (count <= 0) {
    return 'Нет аятов';
  }
  final mod10 = count % 10;
  final mod100 = count % 100;
  if (mod10 == 1 && mod100 != 11) {
    return '$count аят';
  }
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return '$count аята';
  }
  return '$count аятов';
}

/// Экран изучения суры: караоке-карточки, эталонный чтец и проверка чтения.
///
/// Воспроизведение — [just_audio] по клипам аятов. Чтение ребёнка пишется
/// через [RecitationAudioRecorder], распознаётся [OnDeviceWhisperService]
/// и сверяется с Laravel `POST /api/v1/recitation/check`.
class SurahLessonScreen extends ConsumerStatefulWidget {
  /// Создаёт экран для урока [lessonId] профиля [childId].
  const SurahLessonScreen({
    required this.childId,
    required this.lessonId,
    super.key,
  });

  /// Идентификатор профиля ребёнка из маршрута.
  final String childId;

  /// Идентификатор урока из маршрута.
  final String lessonId;

  @override
  ConsumerState<SurahLessonScreen> createState() => _SurahLessonScreenState();
}

class _SurahLessonScreenState extends ConsumerState<SurahLessonScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _ayahKeys = {};
  late final ConfettiController _confetti;

  StreamSubscription<PlayerState>? _playerStateSub;

  /// Индекс текущего активного аята (караоке).
  int _currentIndex = 0;

  /// Эталонное аудио играет.
  bool _isPlaying = false;

  /// Зацикливать текущий аят вместо авто-перехода.
  bool _isLooping = false;

  /// Скорость эталона: 1.0 или 0.75.
  double _playbackSpeed = 1.0;

  /// Режим «Прятки»: скрывает текст неактивных аятов.
  bool _isHideMode = false;

  /// Индексы прослушанных или верно прочитанных аятов.
  final Set<int> _learnedAyahs = <int>{};

  /// Запись с микрофона.
  bool _isRecording = false;

  /// Локальный Whisper обрабатывает файл.
  bool _isEvaluating = false;

  /// Результаты проверки чтения по индексу аята.
  final Map<int, RecitationCheckResult> _recitationResults = {};

  /// Аят, с которым сейчас работает микрофон.
  int? _activeMicIndex;

  /// Удержание микрофона (не путать с коротким тапом).
  bool _holdRecording = false;

  /// Ждём [ProcessingState.completed], чтобы не обработать его дважды.
  bool _awaitingCompletion = false;

  String? _loadedSingleAudioKey;
  bool _isSaving = false;
  bool _microActionDone = false;

  RecitationAudioRecorder get _recorder =>
      ref.read(recitationAudioRecorderProvider);

  OnDeviceWhisperService get _whisper =>
      ref.read(onDeviceWhisperServiceProvider);

  RecitationRepository get _repository =>
      ref.read(recitationRepositoryProvider);

  List<Ayah> get _ayahs {
    final lesson = ref.read(lessonDetailProvider(widget.lessonId)).valueOrNull;
    return lesson?.content.ayahs ?? const <Ayah>[];
  }

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(
      duration: const Duration(milliseconds: 1200),
    );
    bindAudioPlayerVolume(ref, _audioPlayer);
    _playerStateSub = _audioPlayer.playerStateStream.listen(_onPlayerState);
  }

  void _onPlayerState(PlayerState state) {
    if (!mounted) {
      return;
    }
    final playing =
        state.playing &&
        state.processingState != ProcessingState.completed &&
        state.processingState != ProcessingState.idle;
    if (playing != _isPlaying) {
      setState(() => _isPlaying = playing);
    }
    if (_awaitingCompletion &&
        state.processingState == ProcessingState.completed) {
      _awaitingCompletion = false;
      unawaited(_onPlaybackCompleted());
    }
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    if (_isRecording) {
      unawaited(_recorder.cancel());
    }
    _confetti.dispose();
    _scrollController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  GlobalKey _keyForAyah(int index) {
    return _ayahKeys.putIfAbsent(index, GlobalKey.new);
  }

  /// Плавно прокручивает список к карточке [index].
  void _scrollToAyah(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _ayahKeys[index]?.currentContext;
      if (target == null || !mounted) {
        return;
      }
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOut,
        alignment: 0.18,
      );
    });
  }

  Future<AudioSource> _sourceForAyah(Ayah ayah) {
    return ref
        .read(lessonAudioCacheProvider)
        .sourceFor(
          ayah.audioFile,
          startMs: ayah.audioStartMs,
          endMs: ayah.audioEndMs,
        );
  }

  String _audioKeyForAyah(Ayah ayah) =>
      '${LessonAudioCache.resolveUrl(ayah.audioFile)}:${ayah.audioStartMs}:${ayah.audioEndMs}';

  void _markLearned(int index) {
    if (_learnedAyahs.contains(index)) {
      return;
    }
    setState(() => _learnedAyahs.add(index));
  }

  void _selectAyah(int index, {bool playIfWasPlaying = false}) {
    if (index < 0 || index >= _ayahs.length) {
      return;
    }
    final wasPlaying = _isPlaying;
    setState(() => _currentIndex = index);
    _scrollToAyah(index);
    if (playIfWasPlaying && wasPlaying) {
      unawaited(_playAyahAt(index, fromStart: true));
    }
  }

  Future<void> _stopAudio() async {
    _awaitingCompletion = false;
    try {
      await _audioPlayer.stop();
    } on Object {
      // Плеер мог быть уже остановлен.
    }
    if (mounted) {
      setState(() => _isPlaying = false);
    }
  }

  Future<void> _togglePlayPause() async {
    if (_isRecording || _isEvaluating) {
      return;
    }
    if (_isPlaying) {
      _awaitingCompletion = false;
      await _audioPlayer.pause();
      return;
    }
    await _playAyahAt(_currentIndex, fromStart: false);
  }

  /// Воспроизводит эталон аята [index].
  ///
  /// [fromStart] = false позволяет продолжить с паузы, если клип уже загружен.
  Future<void> _playAyahAt(int index, {required bool fromStart}) async {
    final ayahs = _ayahs;
    if (index < 0 || index >= ayahs.length) {
      return;
    }
    final ayah = ayahs[index];
    if (ayah.audioFile.isEmpty) {
      setState(() => _currentIndex = index);
      _scrollToAyah(index);
      return;
    }

    try {
      setState(() => _currentIndex = index);
      _scrollToAyah(index);
      await _audioPlayer.setSpeed(_playbackSpeed);
      final audioKey = _audioKeyForAyah(ayah);
      final sameClip = _loadedSingleAudioKey == audioKey;
      final canResume =
          !fromStart &&
          sameClip &&
          _audioPlayer.processingState != ProcessingState.completed &&
          _audioPlayer.processingState != ProcessingState.idle;
      if (canResume) {
        _awaitingCompletion = true;
        await _audioPlayer.play();
        return;
      }
      if (!sameClip) {
        await _audioPlayer.setAudioSource(await _sourceForAyah(ayah));
        _loadedSingleAudioKey = audioKey;
      } else {
        await _audioPlayer.seek(Duration.zero);
      }
      _awaitingCompletion = true;
      await _audioPlayer.play();
    } on Exception {
      _awaitingCompletion = false;
      if (!mounted) {
        return;
      }
      setState(() => _isPlaying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось воспроизвести аудио')),
      );
    }
  }

  Future<void> _onPlaybackCompleted() async {
    _markLearned(_currentIndex);
    if (!mounted) {
      return;
    }
    if (_isLooping) {
      await _playAyahAt(_currentIndex, fromStart: true);
      return;
    }
    final next = _currentIndex + 1;
    if (next < _ayahs.length) {
      await _playAyahAt(next, fromStart: true);
      return;
    }
    if (mounted) {
      setState(() => _isPlaying = false);
    }
  }

  void _toggleLoop() {
    ref.read(uiFeedbackProvider).buttonTap();
    setState(() => _isLooping = !_isLooping);
  }

  void _toggleSpeed() {
    ref.read(uiFeedbackProvider).buttonTap();
    final next = _playbackSpeed == 1.0 ? 0.75 : 1.0;
    setState(() => _playbackSpeed = next);
    unawaited(_audioPlayer.setSpeed(next));
  }

  void _toggleHideMode() {
    ref.read(uiFeedbackProvider).buttonTap();
    setState(() => _isHideMode = !_isHideMode);
  }

  Future<void> _onMicTap(int index, Ayah ayah) async {
    if (_isEvaluating) {
      return;
    }
    if (_isRecording) {
      if (_activeMicIndex == index && !_holdRecording) {
        await _finishRecording(index, ayah);
      }
      return;
    }
    await _ensureModelAndStart(index);
  }

  Future<void> _onMicLongPressStart(int index, Ayah ayah) async {
    if (_isEvaluating || _isRecording) {
      return;
    }
    _holdRecording = true;
    await _ensureModelAndStart(index);
  }

  Future<void> _onMicLongPressEnd(int index, Ayah ayah) async {
    if (!_holdRecording) {
      return;
    }
    _holdRecording = false;
    if (_isRecording && _activeMicIndex == index) {
      await _finishRecording(index, ayah);
    }
  }

  Future<void> _ensureModelAndStart(int index) async {
    if (kIsWeb) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Проверка чтения работает на телефоне, не в браузере'),
        ),
      );
      return;
    }

    final ready = await ensureQuranModelDownloaded(context, ref);
    if (!ready || !mounted) {
      _holdRecording = false;
      return;
    }
    await _startRecording(index);
  }

  Future<void> _startRecording(int index) async {
    try {
      await _stopAudio();
      await _recorder.start();
      if (!mounted) {
        return;
      }
      setState(() {
        _isRecording = true;
        _activeMicIndex = index;
        _currentIndex = index;
      });
    } on RecitationException catch (error) {
      _holdRecording = false;
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.userMessage)));
    }
  }

  Future<void> _finishRecording(int index, Ayah ayah) async {
    setState(() {
      _isRecording = false;
      _isEvaluating = true;
      _activeMicIndex = index;
    });
    try {
      final path = await _recorder.stop();
      if (path == null || path.isEmpty) {
        throw const RecitationException(RecitationFailureKind.emptyTranscript);
      }
      final transcript = await _whisper.transcribe(path);
      final result = await _repository.check(
        ayahId: ayah.id,
        transcribedText: transcript,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _recitationResults[index] = result;
        _isEvaluating = false;
        _activeMicIndex = null;
      });
      if (result.overallCorrect) {
        _markLearned(index);
        _confetti.play();
        unawaited(
          ref.read(uiFeedbackProvider).quizAnswerSelected(isCorrect: true),
        );
      }
    } on RecitationException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isEvaluating = false;
        _activeMicIndex = null;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.userMessage)));
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _isEvaluating = false;
        _activeMicIndex = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            const RecitationException(RecitationFailureKind.api).userMessage,
          ),
        ),
      );
    }
  }

  /// Сохраняет прогресс (со звёздами по квизу) и показывает диалог результата.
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
      final endQuestions = micro != null && _microActionDone
          ? questions.where((q) => q.id != micro.id).toList()
          : questions;
      await completeLessonWithOptionalQuiz(
        context: context,
        ref: ref,
        childId: widget.childId,
        lessonId: widget.lessonId,
        questions: endQuestions,
        hadMicroAction: _microActionDone,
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

  QuizQuestion? _firstPlayableQuiz(Lesson lesson) {
    final questions = lesson.content.quizQuestions ?? const <QuizQuestion>[];
    for (final q in questions) {
      if (q.isPlayable && !q.isDragMatch) {
        return q;
      }
    }
    return null;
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
            final ayahs = lesson.content.ayahs ?? const <Ayah>[];
            final microQuiz = _firstPlayableQuiz(lesson);
            final currentHasAudio =
                ayahs.isNotEmpty &&
                _currentIndex >= 0 &&
                _currentIndex < ayahs.length &&
                ayahs[_currentIndex].audioFile.isNotEmpty;

            return Stack(
              children: [
                Column(
                  children: [
                    LessonTopBar(
                      title: lesson.title,
                      subtitle: _ayahCountLabel(ayahs.length),
                      trailing: ayahs.isEmpty
                          ? null
                          : KidsIconButton(
                              key: const ValueKey('hide_mode_toggle'),
                              icon: _isHideMode
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_rounded,
                              onPressed: _toggleHideMode,
                              size: 44,
                              color: _isHideMode
                                  ? SurahLessonColors.karaokeFill
                                  : SurahLessonColors.accentSoft,
                              iconColor: SurahLessonColors.accent,
                              borderColor: _isHideMode
                                  ? SurahLessonColors.karaokeBorder
                                  : SurahLessonColors.accentBorder,
                            ),
                    ),
                    if (ayahs.isNotEmpty)
                      SurahStarProgress(
                        key: const ValueKey('surah_star_progress'),
                        total: ayahs.length,
                        learnedAyahs: _learnedAyahs,
                        currentIndex: _currentIndex,
                      ),
                    Expanded(
                      child: _SurahLessonBody(
                        lesson: lesson,
                        scrollController: _scrollController,
                        ayahKeyBuilder: _keyForAyah,
                        currentIndex: _currentIndex,
                        isHideMode: _isHideMode,
                        learnedAyahs: _learnedAyahs,
                        recitationResults: _recitationResults,
                        recordingIndex: _isRecording ? _activeMicIndex : null,
                        evaluatingIndex: _isEvaluating ? _activeMicIndex : null,
                        isSaving: _isSaving,
                        microActionDone: _microActionDone,
                        microQuiz: microQuiz,
                        onSelectAyah: (index) => _selectAyah(index),
                        onMicTap: _onMicTap,
                        onMicLongPressStart: _onMicLongPressStart,
                        onMicLongPressEnd: _onMicLongPressEnd,
                        onPlayAgain: () {
                          if (ayahs.isEmpty) {
                            return;
                          }
                          unawaited(_playAyahAt(0, fromStart: true));
                        },
                        onMicroActionCompleted: () {
                          setState(() => _microActionDone = true);
                        },
                        onComplete: () => _completeLesson(lesson),
                      ),
                    ),
                    if (ayahs.isNotEmpty)
                      SurahAudioDock(
                        isPlaying: _isPlaying,
                        isLooping: _isLooping,
                        playbackSpeed: _playbackSpeed,
                        canPlay: currentHasAudio && !_isRecording,
                        canGoPrevious: _currentIndex > 0,
                        canGoNext: _currentIndex < ayahs.length - 1,
                        onPrevious: () => _selectAyah(
                          _currentIndex - 1,
                          playIfWasPlaying: true,
                        ),
                        onNext: () => _selectAyah(
                          _currentIndex + 1,
                          playIfWasPlaying: true,
                        ),
                        onPlayPause: () => unawaited(_togglePlayPause()),
                        onToggleLoop: _toggleLoop,
                        onToggleSpeed: _toggleSpeed,
                      ),
                  ],
                ),
                IgnorePointer(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConfettiWidget(
                      confettiController: _confetti,
                      blastDirection: -pi / 2,
                      blastDirectionality: BlastDirectionality.explosive,
                      emissionFrequency: 0.06,
                      numberOfParticles: 16,
                      maxBlastForce: 22,
                      minBlastForce: 8,
                      gravity: 0.22,
                      colors: [
                        AppColors.secondary,
                        AppColors.success,
                        SurahLessonColors.starGold,
                        AppColors.primary,
                      ],
                    ),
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

class _SurahLessonBody extends StatelessWidget {
  const _SurahLessonBody({
    required this.lesson,
    required this.scrollController,
    required this.ayahKeyBuilder,
    required this.currentIndex,
    required this.isHideMode,
    required this.learnedAyahs,
    required this.recitationResults,
    required this.recordingIndex,
    required this.evaluatingIndex,
    required this.isSaving,
    required this.microActionDone,
    required this.microQuiz,
    required this.onSelectAyah,
    required this.onMicTap,
    required this.onMicLongPressStart,
    required this.onMicLongPressEnd,
    required this.onPlayAgain,
    required this.onMicroActionCompleted,
    required this.onComplete,
  });

  final Lesson lesson;
  final ScrollController scrollController;
  final GlobalKey Function(int index) ayahKeyBuilder;
  final int currentIndex;
  final bool isHideMode;
  final Set<int> learnedAyahs;
  final Map<int, RecitationCheckResult> recitationResults;
  final int? recordingIndex;
  final int? evaluatingIndex;
  final bool isSaving;
  final bool microActionDone;
  final QuizQuestion? microQuiz;
  final ValueChanged<int> onSelectAyah;
  final void Function(int index, Ayah ayah) onMicTap;
  final void Function(int index, Ayah ayah) onMicLongPressStart;
  final void Function(int index, Ayah ayah) onMicLongPressEnd;
  final VoidCallback onPlayAgain;
  final VoidCallback onMicroActionCompleted;
  final VoidCallback onComplete;

  static const _basmalah = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';

  @override
  Widget build(BuildContext context) {
    final ayahs = lesson.content.ayahs ?? const <Ayah>[];

    if (ayahs.isEmpty) {
      return Center(
        child: Text(
          'В этом уроке пока нет аятов',
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 16,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    final hasAudio = ayahs.any((a) => a.audioFile.isNotEmpty);

    return ColoredBox(
      color: SurahLessonColors.page.withValues(alpha: 0.55),
      child: Column(
        children: [
          Expanded(
            child: ListView.separated(
              controller: scrollController,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
              itemCount: ayahs.length + 2,
              separatorBuilder: (_, index) =>
                  SizedBox(height: index == 0 ? 16 : 14),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return const _BasmalahBanner(text: _basmalah);
                }
                if (index == ayahs.length + 1) {
                  if (microActionDone) {
                    return const SizedBox.shrink();
                  }
                  if (microQuiz != null) {
                    return MicroQuizPrompt(
                      question: microQuiz!,
                      title: 'О чём это',
                      onCompleted: onMicroActionCompleted,
                    );
                  }
                  return ListenAgainCheckpoint(
                    hasAudio: hasAudio,
                    onPlayAgain: onPlayAgain,
                    onCompleted: onMicroActionCompleted,
                  );
                }
                final ayahIndex = index - 1;
                final ayah = ayahs[ayahIndex];
                return KeyedSubtree(
                  key: ayahKeyBuilder(ayahIndex),
                  child: SurahAyahCard(
                    ayah: ayah,
                    isActive: currentIndex == ayahIndex,
                    isHideMode: isHideMode,
                    isRecording: recordingIndex == ayahIndex,
                    isEvaluating: evaluatingIndex == ayahIndex,
                    isLearned: learnedAyahs.contains(ayahIndex),
                    recitationResult: recitationResults[ayahIndex],
                    onSelect: () => onSelectAyah(ayahIndex),
                    onMicTap: () => onMicTap(ayahIndex, ayah),
                    onMicLongPressStart: () =>
                        onMicLongPressStart(ayahIndex, ayah),
                    onMicLongPressEnd: () => onMicLongPressEnd(ayahIndex, ayah),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: KidsButton(
              label: 'Страница прочитана',
              onPressed: isSaving || !microActionDone ? null : onComplete,
              isLoading: isSaving,
              color: SurahLessonColors.accent,
              height: 56,
              fontSize: 17,
            ),
          ),
        ],
      ),
    );
  }
}

/// Открывающая «страница» с басмалой.
class _BasmalahBanner extends StatelessWidget {
  const _BasmalahBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        color: SurahLessonColors.page,
        borderRadius: BorderRadius.circular(AppRadius.kidsCard),
        border: Border.all(color: SurahLessonColors.accentBorder),
        boxShadow: [
          BoxShadow(
            color: SurahLessonColors.accent.withValues(alpha: 0.1),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.menu_book_rounded,
            size: 32,
            color: SurahLessonColors.accent.withValues(alpha: 0.75),
          ),
          const SizedBox(height: 12),
          Text(
            text,
            style: arabicTextStyle(
              fontSize: 24,
              color: SurahLessonColors.accent,
            ),
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 10),
          Text(
            'Открой страницу спокойно и внимательно',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
