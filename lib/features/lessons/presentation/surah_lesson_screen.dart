import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/config/env.dart';
import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/skeletons/lesson_content_skeleton.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../domain/models/ayah.dart';
import '../domain/models/lesson.dart';
import '../domain/models/quiz_question.dart';
import 'providers/lesson_detail.dart';
import 'quiz_screen.dart';

/// Экран прохождения урока модуля «Суры»: аяты в прокручиваемом списке.
///
/// У каждого аята — своя кнопка аудио; общая кнопка снизу воспроизводит
/// все аяты по очереди. Текущий аят подсвечивается и прокручивается в зону
/// видимости.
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
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<int?>? _currentIndexSub;

  /// Индексы аятов в текущем плейлисте «прослушать всё».
  List<int> _playlistAyahIndexes = const [];

  int? _highlightedIndex;
  String? _playingAyahId;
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
            _playingAyahId = null;
            _isPlayingAll = false;
            _playlistAyahIndexes = const [];
          }
        });
      }
    });
    _currentIndexSub = _audioPlayer.currentIndexStream.listen((playlistIndex) {
      if (!_isPlayingAll || playlistIndex == null || !mounted) {
        return;
      }
      if (playlistIndex < 0 || playlistIndex >= _playlistAyahIndexes.length) {
        return;
      }
      final ayahIndex = _playlistAyahIndexes[playlistIndex];
      if (ayahIndex != _highlightedIndex) {
        setState(() {
          _highlightedIndex = ayahIndex;
          _playingAyahId = null;
        });
        _scrollToAyah(ayahIndex);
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

  GlobalKey _keyForAyah(int index) {
    return _ayahKeys.putIfAbsent(index, GlobalKey.new);
  }

  /// Прокручивает список так, чтобы аят [index] был виден.
  void _scrollToAyah(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _ayahKeys[index]?.currentContext;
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

  /// Источник аудио аята: полный файл или клип по [Ayah.audioStartMs]/[Ayah.audioEndMs].
  AudioSource _sourceForAyah(Ayah ayah) {
    final uri = Uri.parse(_audioUrl(ayah.audioFile));
    final child = AudioSource.uri(uri);
    if (ayah.audioEndMs > ayah.audioStartMs) {
      return ClippingAudioSource(
        start: Duration(milliseconds: ayah.audioStartMs),
        end: Duration(milliseconds: ayah.audioEndMs),
        child: child,
      );
    }
    return child;
  }

  Future<void> _toggleAyahAudio(Ayah ayah, int index) async {
    if (ayah.audioFile.isEmpty) {
      return;
    }

    if (_playingAyahId == ayah.id && !_isPlayingAll) {
      await _stopAudio();
      return;
    }

    try {
      await _audioPlayer.stop();
      setState(() {
        _playingAyahId = ayah.id;
        _highlightedIndex = index;
        _isPlayingAll = false;
        _playlistAyahIndexes = const [];
      });
      _scrollToAyah(index);
      await _audioPlayer.setAudioSource(_sourceForAyah(ayah));
      await _audioPlayer.play();
    } on Exception {
      if (!mounted) {
        return;
      }
      setState(() {
        _playingAyahId = null;
        _highlightedIndex = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось воспроизвести аудио')),
      );
    }
  }

  Future<void> _togglePlayAll(List<Ayah> ayahs) async {
    if (_isPlayingAll) {
      await _stopAudio();
      return;
    }

    final withAudio = <({int index, Ayah ayah})>[];
    for (var i = 0; i < ayahs.length; i++) {
      if (ayahs[i].audioFile.isNotEmpty) {
        withAudio.add((index: i, ayah: ayahs[i]));
      }
    }
    if (withAudio.isEmpty) {
      return;
    }

    try {
      await _audioPlayer.stop();
      setState(() {
        _isPlayingAll = true;
        _playingAyahId = null;
        _highlightedIndex = withAudio.first.index;
        _playlistAyahIndexes = withAudio.map((entry) => entry.index).toList();
      });
      _scrollToAyah(withAudio.first.index);
      await _audioPlayer.setAudioSource(
        ConcatenatingAudioSource(
          children: [for (final entry in withAudio) _sourceForAyah(entry.ayah)],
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
        _playlistAyahIndexes = const [];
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
        _playingAyahId = null;
        _highlightedIndex = null;
        _playlistAyahIndexes = const [];
      });
    }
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
          return Column(
            children: [
              _SurahLessonHeader(title: lesson.title, ayahCount: ayahs.length),
              Expanded(
                child: Stack(
                  children: [
                    _SurahLessonBody(
                      lesson: lesson,
                      scrollController: _scrollController,
                      ayahKeyBuilder: _keyForAyah,
                      highlightedIndex: _highlightedIndex,
                      playingAyahId: _playingAyahId,
                      isSaving: _isSaving,
                      isPlayingAll: _isPlayingAll,
                      onToggleAyah: (ayah, index) =>
                          _toggleAyahAudio(ayah, index),
                      onComplete: () => _completeLesson(lesson),
                    ),
                    if (ayahs.any((a) => a.audioFile.isNotEmpty))
                      Positioned(
                        bottom: 88,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: LessonAudioFab(
                            size: 60,
                            isPlaying: _isPlayingAll,
                            icon: _isPlayingAll
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            onPressed: () => _togglePlayAll(ayahs),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Зелёный заголовок урока суры с закруглённым переходом к фону.
class _SurahLessonHeader extends StatelessWidget {
  const _SurahLessonHeader({required this.title, required this.ayahCount});

  final String title;
  final int ayahCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          color: AppColors.primary,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                Material(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () => context.pop(),
                    borderRadius: BorderRadius.circular(12),
                    child: const SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(
                        Icons.chevron_left_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.nunito(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '$ayahCount аятов',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          height: 20,
          color: AppColors.primary,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 20,
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SurahLessonBody extends StatelessWidget {
  const _SurahLessonBody({
    required this.lesson,
    required this.scrollController,
    required this.ayahKeyBuilder,
    required this.highlightedIndex,
    required this.playingAyahId,
    required this.isSaving,
    required this.isPlayingAll,
    required this.onToggleAyah,
    required this.onComplete,
  });

  final Lesson lesson;
  final ScrollController scrollController;
  final GlobalKey Function(int index) ayahKeyBuilder;
  final int? highlightedIndex;
  final String? playingAyahId;
  final bool isSaving;
  final bool isPlayingAll;
  final void Function(Ayah ayah, int index) onToggleAyah;
  final VoidCallback onComplete;

  static const _basmalah = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';

  @override
  Widget build(BuildContext context) {
    final ayahs = lesson.content.ayahs ?? const <Ayah>[];

    if (ayahs.isEmpty) {
      return Center(
        child: Text(
          'В этом уроке пока нет аятов',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 160),
            itemCount: ayahs.length + 1,
            separatorBuilder: (_, index) =>
                SizedBox(height: index == 0 ? 12 : 10),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _BasmalahBanner(text: _basmalah);
              }
              final ayahIndex = index - 1;
              final ayah = ayahs[ayahIndex];
              final isAyahPlaying =
                  playingAyahId == ayah.id ||
                  (isPlayingAll && highlightedIndex == ayahIndex);
              return KeyedSubtree(
                key: ayahKeyBuilder(ayahIndex),
                child: _AyahTile(
                  ayah: ayah,
                  isHighlighted: highlightedIndex == ayahIndex,
                  isPlaying: isAyahPlaying,
                  onToggleAudio: () => onToggleAyah(ayah, ayahIndex),
                ),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: AppButton(
              label: 'Завершить урок',
              onPressed: isSaving ? null : onComplete,
              isLoading: isSaving,
            ),
          ),
        ),
      ],
    );
  }
}

/// Карточка с басмалой перед списком аятов.
class _BasmalahBanner extends StatelessWidget {
  const _BasmalahBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primaryLight),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Text(
          text,
          style: arabicTextStyle(fontSize: 20, color: AppColors.primary),
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
        ),
      ),
    );
  }
}

class _AyahTile extends StatelessWidget {
  const _AyahTile({
    required this.ayah,
    required this.isHighlighted,
    required this.isPlaying,
    required this.onToggleAudio,
  });

  final Ayah ayah;
  final bool isHighlighted;
  final bool isPlaying;
  final VoidCallback onToggleAudio;

  @override
  Widget build(BuildContext context) {
    final hasAudio = ayah.audioFile.isNotEmpty;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isHighlighted ? AppColors.primaryLight : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHighlighted
              ? AppColors.primary
              : AppColors.primary.withValues(alpha: 0.1),
          width: 1.5,
        ),
        boxShadow: isHighlighted
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  blurRadius: 16,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            textDirection: TextDirection.rtl,
            children: [
              _AyahNumberBadge(
                number: ayah.ayahNumber,
                isActive: isHighlighted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  ayah.arabicText,
                  style: arabicTextStyle(fontSize: 22).copyWith(height: 1.8),
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                ),
              ),
              if (hasAudio) ...[
                const SizedBox(width: 8),
                _AyahAudioButton(
                  isPlaying: isPlaying,
                  onPressed: onToggleAudio,
                ),
              ],
            ],
          ),
          if (ayah.transliteration.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              ayah.transliteration,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
          if (ayah.translationRu.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              ayah.translationRu,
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

class _AyahNumberBadge extends StatelessWidget {
  const _AyahNumberBadge({required this.number, required this.isActive});

  final int number;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? AppColors.primary : AppColors.primaryLight,
      ),
      alignment: Alignment.center,
      child: Text(
        '$number',
        style: GoogleFonts.nunito(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: isActive ? Colors.white : AppColors.primary,
        ),
      ),
    );
  }
}

class _AyahAudioButton extends StatelessWidget {
  const _AyahAudioButton({required this.isPlaying, required this.onPressed});

  final bool isPlaying;
  final VoidCallback onPressed;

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
            color: isPlaying ? AppColors.textPrimary : AppColors.primary,
          ),
        ),
      ),
    );
  }
}
