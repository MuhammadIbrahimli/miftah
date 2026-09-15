import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/lesson_chrome.dart';
import '../../../../theme/kids_ui.dart';
import 'surah_lesson_style.dart';

/// Нижняя детская панель эталонного чтеца: аят назад/вперёд, play, цикл, скорость.
class SurahAudioDock extends StatelessWidget {
  /// Создаёт фиксированный аудио-док.
  const SurahAudioDock({
    required this.isPlaying,
    required this.isLooping,
    required this.playbackSpeed,
    required this.canPlay,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
    required this.onPlayPause,
    required this.onToggleLoop,
    required this.onToggleSpeed,
    super.key,
  });

  /// Эталонное аудио сейчас играет.
  final bool isPlaying;

  /// Зацикливать текущий аят.
  final bool isLooping;

  /// Скорость 0.75 или 1.0.
  final double playbackSpeed;

  /// Есть ли аудио у текущего аята.
  final bool canPlay;

  /// Можно ли перейти к предыдущему аяту.
  final bool canGoPrevious;

  /// Можно ли перейти к следующему аяту.
  final bool canGoNext;

  /// Аят назад.
  final VoidCallback onPrevious;

  /// Аят вперёд.
  final VoidCallback onNext;

  /// Play / Pause эталонного чтеца.
  final VoidCallback onPlayPause;

  /// Переключатель зацикливания.
  final VoidCallback onToggleLoop;

  /// Переключатель 0.75× / 1.0×.
  final VoidCallback onToggleSpeed;

  @override
  Widget build(BuildContext context) {
    final speedLabel = playbackSpeed == 0.75 ? '0.75×' : '1.0×';

    return Material(
      color: SurahLessonColors.page,
      elevation: 12,
      shadowColor: SurahLessonColors.accent.withValues(alpha: 0.18),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            children: [
              KidsIconButton(
                key: const ValueKey('surah_prev_ayah'),
                icon: Icons.skip_previous_rounded,
                onPressed: canGoPrevious ? onPrevious : null,
                size: 48,
                color: SurahLessonColors.accentSoft,
                iconColor: SurahLessonColors.accent,
                borderColor: SurahLessonColors.accentBorder,
              ),
              const SizedBox(width: 8),
              KidsIconButton(
                key: const ValueKey('surah_loop_button'),
                icon: Icons.repeat_one_rounded,
                onPressed: onToggleLoop,
                size: 48,
                color: isLooping
                    ? SurahLessonColors.karaokeFill
                    : SurahLessonColors.accentSoft,
                iconColor: isLooping
                    ? AppColors.primary
                    : SurahLessonColors.accent,
                borderColor: isLooping
                    ? SurahLessonColors.karaokeBorder
                    : SurahLessonColors.accentBorder,
              ),
              const Spacer(),
              LessonAudioFab(
                size: 64,
                isPlaying: isPlaying,
                icon: Icons.play_arrow_rounded,
                onPressed: canPlay ? onPlayPause : null,
              ),
              const Spacer(),
              _SpeedChip(
                label: speedLabel,
                isSlow: playbackSpeed == 0.75,
                onTap: onToggleSpeed,
              ),
              const SizedBox(width: 8),
              KidsIconButton(
                key: const ValueKey('surah_next_ayah'),
                icon: Icons.skip_next_rounded,
                onPressed: canGoNext ? onNext : null,
                size: 48,
                color: SurahLessonColors.accentSoft,
                iconColor: SurahLessonColors.accent,
                borderColor: SurahLessonColors.accentBorder,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpeedChip extends StatelessWidget {
  const _SpeedChip({
    required this.label,
    required this.isSlow,
    required this.onTap,
  });

  final String label;
  final bool isSlow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSlow
          ? SurahLessonColors.karaokeFill
          : SurahLessonColors.accentSoft,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: const ValueKey('surah_speed_button'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSlow
                  ? SurahLessonColors.karaokeBorder
                  : SurahLessonColors.accentBorder,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: SurahLessonColors.accent,
            ),
          ),
        ),
      ),
    );
  }
}
