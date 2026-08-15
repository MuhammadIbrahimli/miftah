import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/config/env.dart';
import '../../../core/feedback/audio_volume_binding.dart';
import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/geometric_ornament.dart';
import '../../../shared/widgets/skeletons/lesson_content_skeleton.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../../../theme/kids_ui.dart';
import '../domain/models/ayah.dart';
import '../domain/models/lesson.dart';
import '../domain/models/quiz_question.dart';
import 'providers/lesson_detail.dart';
import 'quiz_screen.dart';

/// Акценты урока суры — Warm Sand / страница мусхафа.
abstract final class _SurahLessonColors {
  static const Color accent = Color(0xFF8B6000);
  static const Color accentSoft = Color(0xFFFDF3E0);
  static const Color accentBorder = Color(0xFFF0D090);

  /// Кремовая «страница» как в Picture Book.
  static const Color page = Color(0xFFFBF8F3);
}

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
  int _maxReachedIndex = 0;
  String? _playingAyahId;
  String? _loadedSingleAudioKey;
  bool _isPlayingAll = false;
  bool _isPlaying = false;
  bool _isSaving = false;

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
          _markReached(ayahIndex);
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

  String _audioKeyForAyah(Ayah ayah) =>
      '${_audioUrl(ayah.audioFile)}:${ayah.audioStartMs}:${ayah.audioEndMs}';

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
        _markReached(index);
      });
      _scrollToAyah(index);
      final audioKey = _audioKeyForAyah(ayah);
      if (_loadedSingleAudioKey != audioKey) {
        await _audioPlayer.setAudioSource(_sourceForAyah(ayah));
        _loadedSingleAudioKey = audioKey;
      } else {
        await _audioPlayer.seek(Duration.zero);
      }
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
        _markReached(withAudio.first.index);
      });
      _scrollToAyah(withAudio.first.index);
      _loadedSingleAudioKey = null;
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
          final ayahs = lesson.content.ayahs ?? const <Ayah>[];
          final hasPlaylist = ayahs.any((a) => a.audioFile.isNotEmpty);

          return Column(
            children: [
              LessonTopBar(
                title: lesson.title,
                subtitle: _ayahCountLabel(ayahs.length),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (ayahs.isNotEmpty)
                      KidsStepProgress(
                        current: _maxReachedIndex + 1,
                        total: ayahs.length,
                        width: 72,
                        height: 11,
                        segmented: false,
                        showLabel: false,
                        activeColor: _SurahLessonColors.accent,
                        trackColor: _SurahLessonColors.accentSoft,
                      ),
                    if (hasPlaylist) ...[
                      const SizedBox(width: 8),
                      LessonAudioFab(
                        size: 44,
                        isPlaying: _isPlayingAll,
                        icon: Icons.play_arrow_rounded,
                        onPressed: () => _togglePlayAll(ayahs),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: _SurahLessonBody(
                  lesson: lesson,
                  scrollController: _scrollController,
                  ayahKeyBuilder: _keyForAyah,
                  highlightedIndex: _highlightedIndex,
                  playingAyahId: _playingAyahId,
                  isSaving: _isSaving,
                  isPlayingAll: _isPlayingAll,
                  onToggleAyah: (ayah, index) => _toggleAyahAudio(ayah, index),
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
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 16,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    return ColoredBox(
      color: _SurahLessonColors.page.withValues(alpha: 0.55),
      child: Column(
        children: [
          Expanded(
            child: ListView.separated(
              controller: scrollController,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
              itemCount: ayahs.length + 1,
              separatorBuilder: (_, index) =>
                  SizedBox(height: index == 0 ? 16 : 14),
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
          LessonBottomAction(
            label: 'Страница прочитана',
            onPressed: isSaving ? null : onComplete,
            isLoading: isSaving,
            accentColor: _SurahLessonColors.accent,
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
        color: _SurahLessonColors.page,
        borderRadius: BorderRadius.circular(AppRadius.kidsCard),
        border: Border.all(color: _SurahLessonColors.accentBorder),
        boxShadow: [
          BoxShadow(
            color: _SurahLessonColors.accent.withValues(alpha: 0.1),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          GeometricOrnament(
            size: 36,
            strokeColor: _SurahLessonColors.accent,
            backgroundOpacity: 0.35,
          ),
          const SizedBox(height: 12),
          Text(
            text,
            style: arabicTextStyle(
              fontSize: 24,
              color: _SurahLessonColors.accent,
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
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.fromLTRB(18, 20, 16, 20),
      decoration: BoxDecoration(
        color: isHighlighted
            ? _SurahLessonColors.accentSoft
            : _SurahLessonColors.page,
        borderRadius: BorderRadius.circular(AppRadius.kidsCard),
        border: Border.all(
          color: isHighlighted
              ? _SurahLessonColors.accentBorder
              : const Color(0xFFE8DFD0),
          width: isHighlighted ? 2 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: _SurahLessonColors.accent.withValues(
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
            crossAxisAlignment: CrossAxisAlignment.start,
            textDirection: TextDirection.rtl,
            children: [
              _AyahNumberBadge(
                number: ayah.ayahNumber,
                isActive: isHighlighted,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ayah.arabicText,
                  style: arabicTextStyle(
                    fontSize: 24,
                    color: AppColors.primary,
                  ).copyWith(height: 1.9),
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
            const SizedBox(height: 14),
            Text(
              ayah.transliteration,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
          if (ayah.translationRu.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              ayah.translationRu,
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

class _AyahNumberBadge extends StatelessWidget {
  const _AyahNumberBadge({required this.number, required this.isActive});

  final int number;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive
            ? _SurahLessonColors.accent
            : _SurahLessonColors.accentSoft,
        border: Border.all(
          color: isActive
              ? _SurahLessonColors.accent
              : _SurahLessonColors.accentBorder,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        '$number',
        style: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: isActive ? AppColors.surface : _SurahLessonColors.accent,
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
      color: isPlaying ? AppColors.secondary : _SurahLessonColors.accentSoft,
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
            color: isPlaying ? AppColors.primary : _SurahLessonColors.accent,
          ),
        ),
      ),
    );
  }
}
