import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../progress/domain/models/progress.dart';
import '../domain/models/letter.dart';
import '../domain/models/lesson.dart';
import '../domain/models/module.dart';

/// Soft Storybook UI модуля уроков модуля «Алфавит».
class AlphabetModuleBody extends StatelessWidget {
  /// Создаёт экран алфавита для [childId].
  const AlphabetModuleBody({
    required this.childId,
    required this.module,
    required this.progressByLessonId,
    required this.totalPoints,
    super.key,
  });

  /// Идентификатор профиля ребёнка.
  final String childId;

  /// Модуль алфавита с уроками и буквами.
  final Module module;

  /// Прогресс по lessonId.
  final Map<String, Progress> progressByLessonId;

  /// Очки ребёнка для бейджа в шапке.
  final int totalPoints;

  @override
  Widget build(BuildContext context) {
    final tiles = _buildLetterTiles();
    final learnedCount = tiles.where((t) => t.learned).length;
    final totalLetters = tiles.length;
    final percent = totalLetters == 0
        ? 0
        : ((learnedCount / totalLetters) * 100).round();

    final continueLesson = _continueLesson();
    final lastStudied = _lastStudiedLetter(tiles, continueLesson);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AlphabetHeader(
                    title: 'Арабский алфавит',
                    totalPoints: totalPoints,
                    onBack: () => context.pop(),
                  ),
                  const SizedBox(height: 16),
                  const _HeroBanner(),
                  const SizedBox(height: 20),
                  Text(
                    'Ассаляму алейкум!',
                    style: GoogleFonts.literata(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Давай откроем новую букву сегодня.',
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ProgressSection(
                    learnedCount: learnedCount,
                    totalLetters: totalLetters,
                    percent: percent,
                  ),
                  const SizedBox(height: 18),
                  if (continueLesson != null && lastStudied != null)
                    _ContinueCard(
                      letter: lastStudied.glyph,
                      letterName: lastStudied.nameRu,
                      onContinue: () => context.push(
                        '/letter-lesson/$childId/${continueLesson.id}',
                      ),
                    ),
                  const SizedBox(height: 24),
                  Text(
                    'Все буквы',
                    style: GoogleFonts.literata(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '★ = изучено  •  замок = скоро',
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, AppSpacing.xxl),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final tile = tiles[index];
              return _LetterTile(
                glyph: tile.glyph,
                learned: tile.learned,
                locked: tile.locked,
                onTap: tile.locked
                    ? null
                    : () => context.push(
                        '/letter-lesson/$childId/${tile.lessonId}',
                      ),
              );
            }, childCount: tiles.length),
          ),
        ),
      ],
    );
  }

  List<_LetterTileData> _buildLetterTiles() {
    final lessons = [...module.lessons]
      ..sort((a, b) => a.order.compareTo(b.order));

    Lesson? currentLesson;
    for (final lesson in lessons) {
      final done = progressByLessonId[lesson.id]?.completed ?? false;
      if (!done) {
        currentLesson = lesson;
        break;
      }
    }

    final currentOrder = currentLesson?.order;
    final tiles = <_LetterTileData>[];

    for (final lesson in lessons) {
      final done = progressByLessonId[lesson.id]?.completed ?? false;
      final locked =
          currentOrder != null && lesson.order > currentOrder && !done;
      final letters = lesson.content.letters ?? const <Letter>[];

      for (final letter in letters) {
        tiles.add(
          _LetterTileData(
            glyph: _glyph(letter),
            nameRu: letter.nameRu,
            lessonId: lesson.id,
            learned: done,
            locked: locked,
          ),
        );
      }
    }

    return tiles;
  }

  Lesson? _continueLesson() {
    final lessons = [...module.lessons]
      ..sort((a, b) => a.order.compareTo(b.order));
    for (final lesson in lessons) {
      final done = progressByLessonId[lesson.id]?.completed ?? false;
      if (!done) {
        return lesson;
      }
    }
    return lessons.isEmpty ? null : lessons.last;
  }

  /// Буква для карточки «Продолжить»: первая буква текущего урока
  /// или последняя изученная.
  _LetterTileData? _lastStudiedLetter(
    List<_LetterTileData> tiles,
    Lesson? continueLesson,
  ) {
    if (tiles.isEmpty) {
      return null;
    }

    final learned = tiles.where((t) => t.learned).toList();
    if (learned.isNotEmpty) {
      return learned.last;
    }

    if (continueLesson != null) {
      final match = tiles.where((t) => t.lessonId == continueLesson.id);
      if (match.isNotEmpty) {
        return match.first;
      }
    }

    return tiles.first;
  }

  static String _glyph(Letter letter) {
    if (letter.formIsolated.isNotEmpty) {
      return letter.formIsolated;
    }
    return letter.letter;
  }
}

class _LetterTileData {
  const _LetterTileData({
    required this.glyph,
    required this.nameRu,
    required this.lessonId,
    required this.learned,
    required this.locked,
  });

  final String glyph;
  final String nameRu;
  final String lessonId;
  final bool learned;
  final bool locked;
}

class _AlphabetHeader extends StatelessWidget {
  const _AlphabetHeader({
    required this.title,
    required this.totalPoints,
    required this.onBack,
  });

  final String title;
  final int totalPoints;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Material(
          color: AppColors.surface,
          shape: const CircleBorder(),
          elevation: 0,
          shadowColor: AppColors.primary.withValues(alpha: 0.12),
          child: InkWell(
            onTap: onBack,
            customBorder: const CircleBorder(),
            child: Ink(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.chevron_left_rounded,
                color: AppColors.primary,
                size: 28,
              ),
            ),
          ),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.literata(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.starBadge,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.star_rounded,
                size: 16,
                color: AppColors.secondary.withValues(alpha: 0.95),
              ),
              const SizedBox(width: 4),
              Text(
                '$totalPoints',
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.hero),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.hero),
          child: Image.asset(
            'assets/images/alphabet_hero.png',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const ColoredBox(
              color: AppColors.primaryLight,
              child: Center(
                child: Icon(
                  Icons.menu_book_rounded,
                  size: 56,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressSection extends StatelessWidget {
  const _ProgressSection({
    required this.learnedCount,
    required this.totalLetters,
    required this.percent,
  });

  final int learnedCount;
  final int totalLetters;
  final int percent;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$learnedCount из $totalLetters букв изучено',
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Text(
              '$percent%',
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: totalLetters == 0 ? 0 : learnedCount / totalLetters,
            minHeight: 10,
            backgroundColor: AppColors.primaryLight,
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
          ),
        ),
      ],
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.letter,
    required this.letterName,
    required this.onContinue,
  });

  final String letter;
  final String letterName;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Продолжить обучение',
            style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      letter,
                      style: arabicLargeTextStyle(
                        fontSize: 48,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      'Буква $letterName — последний урок',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: onContinue,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.surface,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.button),
                  ),
                ),
                child: Text(
                  'Продолжить',
                  style: GoogleFonts.nunito(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile({
    required this.glyph,
    required this.learned,
    required this.locked,
    this.onTap,
  });

  final String glyph;
  final bool learned;
  final bool locked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bg = learned
        ? AppColors.primaryLight
        : locked
        ? AppColors.background
        : AppColors.surface;
    final fg = learned
        ? AppColors.primary
        : locked
        ? AppColors.letterLocked
        : AppColors.primary;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppRadius.cardLarge),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        child: Ink(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.cardLarge),
            border: Border.all(
              color: learned
                  ? AppColors.primary.withValues(alpha: 0.08)
                  : AppColors.border,
            ),
            boxShadow: locked
                ? null
                : [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Stack(
            children: [
              Center(
                child: Text(
                  glyph,
                  style: arabicLargeTextStyle(fontSize: 36, color: fg),
                ),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: learned
                    ? Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: AppColors.secondary.withValues(alpha: 0.9),
                      )
                    : locked
                    ? Icon(
                        Icons.lock_outline_rounded,
                        size: 12,
                        color: AppColors.letterLocked.withValues(alpha: 0.9),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
