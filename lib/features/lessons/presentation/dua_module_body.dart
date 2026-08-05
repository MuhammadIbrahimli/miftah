import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../progress/domain/models/progress.dart';
import '../domain/models/dua.dart';
import '../domain/models/lesson.dart';
import '../domain/models/module.dart';

/// Акценты модуля «Дуа» — Soft Lavender (Visual DNA).
abstract final class _DuaColors {
  static const Color accent = Color(0xFF5A2080);
  static const Color accentSoft = Color(0xFFF5EEF8);
  static const Color accentBorder = Color(0xFFC9AAE0);
  static const Color progressFill = Color(0xFF7A4AA8);
  static const Color locked = Color(0xFFB5A8C0);
}

String _duaCountLabel(int count) {
  if (count <= 0) {
    return 'Дуа для запоминания';
  }
  final mod10 = count % 10;
  final mod100 = count % 100;
  if (mod10 == 1 && mod100 != 11) {
    return '$count дуа';
  }
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return '$count дуа';
  }
  return '$count дуа';
}

/// Soft Storybook UI списка уроков модуля «Дуа».
class DuaModuleBody extends StatelessWidget {
  /// Создаёт экран дуа для [childId].
  const DuaModuleBody({
    required this.childId,
    required this.module,
    required this.progressByLessonId,
    required this.totalPoints,
    super.key,
  });

  /// Идентификатор профиля ребёнка.
  final String childId;

  /// Модуль дуа с уроками.
  final Module module;

  /// Прогресс по lessonId.
  final Map<String, Progress> progressByLessonId;

  /// Очки ребёнка для бейджа в шапке.
  final int totalPoints;

  @override
  Widget build(BuildContext context) {
    final lessons = [...module.lessons]
      ..sort((a, b) => a.order.compareTo(b.order));

    final completedCount = lessons
        .where((l) => progressByLessonId[l.id]?.completed ?? false)
        .length;
    final total = lessons.length;
    final percent = total == 0 ? 0 : ((completedCount / total) * 100).round();

    final current = _currentLesson(lessons);
    final continueLesson = current ?? (lessons.isEmpty ? null : lessons.last);
    final lastCompleted = lessons
        .where((l) => progressByLessonId[l.id]?.completed ?? false)
        .lastOrNull;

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
                  _DuaHeader(
                    title: 'Дуа и азкары',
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
                    'Тихо вспомним Аллаха добрыми словами.',
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ProgressSection(
                    completedCount: completedCount,
                    total: total,
                    percent: percent,
                  ),
                  const SizedBox(height: 18),
                  if (continueLesson != null)
                    _ContinueCard(
                      lesson: continueLesson,
                      lastCompletedTitle: lastCompleted?.title,
                      onContinue: () => context.push(
                        '/dua-lesson/$childId/${continueLesson.id}',
                      ),
                    ),
                  const SizedBox(height: 24),
                  Text(
                    'Все дуа',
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
          sliver: SliverList.separated(
            itemCount: lessons.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final lesson = lessons[index];
              final done = progressByLessonId[lesson.id]?.completed ?? false;
              final stars = progressByLessonId[lesson.id]?.stars ?? 0;
              final currentOrder = current?.order;
              final locked =
                  currentOrder != null &&
                  lesson.order > currentOrder &&
                  !done;
              final duas = lesson.content.dua ?? const <Dua>[];
              final firstDua = duas.firstOrNull;

              return _DuaCard(
                index: index + 1,
                title: lesson.title,
                duaCount: duas.length,
                arabicPreview: firstDua?.arabicText,
                learned: done,
                locked: locked,
                stars: stars,
                isCurrent: current?.id == lesson.id,
                onTap: locked
                    ? null
                    : () => context.push(
                        '/dua-lesson/$childId/${lesson.id}',
                      ),
              );
            },
          ),
        ),
      ],
    );
  }

  Lesson? _currentLesson(List<Lesson> lessons) {
    for (final lesson in lessons) {
      final done = progressByLessonId[lesson.id]?.completed ?? false;
      if (!done) {
        return lesson;
      }
    }
    return null;
  }
}

class _DuaHeader extends StatelessWidget {
  const _DuaHeader({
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
              color: _DuaColors.accent.withValues(alpha: 0.12),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.hero),
          child: Image.asset(
            'assets/images/dua_hero.png',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const ColoredBox(
              color: _DuaColors.accentSoft,
              child: Center(
                child: Icon(
                  Icons.favorite_rounded,
                  size: 56,
                  color: _DuaColors.accent,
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
    required this.completedCount,
    required this.total,
    required this.percent,
  });

  final int completedCount;
  final int total;
  final int percent;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$completedCount из $total дуа изучено',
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
                color: _DuaColors.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : completedCount / total,
            minHeight: 10,
            backgroundColor: _DuaColors.accentSoft,
            valueColor: const AlwaysStoppedAnimation(_DuaColors.progressFill),
          ),
        ),
      ],
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.lesson,
    required this.onContinue,
    this.lastCompletedTitle,
  });

  final Lesson lesson;
  final String? lastCompletedTitle;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final duas = lesson.content.dua ?? const <Dua>[];
    final first = duas.firstOrNull;
    final subtitle = lastCompletedTitle != null
        ? 'После «$lastCompletedTitle»'
        : duas.isNotEmpty
        ? '${_duaCountLabel(duas.length)} · начнём здесь'
        : 'Начнём здесь';

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        boxShadow: [
          BoxShadow(
            color: _DuaColors.accent.withValues(alpha: 0.08),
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
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _DuaColors.accentSoft,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _DuaColors.accentBorder),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.favorite_rounded,
                  color: _DuaColors.accent,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      style: GoogleFonts.literata(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (first != null && first.arabicText.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        first.arabicText,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: arabicTextStyle(
                          fontSize: 16,
                          color: _DuaColors.accent,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: onContinue,
                style: FilledButton.styleFrom(
                  backgroundColor: _DuaColors.accent,
                  foregroundColor: AppColors.surface,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.button),
                  ),
                ),
                child: Text(
                  'Учить',
                  style: GoogleFonts.nunito(
                    fontSize: 14,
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

class _DuaCard extends StatelessWidget {
  const _DuaCard({
    required this.index,
    required this.title,
    required this.duaCount,
    required this.learned,
    required this.locked,
    required this.stars,
    required this.isCurrent,
    this.arabicPreview,
    this.onTap,
  });

  final int index;
  final String title;
  final int duaCount;
  final String? arabicPreview;
  final bool learned;
  final bool locked;
  final int stars;
  final bool isCurrent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bg = learned
        ? _DuaColors.accentSoft
        : locked
        ? AppColors.background
        : AppColors.surface;
    final titleColor = locked ? _DuaColors.locked : AppColors.primary;
    final borderColor = learned
        ? _DuaColors.accentBorder
        : isCurrent
        ? _DuaColors.progressFill.withValues(alpha: 0.45)
        : AppColors.border;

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
            border: Border.all(color: borderColor, width: isCurrent ? 1.5 : 1),
            boxShadow: locked
                ? null
                : [
                    BoxShadow(
                      color: _DuaColors.accent.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: locked
                        ? AppColors.inputFill
                        : _DuaColors.accentSoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: locked
                          ? AppColors.border
                          : _DuaColors.accentBorder,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$index',
                    style: GoogleFonts.literata(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: locked ? _DuaColors.locked : _DuaColors.accent,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.literata(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _duaCountLabel(duaCount),
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: locked
                              ? _DuaColors.locked
                              : AppColors.textSecondary,
                        ),
                      ),
                      if (!locked &&
                          arabicPreview != null &&
                          arabicPreview!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          arabicPreview!,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          style: arabicTextStyle(
                            fontSize: 15,
                            color: _DuaColors.accent.withValues(alpha: 0.85),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (learned) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (i) {
                      final filled = i < stars.clamp(0, 3);
                      return Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: filled
                            ? AppColors.secondary
                            : AppColors.border,
                      );
                    }),
                  ),
                ] else if (locked)
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 18,
                    color: _DuaColors.locked.withValues(alpha: 0.9),
                  )
                else if (isCurrent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _DuaColors.accentSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Сейчас',
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: _DuaColors.accent,
                      ),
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
