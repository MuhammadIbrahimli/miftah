import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/lesson_text_scale.dart';
import '../../domain/models/ayah.dart';
import 'surah_lesson_style.dart';

/// Карточка аята: арабский текст, караоке-подсветка и «прятки».
class SurahAyahCard extends StatelessWidget {
  /// Создаёт карточку аята.
  const SurahAyahCard({
    required this.ayah,
    required this.isActive,
    required this.isHideMode,
    required this.isLearned,
    required this.onSelect,
    this.onListen,
    super.key,
  });

  /// Данные аята.
  final Ayah ayah;

  /// Это текущий аят караоке.
  final bool isActive;

  /// Режим «Прятки»: чужие аяты скрыты.
  final bool isHideMode;

  /// Аят уже в [learnedAyahs].
  final bool isLearned;

  /// Тап по карточке делает аят текущим.
  final VoidCallback onSelect;

  /// Запускает эталонное чтение именно этого аята.
  final VoidCallback? onListen;

  bool get _hideText => isHideMode && !isActive;

  Color get _cardFill {
    if (isActive) {
      return SurahLessonColors.karaokeFill;
    }
    return SurahLessonColors.page;
  }

  Color get _cardBorder {
    if (isActive) {
      return SurahLessonColors.karaokeBorder;
    }
    return SurahLessonColors.accentBorder;
  }

  Color get _cardShadow {
    return SurahLessonColors.accent;
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(SurahLessonColors.ayahCardRadius);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: _cardFill,
        borderRadius: radius,
        border: Border.all(
          color: _cardBorder,
          width: isActive ? 2.4 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: _cardShadow.withValues(alpha: isActive ? 0.18 : 0.07),
            blurRadius: isActive ? 24 : 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onSelect,
          borderRadius: radius,
          child: AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            child: isActive
                ? _ActiveAyahContent(
                    ayah: ayah,
                    isLearned: isLearned,
                    onListen: _hideText ? null : onListen,
                  )
                : _CompactAyahContent(
                    ayah: ayah,
                    isHideText: _hideText,
                    isLearned: isLearned,
                  ),
          ),
        ),
      ),
    );
  }
}

class _ActiveAyahContent extends StatelessWidget {
  const _ActiveAyahContent({
    required this.ayah,
    required this.isLearned,
    required this.onListen,
  });

  final Ayah ayah;
  final bool isLearned;
  final VoidCallback? onListen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _AyahNumberBadge(
                number: ayah.ayahNumber,
                isActive: true,
                isLearned: isLearned,
              ),
              const SizedBox(width: 10),
              const _LearningStepLabel(),
              const Spacer(),
              if (isLearned) const _EarnedStar(),
            ],
          ),
          const SizedBox(height: 16),
          _ArabicStage(text: ayah.arabicText),
          if (ayah.transliteration.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              ayah.transliteration,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
              textScaler: LessonTextScale.of(context),
            ),
          ],
          if (ayah.translationRu.isNotEmpty) ...[
            const SizedBox(height: 14),
            _MeaningPanel(text: ayah.translationRu),
          ],
          if (onListen != null) ...[
            const SizedBox(height: 16),
            _ListenAyahButton(onPressed: onListen!),
          ],
          if (isLearned) ...[
            const SizedBox(height: 12),
            const _LearnedAyahLabel(),
          ],
        ],
      ),
    );
  }
}

class _CompactAyahContent extends StatelessWidget {
  const _CompactAyahContent({
    required this.ayah,
    required this.isHideText,
    required this.isLearned,
  });

  final Ayah ayah;
  final bool isHideText;
  final bool isLearned;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        children: [
          _AyahNumberBadge(
            number: ayah.ayahNumber,
            isActive: false,
            isLearned: isLearned,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Аят ${ayah.ayahNumber}',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isHideText ? '• • • • •' : ayah.arabicText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: arabicTextStyle(
                    fontSize: isHideText ? 22 : 25,
                    color: isHideText
                        ? SurahLessonColors.accent.withValues(alpha: 0.45)
                        : AppColors.primary,
                  ).copyWith(
                    height: 1.45,
                    letterSpacing: isHideText ? 3 : null,
                  ),
                  textScaler: LessonTextScale.of(context),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 15,
            color: SurahLessonColors.accent.withValues(alpha: 0.65),
          ),
        ],
      ),
    );
  }
}

class _LearningStepLabel extends StatelessWidget {
  const _LearningStepLabel();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: SurahLessonColors.page.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SurahLessonColors.karaokeBorder),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.headphones_rounded,
            size: 15,
            color: SurahLessonColors.accent,
          ),
          SizedBox(width: 5),
          Text(
            'Слушай и повторяй',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: SurahLessonColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArabicStage extends StatelessWidget {
  const _ArabicStage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 128),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: SurahLessonColors.page.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: SurahLessonColors.karaokeBorder.withValues(alpha: 0.6),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: SurahLessonColors.accent.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -5,
            left: -2,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 18,
              color: SurahLessonColors.starGold.withValues(alpha: 0.7),
            ),
          ),
          Positioned(
            right: 0,
            bottom: -4,
            child: Icon(
              Icons.star_rounded,
              size: 16,
              color: SurahLessonColors.starGold.withValues(alpha: 0.55),
            ),
          ),
          Center(
            child: Text(
              text,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: arabicTextStyle(
                fontSize: 38,
                color: AppColors.primary,
              ).copyWith(height: 1.8),
              textScaler: LessonTextScale.of(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _MeaningPanel extends StatelessWidget {
  const _MeaningPanel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: SurahLessonColors.accentSoft.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: SurahLessonColors.accent,
            ),
            child: Icon(
              Icons.lightbulb_rounded,
              size: 17,
              color: AppColors.surface,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Что это значит',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: SurahLessonColors.accent,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  text,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.45,
                  ),
                  textScaler: LessonTextScale.of(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EarnedStar extends StatelessWidget {
  const _EarnedStar();

  @override
  Widget build(BuildContext context) {
    return const Icon(
      Icons.star_rounded,
      size: 26,
      color: SurahLessonColors.starGold,
    );
  }
}

class _ListenAyahButton extends StatelessWidget {
  const _ListenAyahButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Слушать этот аят',
      child: Material(
        color: SurahLessonColors.accentSoft,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: const ValueKey('surah_listen_ayah'),
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: SurahLessonColors.accentBorder),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.volume_up_rounded,
                  size: 20,
                  color: SurahLessonColors.accent,
                ),
                SizedBox(width: 8),
                Text(
                  'Слушать этот аят',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: SurahLessonColors.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LearnedAyahLabel extends StatelessWidget {
  const _LearnedAyahLabel();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        const Icon(
          Icons.star_rounded,
          size: 17,
          color: SurahLessonColors.starGold,
        ),
        const SizedBox(width: 5),
        Text(
          'Ты уже послушал этот аят',
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: SurahLessonColors.accent,
          ),
        ),
      ],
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
