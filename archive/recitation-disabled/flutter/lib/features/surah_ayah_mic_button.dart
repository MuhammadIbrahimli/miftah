import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'surah_lesson_style.dart';

/// Крупная детская кнопка микрофона: пульс при записи, спиннер при Whisper.
class SurahAyahMicButton extends StatefulWidget {
  /// Создаёт кнопку проверки чтения.
  const SurahAyahMicButton({
    required this.ayahId,
    required this.isRecording,
    required this.isEvaluating,
    required this.onTap,
    this.onLongPressStart,
    this.onLongPressEnd,
    super.key,
  });

  /// Идентификатор аята для [ValueKey].
  final String ayahId;

  /// Идёт запись с микрофона.
  final bool isRecording;

  /// Локальный Whisper обрабатывает файл.
  final bool isEvaluating;

  /// Короткое нажатие: старт / стоп записи.
  final VoidCallback onTap;

  /// Удержание: старт записи.
  final VoidCallback? onLongPressStart;

  /// Отпускание после удержания: стоп и проверка.
  final VoidCallback? onLongPressEnd;

  @override
  State<SurahAyahMicButton> createState() => _SurahAyahMicButtonState();
}

class _SurahAyahMicButtonState extends State<SurahAyahMicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant SurahAyahMicButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isRecording != widget.isRecording) {
      _syncPulse();
    }
  }

  void _syncPulse() {
    if (widget.isRecording) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ValueKey('recitation_check_${widget.ayahId}'),
      onTap: widget.isEvaluating ? null : widget.onTap,
      onLongPressStart: widget.isEvaluating
          ? null
          : (_) => widget.onLongPressStart?.call(),
      onLongPressEnd: widget.isEvaluating
          ? null
          : (_) => widget.onLongPressEnd?.call(),
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          final t = widget.isRecording ? _pulse.value : 0.0;
          final face = widget.isRecording
              ? Color.lerp(
                  SurahLessonColors.recordingSoft,
                  SurahLessonColors.recording,
                  0.35 + t * 0.45,
                )!
              : SurahLessonColors.accentSoft;
          final scale = 1.0 + (widget.isRecording ? t * 0.08 : 0);

          return Transform.scale(
            scale: scale,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: face,
                border: Border.all(
                  color: widget.isRecording
                      ? SurahLessonColors.recordingBorder
                      : SurahLessonColors.accentBorder,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color:
                        (widget.isRecording
                                ? SurahLessonColors.recording
                                : SurahLessonColors.accent)
                            .withValues(alpha: 0.18),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: widget.isEvaluating
                  ? SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: SurahLessonColors.accent,
                      ),
                    )
                  : Icon(
                      Icons.mic_rounded,
                      size: 30,
                      color: widget.isRecording
                          ? AppColors.surface
                          : SurahLessonColors.accent,
                    ),
            ),
          );
        },
      ),
    );
  }
}
