import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/lesson_text_scale.dart';
import '../../../recitation/domain/models/recitation_check_result.dart';
import '../../../recitation/presentation/widgets/recitation_highlighted_text.dart';
import '../../../recitation/presentation/widgets/recitation_result_banner.dart';
import '../../domain/models/ayah.dart';
import 'surah_ayah_mic_button.dart';
import 'surah_lesson_style.dart';

/// Карточка аята: арабский текст, караоке-подсветка, «прятки» и микрофон.
class SurahAyahCard extends StatelessWidget {
  /// Создаёт карточку аята.
  const SurahAyahCard({
    required this.ayah,
    required this.isActive,
    required this.isHideMode,
    required this.isRecording,
    required this.isEvaluating,
    required this.isLearned,
    required this.onSelect,
    required this.onMicTap,
    this.onMicLongPressStart,
    this.onMicLongPressEnd,
    this.recitationResult,
    super.key,
  });

  /// Данные аята.
  final Ayah ayah;

  /// Это текущий аят караоке.
  final bool isActive;

  /// Режим «Прятки»: чужие аяты скрыты.
  final bool isHideMode;

  /// Запись с микрофона именно этого аята.
  final bool isRecording;

  /// Whisper обрабатывает запись этого аята.
  final bool isEvaluating;

  /// Аят уже в [learnedAyahs].
  final bool isLearned;

  /// Результат `POST /recitation/check`, если проверка уже была.
  final RecitationCheckResult? recitationResult;

  /// Тап по карточке делает аят текущим.
  final VoidCallback onSelect;

  /// Короткое нажатие микрофона.
  final VoidCallback onMicTap;

  /// Удержание микрофона.
  final VoidCallback? onMicLongPressStart;

  /// Отпускание микрофона после удержания.
  final VoidCallback? onMicLongPressEnd;

  bool get _hideText => isHideMode && !isActive;

  Color get _cardFill {
    if (isRecording) {
      return SurahLessonColors.recordingSoft;
    }
    if (recitationResult?.overallCorrect == true) {
      return RecitationResultColors.correctFill;
    }
    if (isActive) {
      return SurahLessonColors.karaokeFill;
    }
    return SurahLessonColors.page;
  }

  Color get _cardBorder {
    if (isRecording) {
      return SurahLessonColors.recordingBorder;
    }
    if (recitationResult?.overallCorrect == true) {
      return RecitationResultColors.correctBorder;
    }
    if (isActive) {
      return SurahLessonColors.karaokeBorder;
    }
    return SurahLessonColors.accentBorder;
  }

  Color get _cardShadow {
    if (isRecording) {
      return SurahLessonColors.recording;
    }
    if (recitationResult?.overallCorrect == true) {
      return RecitationResultColors.correctInk;
    }
    return SurahLessonColors.accent;
  }

  @override
  Widget build(BuildContext context) {
    final activeLook = isActive || isRecording;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: _cardFill,
        borderRadius: BorderRadius.circular(SurahLessonColors.ayahCardRadius),
        border: Border.all(
          color: _cardBorder,
          width: activeLook || recitationResult?.overallCorrect == true
              ? 2.4
              : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: _cardShadow.withValues(alpha: activeLook ? 0.16 : 0.07),
            blurRadius: activeLook ? 20 : 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onSelect,
          borderRadius: BorderRadius.circular(SurahLessonColors.ayahCardRadius),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  textDirection: TextDirection.rtl,
                  children: [
                    _AyahNumberBadge(
                      number: ayah.ayahNumber,
                      isActive: isActive,
                      isLearned: isLearned,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _buildArabicBlock(context)),
                  ],
                ),
                if (!_hideText && ayah.transliteration.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    ayah.transliteration,
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                    textScaler: LessonTextScale.of(context),
                  ),
                ],
                if (!_hideText && ayah.translationRu.isNotEmpty) ...[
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
                    textScaler: LessonTextScale.of(context),
                  ),
                ],
                if (!_hideText && recitationResult != null) ...[
                  const SizedBox(height: 14),
                  RecitationResultBanner(result: recitationResult!),
                  if (recitationResult!.words.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    RecitationHighlightedText(
                      words: recitationResult!.words,
                      fontSize: 22,
                    ),
                  ],
                ],
                const SizedBox(height: 14),
                Center(
                  child: SurahAyahMicButton(
                    ayahId: ayah.id,
                    isRecording: isRecording,
                    isEvaluating: isEvaluating,
                    onTap: onMicTap,
                    onLongPressStart: onMicLongPressStart,
                    onLongPressEnd: onMicLongPressEnd,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _micHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isRecording
                        ? SurahLessonColors.recording
                        : isEvaluating
                        ? SurahLessonColors.accent
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String get _micHint {
    if (isEvaluating) {
      return 'Проверяем чтение… подожди немного';
    }
    if (isRecording) {
      return 'Читай аят. Нажми ещё раз, когда закончишь';
    }
    return 'Нажми микрофон и прочитай аят';
  }

  Widget _buildArabicBlock(BuildContext context) {
    if (_hideText) {
      return Text(
        '• • • • •',
        style: arabicTextStyle(
          fontSize: 28,
          color: SurahLessonColors.accent.withValues(alpha: 0.45),
        ).copyWith(height: 1.8, letterSpacing: 4),
        textAlign: TextAlign.right,
        textDirection: TextDirection.rtl,
        textScaler: LessonTextScale.of(context),
      );
    }

    return Text(
      ayah.arabicText,
      style: arabicTextStyle(
        fontSize: 30,
        color: AppColors.primary,
      ).copyWith(height: 1.9),
      textAlign: TextAlign.right,
      textDirection: TextDirection.rtl,
      textScaler: LessonTextScale.of(context),
    );
  }
}

class _AyahNumberBadge extends StatelessWidget {
  const _AyahNumberBadge({
    required this.number,
    required this.isActive,
    required this.isLearned,
  });

  final int number;
  final bool isActive;
  final bool isLearned;

  @override
  Widget build(BuildContext context) {
    final fill = isActive || isLearned
        ? SurahLessonColors.accent
        : SurahLessonColors.accentSoft;
    final fg = isActive || isLearned
        ? AppColors.surface
        : SurahLessonColors.accent;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: Border.all(
          color: isLearned
              ? SurahLessonColors.starGold
              : (isActive
                    ? SurahLessonColors.accent
                    : SurahLessonColors.accentBorder),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: SurahLessonColors.accent.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        '$number',
        style: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }
}
