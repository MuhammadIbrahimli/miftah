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
import '../domain/models/dua.dart';
import '../domain/models/lesson.dart';
import '../domain/models/quiz_question.dart';
import 'providers/lesson_detail.dart';
import 'quiz_screen.dart';
import 'widgets/listen_again_checkpoint.dart';
import 'widgets/micro_quiz_prompt.dart';

/// Акценты урока азкар — яркий бирюзовый.
abstract final class _DuaLessonColors {
  static const Color accent = ModuleColors.duaAccent;
  static const Color accentSoft = ModuleColors.duaBg;
  static const Color accentBorder = ModuleColors.duaBorder;

  /// Страница урока — следует активной палитре ребёнка.
  static Color get page => AppColors.background;
}

String _duaCountLabel(int count) {
  if (count <= 0) {
    return 'Нет азкар';
  }
  if (count == 1) {
    return '1 азкар';
  }
  final mod10 = count % 10;
  final mod100 = count % 100;
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return '$count азкара';
  }
  return '$count азкар';
}

/// Экран прохождения урока модуля «Азкары»: список карточек на одном экране.
///
/// У каждого азкара — своя кнопка аудио; общая кнопка в шапке воспроизводит
/// все азкары по очереди. Текущий азкар подсвечивается и прокручивается в зону
/// видимости.
class DuaLessonScreen extends ConsumerStatefulWidget {
  /// Создаёт экран для урока [lessonId] профиля [childId].
  const DuaLessonScreen({
    required this.childId,
    required this.lessonId,
    super.key,
  });

  /// Идентификатор профиля ребёнка из маршрута.
  final String childId;

  /// Идентификатор урока из маршрута.
  final String lessonId;

  @override
  ConsumerState<DuaLessonScreen> createState() => _DuaLessonScreenState();
}

class _DuaLessonScreenState extends ConsumerState<DuaLessonScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _duaKeys = {};
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<int?>? _currentIndexSub;

  /// Индексы азкар в текущем плейлисте «прослушать всё».
  List<int> _playlistDuaIndexes = const [];

  int? _highlightedIndex;
  int _maxReachedIndex = 0;
  String? _playingDuaId;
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
            _playingDuaId = null;
            _isPlayingAll = false;
            _playlistDuaIndexes = const [];
          }
        });
      }
    });
    _currentIndexSub = _audioPlayer.currentIndexStream.listen((playlistIndex) {
      if (!_isPlayingAll || playlistIndex == null || !mounted) {
        return;
      }
      if (playlistIndex < 0 || playlistIndex >= _playlistDuaIndexes.length) {
        return;
      }
      final duaIndex = _playlistDuaIndexes[playlistIndex];
      if (duaIndex != _highlightedIndex) {
        setState(() {
          _highlightedIndex = duaIndex;
          _playingDuaId = null;
          _markReached(duaIndex);
        });
        _scrollToDua(duaIndex);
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

  GlobalKey _keyForDua(int index) {
    return _duaKeys.putIfAbsent(index, GlobalKey.new);
  }

  /// Прокручивает список так, чтобы азкар [index] был виден.
  void _scrollToDua(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _duaKeys[index]?.currentContext;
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

  Future<AudioSource> _sourceForDua(Dua dua) {
    return ref.read(lessonAudioCacheProvider).sourceFor(dua.audioFile);
  }

  Future<void> _toggleDuaAudio(Dua dua, int index) async {
    if (dua.audioFile.isEmpty) {
      return;
    }

    if (_playingDuaId == dua.id && !_isPlayingAll) {
      await _stopAudio();
      return;
    }

    try {
      await _audioPlayer.stop();
      setState(() {
        _playingDuaId = dua.id;
        _highlightedIndex = index;
        _isPlayingAll = false;
        _playlistDuaIndexes = const [];
        _markReached(index);
      });
      _scrollToDua(index);
      final audioUrl = LessonAudioCache.resolveUrl(dua.audioFile);
      if (_loadedSingleAudioUrl != audioUrl) {
        await _audioPlayer.setAudioSource(await _sourceForDua(dua));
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
        _playingDuaId = null;
        _highlightedIndex = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось воспроизвести аудио')),
      );
    }
  }

  Future<void> _togglePlayAll(List<Dua> duas) async {
    if (_isPlayingAll) {
      await _stopAudio();
      return;
    }

    final withAudio = <({int index, Dua dua})>[];
    for (var i = 0; i < duas.length; i++) {
      if (duas[i].audioFile.isNotEmpty) {
        withAudio.add((index: i, dua: duas[i]));
      }
    }
    if (withAudio.isEmpty) {
      return;
    }

    try {
      await _audioPlayer.stop();
      setState(() {
        _isPlayingAll = true;
        _playingDuaId = null;
        _highlightedIndex = withAudio.first.index;
        _playlistDuaIndexes = withAudio.map((entry) => entry.index).toList();
        _markReached(withAudio.first.index);
      });
      _scrollToDua(withAudio.first.index);
      _loadedSingleAudioUrl = null;
      final playlist = <AudioSource>[
        for (final entry in withAudio) await _sourceForDua(entry.dua),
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
        _playlistDuaIndexes = const [];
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
        _playingDuaId = null;
        _highlightedIndex = null;
        _playlistDuaIndexes = const [];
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
            final duas = lesson.content.dua ?? const <Dua>[];
            final hasPlaylist = duas.any((d) => d.audioFile.isNotEmpty);
            final microQuiz = _firstPlayableQuiz(lesson);

            return Column(
              children: [
                LessonTopBar(
                  title: lesson.title.isNotEmpty ? lesson.title : 'Азкары',
                  subtitle: _duaCountLabel(duas.length),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (duas.isNotEmpty)
                        KidsStepProgress(
                          current: _maxReachedIndex + 1,
                          total: duas.length,
                          width: 72,
                          height: 11,
                          segmented: false,
                          showLabel: false,
                          activeColor: _DuaLessonColors.accent,
                          trackColor: _DuaLessonColors.accentSoft,
                        ),
                      if (hasPlaylist) ...[
                        const SizedBox(width: 8),
                        LessonAudioFab(
                          size: 44,
                          isPlaying: _isPlayingAll,
                          icon: Icons.play_arrow_rounded,
                          onPressed: () => _togglePlayAll(duas),
                        ),
                      ] else ...[
                        const SizedBox(width: 8),
                        Text(
                          'دعاء',
                          style: arabicTextStyle(
                            fontSize: 18,
                            color: _DuaLessonColors.accent,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: _DuaLessonBody(
                    lesson: lesson,
                    scrollController: _scrollController,
                    duaKeyBuilder: _keyForDua,
                    highlightedIndex: _highlightedIndex,
                    playingDuaId: _playingDuaId,
                    isSaving: _isSaving,
                    isPlayingAll: _isPlayingAll,
                    microActionDone: _microActionDone,
                    microQuiz: microQuiz,
                    onToggleDua: (dua, index) => _toggleDuaAudio(dua, index),
                    onPlayAgain: () {
                      if (duas.isEmpty) {
                        return;
                      }
                      unawaited(_togglePlayAll(duas));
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

class _DuaLessonBody extends StatelessWidget {
  const _DuaLessonBody({
    required this.lesson,
    required this.scrollController,
    required this.duaKeyBuilder,
    required this.highlightedIndex,
    required this.playingDuaId,
    required this.isSaving,
    required this.isPlayingAll,
    required this.microActionDone,
    required this.microQuiz,
    required this.onToggleDua,
    required this.onPlayAgain,
    required this.onMicroActionCompleted,
    required this.onComplete,
  });

  final Lesson lesson;
  final ScrollController scrollController;
  final GlobalKey Function(int index) duaKeyBuilder;
  final int? highlightedIndex;
  final String? playingDuaId;
  final bool isSaving;
  final bool isPlayingAll;
  final bool microActionDone;
  final QuizQuestion? microQuiz;
  final void Function(Dua dua, int index) onToggleDua;
  final VoidCallback onPlayAgain;
  final VoidCallback onMicroActionCompleted;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final duas = lesson.content.dua ?? const <Dua>[];

    if (duas.isEmpty) {
      return Center(
        child: Text(
          'В этом уроке пока нет азкар',
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 16,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    final hasAudio = duas.any((d) => d.audioFile.isNotEmpty);

    return ColoredBox(
      color: _DuaLessonColors.page.withValues(alpha: 0.55),
      child: Column(
        children: [
          Expanded(
            child: ListView.separated(
              controller: scrollController,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
              itemCount: duas.length + 2,
              separatorBuilder: (_, index) =>
                  SizedBox(height: index == 0 ? 16 : 14),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return const _DuaIntroCard();
                }
                if (index == duas.length + 1) {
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
                final duaIndex = index - 1;
                final dua = duas[duaIndex];
                final isDuaPlaying =
                    playingDuaId == dua.id ||
                    (isPlayingAll && highlightedIndex == duaIndex);
                return KeyedSubtree(
                  key: duaKeyBuilder(duaIndex),
                  child: _DuaTile(
                    index: duaIndex,
                    dua: dua,
                    isHighlighted: highlightedIndex == duaIndex,
                    isPlaying: isDuaPlaying,
                    onToggleAudio: dua.audioFile.isEmpty
                        ? null
                        : () => onToggleDua(dua, duaIndex),
                  ),
                );
              },
            ),
          ),
          LessonBottomAction(
            label: 'Страница прочитана',
            onPressed: isSaving || !microActionDone ? null : onComplete,
            isLoading: isSaving,
            accentColor: _DuaLessonColors.accent,
          ),
        ],
      ),
    );
  }
}

class _DuaIntroCard extends StatelessWidget {
  const _DuaIntroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        color: _DuaLessonColors.page,
        borderRadius: BorderRadius.circular(AppRadius.kidsCard),
        border: Border.all(color: _DuaLessonColors.accentBorder),
        boxShadow: [
          BoxShadow(
            color: _DuaLessonColors.accent.withValues(alpha: 0.1),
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
              color: _DuaLessonColors.accentSoft,
              border: Border.all(color: _DuaLessonColors.accentBorder),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.volunteer_activism_rounded,
              size: 28,
              color: _DuaLessonColors.accent.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Помяни Аллаха спокойно',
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
            'Слушай, повторяй и запоминай добрые слова на этой странице',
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

class _DuaTile extends StatelessWidget {
  const _DuaTile({
    required this.index,
    required this.dua,
    required this.isHighlighted,
    required this.isPlaying,
    required this.onToggleAudio,
  });

  final int index;
  final Dua dua;
  final bool isHighlighted;
  final bool isPlaying;
  final VoidCallback? onToggleAudio;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.fromLTRB(18, 20, 16, 20),
      decoration: BoxDecoration(
        color: isHighlighted
            ? _DuaLessonColors.accentSoft
            : _DuaLessonColors.page,
        borderRadius: BorderRadius.circular(AppRadius.kidsCard),
        border: Border.all(
          color: isHighlighted
              ? _DuaLessonColors.accentBorder
              : _DuaLessonColors.accentBorder.withValues(alpha: 0.55),
          width: isHighlighted ? 2 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: _DuaLessonColors.accent.withValues(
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
                      ? _DuaLessonColors.accent
                      : _DuaLessonColors.accentSoft,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(
                    color: isHighlighted
                        ? _DuaLessonColors.accent
                        : _DuaLessonColors.accentBorder,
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
                        : _DuaLessonColors.accent,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: dua.title.isNotEmpty
                    ? Text(
                        dua.title,
                        style: TextStyle(
                          fontFamily: 'Literata',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              _DuaAudioButton(isPlaying: isPlaying, onPressed: onToggleAudio),
            ],
          ),
          if (dua.arabicText.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              dua.arabicText,
              style: arabicTextStyle(
                fontSize: 24,
                color: _DuaLessonColors.accent,
              ).copyWith(height: 1.95),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
            ),
          ],
          if (dua.transliteration.isNotEmpty ||
              dua.translationRu.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              height: 1,
              color: _DuaLessonColors.accentBorder.withValues(alpha: 0.45),
            ),
          ],
          if (dua.transliteration.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              dua.transliteration,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
          if (dua.translationRu.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              dua.translationRu,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
                height: 1.55,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DuaAudioButton extends StatelessWidget {
  const _DuaAudioButton({required this.isPlaying, required this.onPressed});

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
          : _DuaLessonColors.accentSoft,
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
                : _DuaLessonColors.accent,
          ),
        ),
      ),
    );
  }
}
