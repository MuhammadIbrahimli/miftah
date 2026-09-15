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
import '../../../shared/widgets/skeletons/lesson_content_skeleton.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../../../shared/widgets/lesson_text_scale.dart';
import '../../../theme/kids_ui.dart';
import '../domain/models/god_name.dart';
import '../domain/models/lesson.dart';
import '../domain/models/quiz_question.dart';
import 'providers/lesson_detail.dart';
import 'quiz_screen.dart';
import 'widgets/listen_again_checkpoint.dart';
import 'widgets/micro_quiz_prompt.dart';

/// Акценты урока имён — тёплый фиолетовый.
abstract final class _GodNamesLessonColors {
  static const Color accent = ModuleColors.godNamesAccent;
  static const Color accentSoft = ModuleColors.godNamesBg;
  static const Color accentBorder = ModuleColors.godNamesBorder;

  /// Страница урока — следует активной палитре ребёнка.
  static Color get page => AppColors.background;
}

enum _AudioKind { original, translation }

String _godNamesCountLabel(int count) {
  if (count <= 0) {
    return 'Нет имён';
  }
  if (count == 1) {
    return '1 имя';
  }
  final mod10 = count % 10;
  final mod100 = count % 100;
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return '$count имени';
  }
  return '$count имён';
}

/// Экран прохождения урока модуля «Имена Аллаха»: список карточек на одном экране.
///
/// У каждого имени — озвучка оригинала и перевода. Общая кнопка в шапке
/// воспроизводит только оригиналы по очереди.
class GodNamesLessonScreen extends ConsumerStatefulWidget {
  /// Создаёт экран для урока [lessonId] профиля [childId].
  const GodNamesLessonScreen({
    required this.childId,
    required this.lessonId,
    super.key,
  });

  /// Идентификатор профиля ребёнка из маршрута.
  final String childId;

  /// Идентификатор урока из маршрута.
  final String lessonId;

  @override
  ConsumerState<GodNamesLessonScreen> createState() => _GodNamesLessonScreenState();
}

class _GodNamesLessonScreenState extends ConsumerState<GodNamesLessonScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _nameKeys = {};
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<int?>? _currentIndexSub;

  /// Индексы имён в текущем плейлисте «прослушать всё».
  List<int> _playlistIndexes = const [];

  int? _highlightedIndex;
  int _maxReachedIndex = 0;
  String? _playingNameId;
  _AudioKind? _playingKind;
  String? _loadedSingleAudioUrl;
  bool _isPlayingAll = false;
  bool _isPlaying = false;
  bool _isSaving = false;
  bool _microActionDone = false;

  void _markReached(int index) {
    if (index > _maxReachedIndex) {
      _maxReachedIndex = index;
    }
  }

  @override
  void initState() {
    super.initState();
    bindAudioPlayerVolume(ref, _audioPlayer);
    _playerStateSub = _audioPlayer.playerStateStream.listen((state) {
      final playing =
          state.playing &&
          state.processingState != ProcessingState.completed &&
          state.processingState != ProcessingState.idle;
      if (!mounted) {
        return;
      }
      if (playing != _isPlaying) {
        setState(() {
          _isPlaying = playing;
          if (!playing) {
            _highlightedIndex = null;
            _playingNameId = null;
            _playingKind = null;
            _isPlayingAll = false;
            _playlistIndexes = const [];
          }
        });
      }
    });
    _currentIndexSub = _audioPlayer.currentIndexStream.listen((playlistIndex) {
      if (!_isPlayingAll || playlistIndex == null || !mounted) {
        return;
      }
      if (playlistIndex < 0 || playlistIndex >= _playlistIndexes.length) {
        return;
      }
      final nameIndex = _playlistIndexes[playlistIndex];
      if (nameIndex != _highlightedIndex) {
        setState(() {
          _highlightedIndex = nameIndex;
          _playingNameId = null;
          _playingKind = _AudioKind.original;
          _markReached(nameIndex);
        });
        _scrollToName(nameIndex);
      }
    });
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    _currentIndexSub?.cancel();
    _scrollController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  GlobalKey _keyForName(int index) {
    return _nameKeys.putIfAbsent(index, GlobalKey.new);
  }

  /// Прокручивает список так, чтобы имён [index] был виден.
  void _scrollToName(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _nameKeys[index]?.currentContext;
      if (context == null || !mounted) {
        return;
      }
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
        alignment: 0.2,
      );
    });
  }

  Future<AudioSource> _sourceFor(String audioFile) {
    return ref.read(lessonAudioCacheProvider).sourceFor(audioFile);
  }

  String _fileFor(GodName name, _AudioKind kind) {
    return switch (kind) {
      _AudioKind.original => name.audioFile,
      _AudioKind.translation => name.translationAudioFile,
    };
  }

  Future<void> _toggleNameAudio(
    GodName name,
    int index,
    _AudioKind kind,
  ) async {
    final audioFile = _fileFor(name, kind);
    if (audioFile.isEmpty) {
      return;
    }

    if (_playingNameId == name.id &&
        _playingKind == kind &&
        !_isPlayingAll) {
      await _stopAudio();
      return;
    }

    try {
      await _audioPlayer.stop();
      setState(() {
        _playingNameId = name.id;
        _playingKind = kind;
        _highlightedIndex = index;
        _isPlayingAll = false;
        _playlistIndexes = const [];
        _markReached(index);
      });
      _scrollToName(index);
      final audioUrl = LessonAudioCache.resolveUrl(audioFile);
      if (_loadedSingleAudioUrl != audioUrl) {
        await _audioPlayer.setAudioSource(await _sourceFor(audioFile));
        _loadedSingleAudioUrl = audioUrl;
      } else {
        await _audioPlayer.seek(Duration.zero);
      }
      await _audioPlayer.play();
    } on Exception {
      if (!mounted) {
        return;
      }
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

    final withAudio = <({int index, GodName name})>[];
    for (var i = 0; i < names.length; i++) {
      if (names[i].audioFile.isNotEmpty) {
        withAudio.add((index: i, name: names[i]));
      }
    }
    if (withAudio.isEmpty) {
      return;
    }

    try {
      await _audioPlayer.stop();
      setState(() {
        _isPlayingAll = true;
        _playingNameId = null;
        _playingKind = _AudioKind.original;
        _highlightedIndex = withAudio.first.index;
        _playlistIndexes = withAudio.map((entry) => entry.index).toList();
        _markReached(withAudio.first.index);
      });
      _scrollToName(withAudio.first.index);
      _loadedSingleAudioUrl = null;
      final playlist = <AudioSource>[
        for (final entry in withAudio) await _sourceFor(entry.name.audioFile),
      ];
      await _audioPlayer.setAudioSource(
        ConcatenatingAudioSource(children: playlist),
      );
      await _audioPlayer.play();
    } on Exception {
      if (!mounted) {
        return;
      }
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
    if (mounted) {
      setState(() {
        _isPlaying = false;
        _isPlayingAll = false;
        _playingNameId = null;
        _playingKind = null;
        _highlightedIndex = null;
        _playlistIndexes = const [];
      });
    }
  }

  /// Завершает урок: опционально показывает квиз и сохраняет прогресс.
  Future<void> _completeLesson(Lesson lesson) async {
    if (_isSaving) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _audioPlayer.stop();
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
            final names = lesson.content.godNames ?? const <GodName>[];
            final hasPlaylist = names.any((d) => d.audioFile.isNotEmpty);
            final microQuiz = _firstPlayableQuiz(lesson);

            return Column(
              children: [
                LessonTopBar(
                  title: lesson.title.isNotEmpty ? lesson.title : 'Имена Аллаха',
                  subtitle: _godNamesCountLabel(names.length),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (names.isNotEmpty)
                        KidsStepProgress(
                          current: _maxReachedIndex + 1,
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
                      ] else ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 22,
                          color: _GodNamesLessonColors.accent,
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: _GodNamesLessonBody(
                    lesson: lesson,
                    scrollController: _scrollController,
                    nameKeyBuilder: _keyForName,
                    highlightedIndex: _highlightedIndex,
                    playingNameId: _playingNameId,
                    playingKind: _playingKind,
                    isSaving: _isSaving,
                    isPlayingAll: _isPlayingAll,
                    microActionDone: _microActionDone,
                    microQuiz: microQuiz,
                    onToggleName: (name, index, kind) =>
                        _toggleNameAudio(name, index, kind),
                    onPlayAgain: () {
                      if (names.isEmpty) {
                        return;
                      }
                      unawaited(_togglePlayAll(names));
                    },
                    onMicroActionCompleted: () {
                      setState(() => _microActionDone = true);
                    },
                    onComplete: () => _completeLesson(lesson),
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

class _GodNamesLessonBody extends StatelessWidget {
  const _GodNamesLessonBody({
    required this.lesson,
    required this.scrollController,
    required this.nameKeyBuilder,
    required this.highlightedIndex,
    required this.playingNameId,
    required this.playingKind,
    required this.isSaving,
    required this.isPlayingAll,
    required this.microActionDone,
    required this.microQuiz,
    required this.onToggleName,
    required this.onPlayAgain,
    required this.onMicroActionCompleted,
    required this.onComplete,
  });

  final Lesson lesson;
  final ScrollController scrollController;
  final GlobalKey Function(int index) nameKeyBuilder;
  final int? highlightedIndex;
  final String? playingNameId;
  final _AudioKind? playingKind;
  final bool isSaving;
  final bool isPlayingAll;
  final bool microActionDone;
  final QuizQuestion? microQuiz;
  final void Function(GodName name, int index, _AudioKind kind) onToggleName;
  final VoidCallback onPlayAgain;
  final VoidCallback onMicroActionCompleted;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final names = lesson.content.godNames ?? const <GodName>[];

    if (names.isEmpty) {
      return Center(
        child: Text(
          'В этом уроке пока нет имён',
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 16,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    final hasAudio = names.any((d) => d.audioFile.isNotEmpty);

    return ColoredBox(
      color: _GodNamesLessonColors.page.withValues(alpha: 0.55),
      child: Column(
        children: [
          Expanded(
            child: ListView.separated(
              controller: scrollController,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
              itemCount: names.length + 2,
              separatorBuilder: (_, index) =>
                  SizedBox(height: index == 0 ? 16 : 14),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return const _GodNamesIntroCard();
                }
                if (index == names.length + 1) {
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
                final nameIndex = index - 1;
                final name = names[nameIndex];
                final isOriginalPlaying =
                    (playingNameId == name.id &&
                        playingKind == _AudioKind.original) ||
                    (isPlayingAll && highlightedIndex == nameIndex);
                final isTranslationPlaying =
                    playingNameId == name.id &&
                    playingKind == _AudioKind.translation;
                return KeyedSubtree(
                  key: nameKeyBuilder(nameIndex),
                  child: _GodNameTile(
                    index: nameIndex,
                    name: name,
                    isHighlighted: highlightedIndex == nameIndex,
                    isOriginalPlaying: isOriginalPlaying,
                    isTranslationPlaying: isTranslationPlaying,
                    onToggleOriginal: name.audioFile.isEmpty
                        ? null
                        : () => onToggleName(
                            name,
                            nameIndex,
                            _AudioKind.original,
                          ),
                    onToggleTranslation: name.translationAudioFile.isEmpty
                        ? null
                        : () => onToggleName(
                            name,
                            nameIndex,
                            _AudioKind.translation,
                          ),
                  ),
                );
              },
            ),
          ),
          LessonBottomAction(
            label: 'Страница прочитана',
            onPressed: isSaving || !microActionDone ? null : onComplete,
            isLoading: isSaving,
            accentColor: _GodNamesLessonColors.accent,
          ),
        ],
      ),
    );
  }
}

class _GodNamesIntroCard extends StatelessWidget {
  const _GodNamesIntroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        color: _GodNamesLessonColors.page,
        borderRadius: BorderRadius.circular(AppRadius.kidsCard),
        border: Border.all(color: _GodNamesLessonColors.accentBorder),
        boxShadow: [
          BoxShadow(
            color: _GodNamesLessonColors.accent.withValues(alpha: 0.1),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _GodNamesLessonColors.accentSoft,
              border: Border.all(color: _GodNamesLessonColors.accentBorder),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 28,
              color: _GodNamesLessonColors.accent.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Имена Аллаха',
            style: TextStyle(
              fontFamily: 'Literata',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Слушай арабское имя и перевод, повторяй и запоминай',
            style: kidsUiTextStyle(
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

class _GodNameTile extends StatelessWidget {
  const _GodNameTile({
    required this.index,
    required this.name,
    required this.isHighlighted,
    required this.isOriginalPlaying,
    required this.isTranslationPlaying,
    required this.onToggleOriginal,
    required this.onToggleTranslation,
  });

  final int index;
  final GodName name;
  final bool isHighlighted;
  final bool isOriginalPlaying;
  final bool isTranslationPlaying;
  final VoidCallback? onToggleOriginal;
  final VoidCallback? onToggleTranslation;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.fromLTRB(18, 20, 16, 20),
      decoration: BoxDecoration(
        color: isHighlighted
            ? _GodNamesLessonColors.accentSoft
            : _GodNamesLessonColors.page,
        borderRadius: BorderRadius.circular(AppRadius.kidsCard),
        border: Border.all(
          color: isHighlighted
              ? _GodNamesLessonColors.accentBorder
              : _GodNamesLessonColors.accentBorder.withValues(alpha: 0.55),
          width: isHighlighted ? 2 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: _GodNamesLessonColors.accent.withValues(
              alpha: isHighlighted ? 0.12 : 0.06,
            ),
            blurRadius: isHighlighted ? 18 : 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isHighlighted
                      ? _GodNamesLessonColors.accent
                      : _GodNamesLessonColors.accentSoft,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(
                    color: isHighlighted
                        ? _GodNamesLessonColors.accent
                        : _GodNamesLessonColors.accentBorder,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: isHighlighted
                        ? AppColors.surface
                        : _GodNamesLessonColors.accent,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: name.title.isNotEmpty
                    ? Text(
                        name.title,
                        style: TextStyle(
                          fontFamily: 'Literata',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              _GodNameAudioButton(
                key: ValueKey('god-name-audio-${name.id}'),
                isPlaying: isOriginalPlaying,
                onPressed: onToggleOriginal,
              ),
            ],
          ),
          if (name.arabicText.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              name.arabicText,
              style: arabicTextStyle(
                fontSize: 24,
                color: _GodNamesLessonColors.accent,
              ).copyWith(height: 1.95),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
            ),
          ],
          if (name.transliteration.isNotEmpty ||
              name.translationRu.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              height: 1,
              color: _GodNamesLessonColors.accentBorder.withValues(alpha: 0.45),
            ),
          ],
          if (name.transliteration.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              name.transliteration,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
          if (name.translationRu.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    name.translationRu,
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                      height: 1.55,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _GodNameAudioButton(
                  key: ValueKey('god-name-translation-audio-${name.id}'),
                  isPlaying: isTranslationPlaying,
                  onPressed: onToggleTranslation,
                ),
              ],
            ),
          ] else if (onToggleTranslation != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: _GodNameAudioButton(
                key: ValueKey('god-name-translation-audio-${name.id}'),
                isPlaying: isTranslationPlaying,
                onPressed: onToggleTranslation,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GodNameAudioButton extends StatelessWidget {
  const _GodNameAudioButton({
    required this.isPlaying,
    required this.onPressed,
    super.key,
  });

  final bool isPlaying;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Material(
      color: !enabled
          ? AppColors.inputFill
          : isPlaying
          ? AppColors.secondary
          : _GodNamesLessonColors.accentSoft,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded,
            size: 18,
            color: !enabled
                ? AppColors.letterLocked
                : isPlaying
                ? AppColors.primary
                : _GodNamesLessonColors.accent,
          ),
        ),
      ),
    );
  }
}
