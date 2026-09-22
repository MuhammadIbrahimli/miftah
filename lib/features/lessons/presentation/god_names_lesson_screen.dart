import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/audio/lesson_audio_cache.dart';
import '../../../core/feedback/audio_volume_binding.dart';
import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/module_colors.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../../../shared/widgets/lesson_text_scale.dart';
import '../../../shared/widgets/skeletons/lesson_content_skeleton.dart';
import '../../../theme/kids_ui.dart';
import '../../progress/presentation/providers/progress.dart';
import '../domain/models/god_name.dart';
import '../domain/models/lesson.dart';
import '../domain/models/quiz_question.dart';
import 'providers/lesson_detail.dart';
import 'quiz_screen.dart';
import 'widgets/listen_again_checkpoint.dart';
import 'widgets/micro_quiz_prompt.dart';

abstract final class _GodNamesLessonColors {
  static const Color accent = ModuleColors.godNamesAccent;
  static const Color accentSoft = ModuleColors.godNamesBg;
  static const Color accentBorder = ModuleColors.godNamesBorder;
  static Color get page => AppColors.background;
}

enum _AudioKind { original, translation }

String _godNamesCountLabel(int count) {
  if (count <= 0) return 'Нет имён';
  if (count == 1) return '1 имя';
  final mod10 = count % 10;
  final mod100 = count % 100;
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return '$count имени';
  }
  return '$count имён';
}

/// Урок об Именах Аллаха как последовательность спокойных страниц книги.
class GodNamesLessonScreen extends ConsumerStatefulWidget {
  const GodNamesLessonScreen({
    required this.childId,
    required this.lessonId,
    super.key,
  });

  final String childId;
  final String lessonId;

  @override
  ConsumerState<GodNamesLessonScreen> createState() =>
      _GodNamesLessonScreenState();
}

class _GodNamesLessonScreenState extends ConsumerState<GodNamesLessonScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final PageController _pageController = PageController();
  final Set<int> _openedMeanings = <int>{};
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<int?>? _currentIndexSub;

  List<int> _playlistIndexes = const [];
  int _currentPage = 0;
  int? _highlightedIndex;
  String? _playingNameId;
  _AudioKind? _playingKind;
  String? _loadedSingleAudioUrl;
  bool _isPlayingAll = false;
  bool _isPlaying = false;
  bool _isSaving = false;
  bool _microActionDone = false;

  @override
  void initState() {
    super.initState();
    bindAudioPlayerVolume(ref, _audioPlayer);
    _playerStateSub = _audioPlayer.playerStateStream.listen((state) {
      final playing =
          state.playing &&
          state.processingState != ProcessingState.completed &&
          state.processingState != ProcessingState.idle;
      if (!mounted || playing == _isPlaying) return;
      setState(() {
        _isPlaying = playing;
        if (!playing) {
          _playingNameId = null;
          _playingKind = null;
          _isPlayingAll = false;
          _playlistIndexes = const [];
        }
      });
    });
    _currentIndexSub = _audioPlayer.currentIndexStream.listen((playlistIndex) {
      if (!_isPlayingAll || playlistIndex == null || !mounted) return;
      if (playlistIndex < 0 || playlistIndex >= _playlistIndexes.length) return;
      final nameIndex = _playlistIndexes[playlistIndex];
      if (nameIndex == _highlightedIndex) return;
      setState(() {
        _highlightedIndex = nameIndex;
        _playingNameId = null;
        _playingKind = _AudioKind.original;
      });
      _goToPage(nameIndex);
    });
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    _currentIndexSub?.cancel();
    _pageController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    if (!_pageController.hasClients) return;
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<AudioSource> _sourceFor(String audioFile) {
    return ref.read(lessonAudioCacheProvider).sourceFor(audioFile);
  }

  String _fileFor(GodName name, _AudioKind kind) => switch (kind) {
    _AudioKind.original => name.audioFile,
    _AudioKind.translation => name.translationAudioFile,
  };

  Future<void> _toggleNameAudio(
    GodName name,
    int index,
    _AudioKind kind,
  ) async {
    final audioFile = _fileFor(name, kind);
    if (audioFile.isEmpty) return;
    if (_playingNameId == name.id && _playingKind == kind && !_isPlayingAll) {
      await _stopAudio();
      return;
    }
    try {
      await _audioPlayer.stop();
      if (!mounted) return;
      setState(() {
        _playingNameId = name.id;
        _playingKind = kind;
        _highlightedIndex = index;
        _isPlayingAll = false;
        _playlistIndexes = const [];
      });
      final audioUrl = LessonAudioCache.resolveUrl(audioFile);
      if (_loadedSingleAudioUrl != audioUrl) {
        await _audioPlayer.setAudioSource(await _sourceFor(audioFile));
        _loadedSingleAudioUrl = audioUrl;
      } else {
        await _audioPlayer.seek(Duration.zero);
      }
      await _audioPlayer.play();
    } on Exception {
      if (!mounted) return;
      setState(() {
        _playingNameId = null;
        _playingKind = null;
        _highlightedIndex = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось воспроизвести аудио')),
      );
    }
  }

  Future<void> _togglePlayAll(List<GodName> names) async {
    if (_isPlayingAll) {
      await _stopAudio();
      return;
    }
    final withAudio = <({int index, GodName name})>[
      for (var i = 0; i < names.length; i++)
        if (names[i].audioFile.isNotEmpty) (index: i, name: names[i]),
    ];
    if (withAudio.isEmpty) return;
    try {
      await _audioPlayer.stop();
      if (!mounted) return;
      setState(() {
        _isPlayingAll = true;
        _playingNameId = null;
        _playingKind = _AudioKind.original;
        _highlightedIndex = withAudio.first.index;
        _playlistIndexes = withAudio.map((entry) => entry.index).toList();
      });
      _goToPage(withAudio.first.index);
      _loadedSingleAudioUrl = null;
      await _audioPlayer.setAudioSource(
        ConcatenatingAudioSource(
          children: [
            for (final entry in withAudio) await _sourceFor(entry.name.audioFile),
          ],
        ),
      );
      await _audioPlayer.play();
    } on Exception {
      if (!mounted) return;
      setState(() {
        _isPlayingAll = false;
        _highlightedIndex = null;
        _playlistIndexes = const [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось воспроизвести аудио')),
      );
    }
  }

  Future<void> _stopAudio() async {
    await _audioPlayer.stop();
    if (!mounted) return;
    setState(() {
      _isPlaying = false;
      _isPlayingAll = false;
      _playingNameId = null;
      _playingKind = null;
      _highlightedIndex = null;
      _playlistIndexes = const [];
    });
  }

  Future<void> _completeLesson(Lesson lesson) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await _audioPlayer.stop();
      if (!mounted) return;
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
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(ErrorMessageMapper.map(error))));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  QuizQuestion? _firstPlayableQuiz(Lesson lesson) {
    for (final question in lesson.content.quizQuestions ?? const <QuizQuestion>[]) {
      if (question.isPlayable && !question.isDragMatch) return question;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final lessonAsync = ref.watch(lessonDetailProvider(widget.lessonId));
    final progressAsync = ref.watch(progressProvider(widget.childId));
    final isFirstPass = progressAsync.maybeWhen(
      data: (progress) => !progress.any(
        (entry) => entry.lessonId == widget.lessonId && entry.completed,
      ),
      orElse: () => true,
    );
    return LessonTextScale(
      child: Scaffold(
        backgroundColor: _GodNamesLessonColors.page,
        body: lessonAsync.when(
          loading: () => const LessonContentSkeleton(),
          error: (error, _) => ErrorView(
            message: ErrorMessageMapper.map(error),
            onRetry: () => ref
                .read(lessonDetailProvider(widget.lessonId).notifier)
                .refresh(),
          ),
          data: (lesson) {
            final names = lesson.content.godNames ?? const <GodName>[];
            final hasPlaylist = names.any((name) => name.audioFile.isNotEmpty);
            final visibleStep = _currentPage >= names.length
                ? names.length
                : _currentPage + 1;
            return Column(
              children: [
                LessonTopBar(
                  title: lesson.title.isEmpty ? 'Имена Аллаха' : lesson.title,
                  subtitle: names.isEmpty
                      ? 'Нет имён'
                      : _currentPage >= names.length
                      ? 'Разворот главы'
                      : 'Страница $visibleStep из ${names.length}',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (names.isNotEmpty)
                        KidsStepProgress(
                          current: visibleStep,
                          total: names.length,
                          width: 72,
                          height: 11,
                          segmented: false,
                          showLabel: false,
                          activeColor: _GodNamesLessonColors.accent,
                          trackColor: _GodNamesLessonColors.accentSoft,
                        ),
                      if (hasPlaylist) ...[
                        const SizedBox(width: 8),
                        LessonAudioFab(
                          size: 44,
                          isPlaying: _isPlayingAll,
                          icon: Icons.play_arrow_rounded,
                          onPressed: () => _togglePlayAll(names),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: names.isEmpty
                      ? const Center(child: _GodNamesEmptyState())
                      : _GodNamesBook(
                          names: names,
                          pageController: _pageController,
                          lockPageTurns: isFirstPass,
                          openedMeanings: _openedMeanings,
                          highlightedIndex: _highlightedIndex,
                          playingNameId: _playingNameId,
                          playingKind: _playingKind,
                          isPlayingAll: _isPlayingAll,
                          microQuiz: _firstPlayableQuiz(lesson),
                          microActionDone: _microActionDone,
                          onPageChanged: (page) {
                            setState(() {
                              _currentPage = page;
                            });
                          },
                          onRevealMeaning: (index) {
                            setState(() => _openedMeanings.add(index));
                          },
                          onToggleName: _toggleNameAudio,
                          onPlayAgain: () => unawaited(_togglePlayAll(names)),
                          onMicroActionCompleted: () {
                            setState(() => _microActionDone = true);
                          },
                        ),
                ),
                if (names.isNotEmpty)
                  _GodNamesBottomAction(
                    isRecap: _currentPage >= names.length,
                    isSaving: _isSaving,
                    isReadyToComplete: _microActionDone,
                    isNextLocked:
                        isFirstPass &&
                        _currentPage < names.length &&
                        !_openedMeanings.contains(_currentPage),
                    onNext: () => _goToPage(_currentPage + 1),
                    onComplete: () => _completeLesson(lesson),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GodNamesBook extends StatelessWidget {
  const _GodNamesBook({
    required this.names,
    required this.pageController,
    required this.lockPageTurns,
    required this.openedMeanings,
    required this.highlightedIndex,
    required this.playingNameId,
    required this.playingKind,
    required this.isPlayingAll,
    required this.microQuiz,
    required this.microActionDone,
    required this.onPageChanged,
    required this.onRevealMeaning,
    required this.onToggleName,
    required this.onPlayAgain,
    required this.onMicroActionCompleted,
  });

  final List<GodName> names;
  final PageController pageController;
  final bool lockPageTurns;
  final Set<int> openedMeanings;
  final int? highlightedIndex;
  final String? playingNameId;
  final _AudioKind? playingKind;
  final bool isPlayingAll;
  final QuizQuestion? microQuiz;
  final bool microActionDone;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onRevealMeaning;
  final void Function(GodName name, int index, _AudioKind kind) onToggleName;
  final VoidCallback onPlayAgain;
  final VoidCallback onMicroActionCompleted;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _GodNamesLessonColors.accentSoft.withValues(alpha: 0.28),
      child: PageView.builder(
        key: const ValueKey('god-names-pages'),
        controller: pageController,
        physics: lockPageTurns
            ? const NeverScrollableScrollPhysics()
            : const PageScrollPhysics(),
        itemCount: names.length + 1,
        onPageChanged: onPageChanged,
        itemBuilder: (context, index) {
          if (index == names.length) {
            return _GodNamesRecapPage(
              names: names,
              microQuiz: microQuiz,
              microActionDone: microActionDone,
              hasAudio: names.any((name) => name.audioFile.isNotEmpty),
              onPlayAgain: onPlayAgain,
              onMicroActionCompleted: onMicroActionCompleted,
            );
          }
          final name = names[index];
          return _GodNamePage(
            index: index,
            total: names.length,
            name: name,
            meaningOpened: openedMeanings.contains(index),
            isOriginalPlaying:
                (playingNameId == name.id &&
                    playingKind == _AudioKind.original) ||
                (isPlayingAll && highlightedIndex == index),
            isTranslationPlaying:
                playingNameId == name.id && playingKind == _AudioKind.translation,
            onRevealMeaning: () => onRevealMeaning(index),
            onToggleOriginal: name.audioFile.isEmpty
                ? null
                : () => onToggleName(name, index, _AudioKind.original),
            onToggleTranslation: name.translationAudioFile.isEmpty
                ? null
                : () => onToggleName(name, index, _AudioKind.translation),
          );
        },
      ),
    );
  }
}

class _GodNamePage extends StatelessWidget {
  const _GodNamePage({
    required this.index,
    required this.total,
    required this.name,
    required this.meaningOpened,
    required this.isOriginalPlaying,
    required this.isTranslationPlaying,
    required this.onRevealMeaning,
    required this.onToggleOriginal,
    required this.onToggleTranslation,
  });

  final int index;
  final int total;
  final GodName name;
  final bool meaningOpened;
  final bool isOriginalPlaying;
  final bool isTranslationPlaying;
  final VoidCallback onRevealMeaning;
  final VoidCallback? onToggleOriginal;
  final VoidCallback? onToggleTranslation;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: ValueKey('god-name-page-${name.id}'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _GodNamesScene(index: index),
          const SizedBox(height: 18),
          _GodNamePaper(
            index: index,
            total: total,
            name: name,
            meaningOpened: meaningOpened,
            isOriginalPlaying: isOriginalPlaying,
            isTranslationPlaying: isTranslationPlaying,
            onRevealMeaning: onRevealMeaning,
            onToggleOriginal: onToggleOriginal,
            onToggleTranslation: onToggleTranslation,
          ),
          const SizedBox(height: 16),
          const _GentleRepeatHint(),
        ],
      ),
    );
  }
}

class _GodNamesScene extends StatelessWidget {
  const _GodNamesScene({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Иллюстрация страницы книги',
      image: true,
      child: SizedBox(
        height: 150,
        child: CustomPaint(
          painter: _GodNamesScenePainter(index),
          child: Align(
            alignment: Alignment.topLeft,
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                'Открываем страницу',
                style: kidsUiTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GodNamePaper extends StatelessWidget {
  const _GodNamePaper({
    required this.index,
    required this.total,
    required this.name,
    required this.meaningOpened,
    required this.isOriginalPlaying,
    required this.isTranslationPlaying,
    required this.onRevealMeaning,
    required this.onToggleOriginal,
    required this.onToggleTranslation,
  });

  final int index;
  final int total;
  final GodName name;
  final bool meaningOpened;
  final bool isOriginalPlaying;
  final bool isTranslationPlaying;
  final VoidCallback onRevealMeaning;
  final VoidCallback? onToggleOriginal;
  final VoidCallback? onToggleTranslation;

  @override
  Widget build(BuildContext context) {
    final literalTranslation = name.literalTranslationRu.isNotEmpty
        ? name.literalTranslationRu
        : name.translationRu;
    final explanation = name.explanationRu.isEmpty
        ? 'Объяснение для этой страницы появится после проверки редактором.'
        : name.explanationRu;
    return Container(
      decoration: BoxDecoration(
        color: _GodNamesLessonColors.page,
        borderRadius: BorderRadius.circular(AppRadius.kidsCard),
        border: Border.all(color: _GodNamesLessonColors.accentBorder),
        boxShadow: [
          BoxShadow(
            color: _GodNamesLessonColors.accent.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 19, 22, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'ИМЯ ${index + 1} ИЗ $total',
              style: kidsUiTextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: _GodNamesLessonColors.accent,
              ).copyWith(letterSpacing: 1.05),
            ),
            if (name.arabicText.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                name.arabicText,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: arabicTextStyle(
                  fontSize: 42,
                  color: _GodNamesLessonColors.accent,
                ).copyWith(height: 1.45),
              ),
            ],
            if (name.title.isNotEmpty) ...[
              const SizedBox(height: 7),
              Text(
                name.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Literata',
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
            if (literalTranslation.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                literalTranslation,
                textAlign: TextAlign.center,
                style: kidsUiTextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: 21),
            _NameAudioButton(
              key: ValueKey('god-name-audio-${name.id}'),
              isPlaying: isOriginalPlaying,
              onPressed: onToggleOriginal,
            ),
            const SizedBox(height: 18),
            _MeaningReveal(
              key: ValueKey('god-name-meaning-${name.id}'),
              meaningOpened: meaningOpened,
              meaning: explanation,
              isTranslationPlaying: isTranslationPlaying,
              onRevealMeaning: onRevealMeaning,
              onToggleTranslation: onToggleTranslation,
              translationAudioKey: ValueKey(
                'god-name-translation-audio-${name.id}',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NameAudioButton extends StatelessWidget {
  const _NameAudioButton({
    required this.isPlaying,
    required this.onPressed,
    super.key,
  });

  final bool isPlaying;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      label: isPlaying ? 'Остановить аудио имени' : 'Слушать имя',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppRadius.kidsCard),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 64,
            decoration: BoxDecoration(
              color: !enabled
                  ? AppColors.inputFill
                  : isPlaying
                  ? _GodNamesLessonColors.accent
                  : _GodNamesLessonColors.accentSoft,
              borderRadius: BorderRadius.circular(AppRadius.kidsCard),
              border: Border.all(
                color: isPlaying
                    ? _GodNamesLessonColors.accent
                    : _GodNamesLessonColors.accentBorder,
                width: 1.4,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded,
                  color: !enabled
                      ? AppColors.letterLocked
                      : isPlaying
                      ? AppColors.surface
                      : _GodNamesLessonColors.accent,
                ),
                const SizedBox(width: 9),
                Text(
                  !enabled
                      ? 'Аудио появится позже'
                      : isPlaying
                      ? 'Остановить'
                      : 'Слушать имя',
                  style: kidsUiTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: !enabled
                        ? AppColors.textSecondary
                        : isPlaying
                        ? AppColors.surface
                        : _GodNamesLessonColors.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MeaningReveal extends StatelessWidget {
  const _MeaningReveal({
    required this.meaningOpened,
    required this.meaning,
    required this.isTranslationPlaying,
    required this.onRevealMeaning,
    required this.onToggleTranslation,
    required this.translationAudioKey,
    super.key,
  });

  final bool meaningOpened;
  final String meaning;
  final bool isTranslationPlaying;
  final VoidCallback onRevealMeaning;
  final VoidCallback? onToggleTranslation;
  final Key translationAudioKey;

  @override
  Widget build(BuildContext context) {
    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 250),
      crossFadeState: meaningOpened
          ? CrossFadeState.showSecond
          : CrossFadeState.showFirst,
      firstChild: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onRevealMeaning,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(
                color: _GodNamesLessonColors.accentBorder.withValues(alpha: 0.75),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.menu_book_rounded, color: _GodNamesLessonColors.accent),
                const SizedBox(width: 9),
                Text(
                  'Открыть объяснение',
                  style: kidsUiTextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _GodNamesLessonColors.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      secondChild: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(17, 15, 13, 14),
        decoration: BoxDecoration(
          color: _GodNamesLessonColors.accentSoft.withValues(alpha: 0.62),
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: _GodNamesLessonColors.accentBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.auto_stories_rounded, size: 20, color: _GodNamesLessonColors.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Объяснение',
                    style: kidsUiTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: _GodNamesLessonColors.accent,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    meaning,
                    style: kidsUiTextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            if (onToggleTranslation != null)
              _SmallAudioButton(
                key: translationAudioKey,
                isPlaying: isTranslationPlaying,
                onPressed: onToggleTranslation,
                semanticLabel: 'Слушать значение',
              ),
          ],
        ),
      ),
    );
  }
}

class _SmallAudioButton extends StatelessWidget {
  const _SmallAudioButton({
    required this.isPlaying,
    required this.onPressed,
    required this.semanticLabel,
    super.key,
  });

  final bool isPlaying;
  final VoidCallback? onPressed;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: isPlaying
            ? _GodNamesLessonColors.accent
            : _GodNamesLessonColors.page,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded,
              size: 20,
              color: isPlaying ? AppColors.surface : _GodNamesLessonColors.accent,
            ),
          ),
        ),
      ),
    );
  }
}

class _GentleRepeatHint extends StatelessWidget {
  const _GentleRepeatHint();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.favorite_outline_rounded, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            'Повтори имя вслух столько раз, сколько захочешь.',
            style: kidsUiTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _GodNamesRecapPage extends StatelessWidget {
  const _GodNamesRecapPage({
    required this.names,
    required this.microQuiz,
    required this.microActionDone,
    required this.hasAudio,
    required this.onPlayAgain,
    required this.onMicroActionCompleted,
  });

  final List<GodName> names;
  final QuizQuestion? microQuiz;
  final bool microActionDone;
  final bool hasAudio;
  final VoidCallback onPlayAgain;
  final VoidCallback onMicroActionCompleted;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('god-names-recap-page'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _GodNamesScene(index: 99),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(21),
            decoration: BoxDecoration(
              color: _GodNamesLessonColors.page,
              borderRadius: BorderRadius.circular(AppRadius.kidsCard),
              border: Border.all(color: _GodNamesLessonColors.accentBorder),
            ),
            child: Column(
              children: [
                Text(
                  'Разворот главы',
                  style: TextStyle(
                    fontFamily: 'Literata',
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Ты открыл${names.length == 1 ? '' : ' все'} ${_godNamesCountLabel(names.length)}.',
                  textAlign: TextAlign.center,
                  style: kidsUiTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                for (var i = 0; i < names.length; i++) ...[
                  _RecapNameRow(index: i, name: names[i]),
                  if (i != names.length - 1) const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (!microActionDone)
            microQuiz != null
                ? MicroQuizPrompt(
                    question: microQuiz!,
                    title: 'Вспомни страницу',
                    onCompleted: onMicroActionCompleted,
                  )
                : ListenAgainCheckpoint(
                    hasAudio: hasAudio,
                    onPlayAgain: onPlayAgain,
                    onCompleted: onMicroActionCompleted,
                  )
          else
            _ChapterOpenedCard(count: names.length),
        ],
      ),
    );
  }
}

class _RecapNameRow extends StatelessWidget {
  const _RecapNameRow({required this.index, required this.name});

  final int index;
  final GodName name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: _GodNamesLessonColors.accentSoft.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          Container(
            width: 27,
            height: 27,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: _GodNamesLessonColors.accent,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}',
              style: kidsUiTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.surface,
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.title,
                  style: kidsUiTextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (name.translationRu.isNotEmpty)
                  Text(
                    name.translationRu,
                    style: kidsUiTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          if (name.arabicText.isNotEmpty)
            Text(
              name.arabicText,
              textDirection: TextDirection.rtl,
              style: arabicTextStyle(
                fontSize: 20,
                color: _GodNamesLessonColors.accent,
              ),
            ),
        ],
      ),
    );
  }
}

class _ChapterOpenedCard extends StatelessWidget {
  const _ChapterOpenedCard({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _GodNamesLessonColors.accentSoft,
        borderRadius: BorderRadius.circular(AppRadius.kidsCard),
        border: Border.all(color: _GodNamesLessonColors.accentBorder),
      ),
      child: Column(
        children: [
          const Icon(Icons.menu_book_rounded, color: _GodNamesLessonColors.accent, size: 31),
          const SizedBox(height: 7),
          Text(
            'Глава готова',
            style: TextStyle(
              fontFamily: 'Literata',
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Эти ${_godNamesCountLabel(count)} останутся на страницах твоей Книги.',
            textAlign: TextAlign.center,
            style: kidsUiTextStyle(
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

class _GodNamesBottomAction extends StatelessWidget {
  const _GodNamesBottomAction({
    required this.isRecap,
    required this.isSaving,
    required this.isReadyToComplete,
    required this.isNextLocked,
    required this.onNext,
    required this.onComplete,
  });

  final bool isRecap;
  final bool isSaving;
  final bool isReadyToComplete;
  final bool isNextLocked;
  final VoidCallback onNext;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    return LessonBottomAction(
      label: isRecap
          ? 'Завершить главу'
          : isNextLocked
          ? 'Открой объяснение, чтобы продолжить'
          : 'Следующая страница',
      onPressed: isRecap
          ? isSaving || !isReadyToComplete
                ? null
                : onComplete
          : isNextLocked
          ? null
          : onNext,
      isLoading: isSaving,
      accentColor: _GodNamesLessonColors.accent,
    );
  }
}

class _GodNamesEmptyState extends StatelessWidget {
  const _GodNamesEmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Text(
        'В этом уроке пока нет имён',
        textAlign: TextAlign.center,
        style: kidsUiTextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _GodNamesScenePainter extends CustomPainter {
  const _GodNamesScenePainter(this.index);

  final int index;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(AppRadius.kidsCard);
    final bounds = Offset.zero & size;
    canvas.clipRRect(RRect.fromRectAndRadius(bounds, radius));
    canvas.drawRect(bounds, Paint()..color = _GodNamesLessonColors.accentSoft);

    final hill = Paint()..color = _GodNamesLessonColors.accent.withValues(alpha: 0.14);
    final hillPath = Path()
      ..moveTo(0, size.height * .74)
      ..quadraticBezierTo(size.width * .26, size.height * .54, size.width * .53, size.height * .77)
      ..quadraticBezierTo(size.width * .78, size.height * .94, size.width, size.height * .64)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hillPath, hill);

    final stem = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.55)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final leaf = Paint()..color = AppColors.primary.withValues(alpha: 0.26);
    final leftX = 34.0 + (index % 3) * 7;
    canvas.drawLine(Offset(leftX, size.height), Offset(leftX + 10, 55), stem);
    canvas.drawOval(Rect.fromCenter(center: Offset(leftX - 2, 68), width: 26, height: 15), leaf);
    canvas.drawOval(Rect.fromCenter(center: Offset(leftX + 20, 82), width: 26, height: 15), leaf);

    final bookRect = Rect.fromCenter(
      center: Offset(size.width * .67, size.height * .71),
      width: 118,
      height: 52,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bookRect, const Radius.circular(10)),
      Paint()..color = AppColors.surface.withValues(alpha: 0.92),
    );
    final line = Paint()
      ..color = _GodNamesLessonColors.accentBorder
      ..strokeWidth = 1.4;
    canvas.drawLine(Offset(bookRect.center.dx, bookRect.top + 7), Offset(bookRect.center.dx, bookRect.bottom - 7), line);
    canvas.drawLine(Offset(bookRect.left + 13, bookRect.top + 16), Offset(bookRect.center.dx - 10, bookRect.top + 16), line);
    canvas.drawLine(Offset(bookRect.center.dx + 10, bookRect.top + 16), Offset(bookRect.right - 13, bookRect.top + 16), line);
  }

  @override
  bool shouldRepaint(covariant _GodNamesScenePainter oldDelegate) {
    return oldDelegate.index != index;
  }
}
