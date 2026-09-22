import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'surah_lesson_style.dart';

/// Дорожка звёзд: по одной на аят, золотая — прослушан или прочитан верно.
class SurahStarProgress extends StatelessWidget {
  /// Создаёт индикатор прогресса суры.
  const SurahStarProgress({
    required this.total,
    required this.learnedAyahs,
    required this.currentIndex,
    super.key,
  });

  /// Число аятов в суре.
  final int total;

  /// Индексы изученных аятов.
  final Set<int> learnedAyahs;

  /// Индекс активного аята (лёгкая обводка).
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    if (total <= 0) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
        decoration: BoxDecoration(
          color: SurahLessonColors.page.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: SurahLessonColors.accentBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.explore_rounded,
                  size: 16,
                  color: SurahLessonColors.accent,
                ),
                const SizedBox(width: 6),
                Text(
                  'Твой путь',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                Text(
                  'Аят ${currentIndex + 1} · ${learnedAyahs.length}/$total',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: SurahLessonColors.accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < total; i++) ...[
                    if (i > 0)
                      Container(
                        width: 10,
                        height: 2,
                        color: learnedAyahs.contains(i - 1)
                            ? SurahLessonColors.starGold
                            : SurahLessonColors.accentBorder,
                      ),
                    _StarTick(
                      isLearned: learnedAyahs.contains(i),
                      isCurrent: i == currentIndex,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StarTick extends StatelessWidget {
  const _StarTick({required this.isLearned, required this.isCurrent});

  final bool isLearned;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final color = isLearned
        ? SurahLessonColors.starGold
        : SurahLessonColors.accentBorder;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isLearned
            ? SurahLessonColors.starGold.withValues(alpha: 0.18)
            : SurahLessonColors.accentSoft,
        border: Border.all(
          color: isCurrent ? SurahLessonColors.karaokeBorder : color,
          width: isCurrent ? 2 : 1.2,
        ),
      ),
      child: Icon(
        isLearned ? Icons.star_rounded : Icons.star_outline_rounded,
        size: 16,
        color: color,
      ),
    );
  }
}
