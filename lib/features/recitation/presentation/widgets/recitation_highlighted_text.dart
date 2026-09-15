import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/lesson_text_scale.dart';
import '../../domain/models/recitation_word.dart';

/// Мягкие токены результата проверки — пастель Soft Storybook, не неон.
///
/// Заливки светлые, «чернила» насыщенные: так зелёное и красное читаются
/// на карточке аята и не спорят с медовой палитрой сур.
abstract final class RecitationResultColors {
  /// Фон верного слова.
  static const Color correctFill = Color(0xFFE3F6EA);

  /// Фон ошибки или лишнего слова.
  static const Color wrongFill = Color(0xFFFDE8E4);

  /// Фон пропущенного слова.
  static const Color missedFill = Color(0xFFFFF3D2);

  /// Текст и иконка верного.
  static const Color correctInk = Color(0xFF1B8A4A);

  /// Текст и иконка ошибки.
  static const Color wrongInk = Color(0xFFC94B3C);

  /// Текст и иконка пропуска.
  static const Color missedInk = Color(0xFF9A6B10);

  /// Обводка верного чипа.
  static const Color correctBorder = Color(0xFF8ED4A8);

  /// Обводка ошибочного чипа.
  static const Color wrongBorder = Color(0xFFF0A89C);

  /// Обводка пропуска.
  static const Color missedBorder = Color(0xFFE4C56A);

  /// Тёмный текст на светлой заливке.
  static const Color onStrong = Color(0xFF2C2418);

  /// Текст на медовом чипе пропуска.
  static const Color onMissed = Color(0xFF6B4A08);

  /// Заливка, чернила и обводка для статуса слова.
  static (Color fill, Color ink, Color border) tonesFor(
    RecitationWordStatus status,
  ) {
    switch (status) {
      case RecitationWordStatus.correct:
        return (correctFill, correctInk, correctBorder);
      case RecitationWordStatus.missing:
        return (missedFill, missedInk, missedBorder);
      case RecitationWordStatus.extra:
      case RecitationWordStatus.substituted:
        return (wrongFill, wrongInk, wrongBorder);
    }
  }
}

/// Арабские слова результата: мягкие чипы верно / ошибка / пропуск.
class RecitationHighlightedText extends StatelessWidget {
  /// Создаёт строку чипов по словам API.
  const RecitationHighlightedText({
    required this.words,
    this.fontSize = 26,
    this.showLegend = true,
    super.key,
  });

  /// Выровненные слова из [RecitationCheckResult].
  final List<RecitationWord> words;

  /// Кегль арабского текста на чипе.
  final double fontSize;

  /// Показать легенду, если есть ошибки или пропуски.
  final bool showLegend;

  @override
  Widget build(BuildContext context) {
    if (words.isEmpty) {
      return const SizedBox.shrink();
    }

    final needsLegend = words.any((word) => !word.isCorrect);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.85)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.end,
            runAlignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            textDirection: TextDirection.rtl,
            children: [
              for (final word in words)
                _WordChip(word: word, fontSize: fontSize),
            ],
          ),
          if (showLegend && needsLegend) ...[
            const SizedBox(height: 12),
            const _ResultLegend(),
          ],
        ],
      ),
    );
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({required this.word, required this.fontSize});

  final RecitationWord word;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final tones = RecitationResultColors.tonesFor(word.status);
    final caption = _captionFor(word);

    return Semantics(
      label: caption ?? 'верно',
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        decoration: BoxDecoration(
          color: tones.$1,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: tones.$3, width: 1.6),
          boxShadow: [
            BoxShadow(
              color: tones.$2.withValues(alpha: 0.10),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              word.displayText,
              style: arabicTextStyle(
                fontSize: fontSize,
                color: tones.$2,
              ).copyWith(height: 1.35, fontWeight: FontWeight.w700),
              textDirection: TextDirection.rtl,
              textScaler: LessonTextScale.of(context),
            ),
            const SizedBox(height: 4),
            Icon(_iconFor(word.status), size: 16, color: tones.$2),
            if (caption != null) ...[
              const SizedBox(height: 2),
              Text(
                caption,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: tones.$2,
                  height: 1.2,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static IconData _iconFor(RecitationWordStatus status) {
    switch (status) {
      case RecitationWordStatus.correct:
        return Icons.check_rounded;
      case RecitationWordStatus.missing:
        return Icons.horizontal_rule_rounded;
      case RecitationWordStatus.extra:
      case RecitationWordStatus.substituted:
        return Icons.close_rounded;
    }
  }

  static String? _captionFor(RecitationWord word) {
    switch (word.status) {
      case RecitationWordStatus.correct:
        return null;
      case RecitationWordStatus.missing:
        return 'не сказал';
      case RecitationWordStatus.extra:
        return 'лишнее';
      case RecitationWordStatus.substituted:
        final said = (word.actual ?? '').trim();
        return said.isEmpty ? 'ошибка' : 'ты сказал: $said';
    }
  }
}

class _ResultLegend extends StatelessWidget {
  const _ResultLegend();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 14,
      runSpacing: 6,
      children: const [
        _LegendItem(
          color: RecitationResultColors.correctInk,
          label: 'правильно',
        ),
        _LegendItem(color: RecitationResultColors.wrongInk, label: 'ошибка'),
        _LegendItem(
          color: RecitationResultColors.missedInk,
          label: 'пропустил',
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
