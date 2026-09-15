import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_theme.dart';

/// Компактное управление озвучкой страницы книги.
///
/// До старта: «Послушать». После запуска: play/pause + полоса + закрытие.
class StoryBookAudioControl extends StatelessWidget {
  /// Создаёт контрол озвучки.
  const StoryBookAudioControl({
    required this.isPlaying,
    required this.hasStarted,
    required this.audioPlayer,
    required this.onToggle,
    this.onDismiss,
    super.key,
  });

  /// Идёт ли воспроизведение.
  final bool isPlaying;

  /// Была ли озвучка уже запущена на этой странице.
  final bool hasStarted;

  /// Плеер озвучки главы.
  final AudioPlayer audioPlayer;

  /// Play / pause.
  final VoidCallback onToggle;

  /// Скрыть плеер и остановить озвучку (вернуться к «Послушать»).
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    if (!hasStarted && !isPlaying) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(AppRadius.small),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.volume_up_rounded,
                    size: 22,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Послушать',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        IconButton(
          tooltip: isPlaying ? 'Пауза' : 'Продолжить',
          onPressed: onToggle,
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          icon: Icon(
            isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            color: AppColors.primary,
            size: 28,
          ),
        ),
        Expanded(child: _SeekBar(audioPlayer: audioPlayer)),
        if (onDismiss != null)
          IconButton(
            tooltip: 'Скрыть озвучку',
            onPressed: onDismiss,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            icon: Icon(
              Icons.close_rounded,
              color: AppColors.textSecondary,
              size: 22,
            ),
          ),
      ],
    );
  }
}

class _SeekBar extends StatelessWidget {
  const _SeekBar({required this.audioPlayer});

  final AudioPlayer audioPlayer;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Duration>(
      stream: audioPlayer.positionStream,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        final total = audioPlayer.duration ?? Duration.zero;
        final maxMs = total.inMilliseconds.toDouble().clamp(
          1.0,
          double.infinity,
        );
        final value = (position.inMilliseconds / maxMs).clamp(0.0, 1.0);

        return SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.border,
            thumbColor: AppColors.secondary,
          ),
          child: Slider(
            value: value,
            onChanged: total == Duration.zero
                ? null
                : (v) {
                    audioPlayer.seek(
                      Duration(milliseconds: (v * maxMs).round()),
                    );
                  },
          ),
        );
      },
    );
  }
}
