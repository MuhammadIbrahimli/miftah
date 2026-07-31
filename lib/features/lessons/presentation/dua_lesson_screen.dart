import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/config/env.dart';
import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/islamic_decor.dart';
import '../../../shared/widgets/skeletons/lesson_content_skeleton.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../domain/models/dua.dart';
import '../domain/models/lesson.dart';
import '../domain/models/quiz_question.dart';
import 'providers/lesson_detail.dart';
import 'quiz_screen.dart';

/// Экран прохождения урока модуля «Дуа»: список карточек на одном экране.
///
/// У каждой дуа — своя кнопка аудио; общая кнопка снизу воспроизводит
/// все дуа по очереди. Текущая дуа подсвечивается и прокручивается в зону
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

  /// Индексы дуа в текущем плейлисте «прослушать всё».
  List<int> _playlistDuaIndexes = const [];

  int? _highlightedIndex;
  String? _playingDuaId;
  bool _isPlayingAll = false;
  bool _isPlaying = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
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

  /// Прокручивает список так, чтобы дуа [index] была видна.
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

  /// Собирает абсолютный URL аудио из относительного пути API.
  String _audioUrl(String audioFile) {
    if (audioFile.startsWith('http://') || audioFile.startsWith('https://')) {
      return audioFile;
    }
    final path = audioFile.startsWith('/') ? audioFile.substring(1) : audioFile;
    return '${Env.mediaBaseUrl}/$path';
  }

  AudioSource _sourceForDua(Dua dua) {
    return AudioSource.uri(Uri.parse(_audioUrl(dua.audioFile)));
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
      });
      _scrollToDua(index);
      await _audioPlayer.setAudioSource(_sourceForDua(dua));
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
      });
      _scrollToDua(withAudio.first.index);
      await _audioPlayer.setAudioSource(
        ConcatenatingAudioSource(
          children: [for (final entry in withAudio) _sourceForDua(entry.dua)],
        ),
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
          final duas = lesson.content.dua ?? const <Dua>[];
          return Column(
            children: [
              LessonTopBar(
                title: 'Дуа',
                subtitle: 'Молитвы для запоминания',
                trailing: Text(
                  'دعاء',
                  style: arabicTextStyle(
                    fontSize: 18,
                    color: AppColors.primary,
                  ),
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
                  onToggleDua: (dua, index) => _toggleDuaAudio(dua, index),
                  onTogglePlayAll: () => _togglePlayAll(duas),
                  onComplete: () => _completeLesson(lesson),
                ),
              ),
            ],
          );
        },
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
    required this.onToggleDua,
    required this.onTogglePlayAll,
    required this.onComplete,
  });

  final Lesson lesson;
  final ScrollController scrollController;
  final GlobalKey Function(int index) duaKeyBuilder;
  final int? highlightedIndex;
  final String? playingDuaId;
  final bool isSaving;
  final bool isPlayingAll;
  final void Function(Dua dua, int index) onToggleDua;
  final VoidCallback onTogglePlayAll;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final duas = lesson.content.dua ?? const <Dua>[];

    if (duas.isEmpty) {
      return Center(
        child: Text(
          'В этом уроке пока нет дуа',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
        ),
      );
    }

    final hasAudio = duas.any((dua) => dua.audioFile.isNotEmpty);

    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            itemCount: duas.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final dua = duas[index];
              final isDuaPlaying =
                  playingDuaId == dua.id ||
                  (isPlayingAll && highlightedIndex == index);
              return KeyedSubtree(
                key: duaKeyBuilder(index),
                child: _DuaTile(
                  index: index,
                  dua: dua,
                  isHighlighted: highlightedIndex == index,
                  isPlaying: isDuaPlaying,
                  onToggleAudio: dua.audioFile.isEmpty
                      ? null
                      : () => onToggleDua(dua, index),
                ),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                if (hasAudio) ...[
                  LessonAudioFab(
                    size: 56,
                    isPlaying: isPlayingAll,
                    icon: isPlayingAll
                        ? Icons.stop_rounded
                        : Icons.volume_up_rounded,
                    onPressed: onTogglePlayAll,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isPlayingAll ? 'Остановить' : 'Прослушать все дуа',
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                AppButton(
                  label: 'Завершить урок',
                  onPressed: isSaving ? null : onComplete,
                  isLoading: isSaving,
                ),
              ],
            ),
          ),
        ),
      ],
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
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isHighlighted
              ? AppColors.primary
              : AppColors.primary.withValues(alpha: 0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(
              alpha: isHighlighted ? 0.15 : 0.06,
            ),
            blurRadius: isHighlighted ? 20 : 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: GoogleFonts.nunito(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: dua.title.isNotEmpty
                    ? Text(
                        dua.title,
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              _DuaAudioButton(isPlaying: isPlaying, onPressed: onToggleAudio),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            dua.arabicText,
            style: arabicTextStyle(
              fontSize: 20,
              color: AppColors.primary,
            ).copyWith(height: 2),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 10),
          const DiamondDivider(opacity: 0.1),
          if (dua.transliteration.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              dua.transliteration,
              style: GoogleFonts.nunito(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
          if (dua.translationRu.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              dua.translationRu,
              style: GoogleFonts.nunito(
                fontSize: 13,
                color: AppColors.textPrimary,
                height: 1.5,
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
    return Material(
      color: isPlaying ? AppColors.secondary : AppColors.primaryLight,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(
            isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded,
            size: 16,
            color: onPressed == null
                ? AppColors.textSecondary
                : isPlaying
                ? AppColors.textPrimary
                : AppColors.primary,
          ),
        ),
      ),
    );
  }
}
