import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../progress/domain/models/progress.dart';
import '../domain/models/lesson.dart';
import '../domain/models/module.dart';

/// Акценты модуля «Истории пророков» — Sky Blue (Visual DNA).
abstract final class _ProphetColors {
  static const Color accent = Color(0xFF1A4080);
  static const Color accentSoft = Color(0xFFEAF0FA);
  static const Color accentBorder = Color(0xFFB0C4E8);
  static const Color progressFill = Color(0xFF3D6BB3);
  static const Color locked = Color(0xFFA8B0C0);
}

String _chapterCountLabel(int count) {
  if (count <= 0) {
    return 'История для чтения';
  }
  final mod10 = count % 10;
  final mod100 = count % 100;
  if (mod10 == 1 && mod100 != 11) {
    return '$count глава';
  }
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return '$count главы';
  }
  return '$count глав';
}

String? _coverUrlFromLesson(Lesson lesson) {
  final chapters = [...?lesson.content.storyChapters]
    ..sort((a, b) => a.order.compareTo(b.order));
  for (final chapter in chapters) {
    final blocks = [...chapter.blocks]..sort((a, b) => a.order.compareTo(b.order));
    for (final block in blocks) {
      if (block.imageRef.isNotEmpty) {
        return block.imageRef;
      }
    }
  }
  return null;
}

/// Soft Storybook UI списка уроков модуля «Истории пророков».
class ProphetsModuleBody extends StatelessWidget {
  /// Создаёт экран историй для [childId].
  const ProphetsModuleBody({
    required this.childId,
    required this.module,
    required this.progressByLessonId,
    required this.totalPoints,
    super.key,
  });

  /// Идентификатор профиля ребёнка.
  final String childId;

  /// Модуль историй с уроками и сценами.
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
                  _ProphetsHeader(
                    title: 'Истории пророков',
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
                    'Отправимся в спокойное путешествие по историям.',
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
                        '/story-lesson/$childId/${continueLesson.id}',
                      ),
                    ),
                  const SizedBox(height: 24),
                  Text(
                    'Все истории',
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
              final chapters = [...?lesson.content.storyChapters]
                ..sort((a, b) => a.order.compareTo(b.order));
              final coverUrl = _coverUrlFromLesson(lesson);

              return _StoryCard(
                index: index + 1,
                title: lesson.title,
                chapterCount: chapters.length,
                coverUrl: coverUrl,
                learned: done,
                locked: locked,
                stars: stars,
                isCurrent: current?.id == lesson.id,
                onTap: locked
                    ? null
                    : () => context.push(
                        '/story-lesson/$childId/${lesson.id}',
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

class _ProphetsHeader extends StatelessWidget {
  const _ProphetsHeader({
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
              color: _ProphetColors.accent.withValues(alpha: 0.12),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.hero),
          child: Image.asset(
            'assets/images/prophets_hero.png',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const ColoredBox(
              color: _ProphetColors.accentSoft,
              child: Center(
                child: Icon(
                  Icons.auto_stories_rounded,
                  size: 56,
                  color: _ProphetColors.accent,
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
                '$completedCount из $total историй пройдено',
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
                color: _ProphetColors.accent,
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
            backgroundColor: _ProphetColors.accentSoft,
            valueColor: const AlwaysStoppedAnimation(
              _ProphetColors.progressFill,
            ),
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
    final chapters = [...?lesson.content.storyChapters]
      ..sort((a, b) => a.order.compareTo(b.order));
    final chapterCount = chapters.length;
    String? preview;
    for (final chapter in chapters) {
      final blocks = [...chapter.blocks]
        ..sort((a, b) => a.order.compareTo(b.order));
      for (final block in blocks) {
        final text = block.textContent;
        if (text != null && text.isNotEmpty) {
          preview = text;
          break;
        }
      }
      if (preview != null) {
        break;
      }
    }
    final subtitle = lastCompletedTitle != null
        ? 'После «$lastCompletedTitle»'
        : chapterCount > 0
        ? '${_chapterCountLabel(chapterCount)} · начнём здесь'
        : 'Начнём здесь';

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        boxShadow: [
          BoxShadow(
            color: _ProphetColors.accent.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Продолжить путешествие',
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
                  color: _ProphetColors.accentSoft,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _ProphetColors.accentBorder),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.auto_stories_rounded,
                  color: _ProphetColors.accent,
                  size: 28,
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
                    if (preview != null && preview.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        preview,
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: _ProphetColors.accent.withValues(alpha: 0.85),
                          height: 1.3,
                        ),
                        maxLines: 2,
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
                  backgroundColor: _ProphetColors.accent,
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
                  'Читать',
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

class _StoryCard extends StatelessWidget {
  const _StoryCard({
    required this.index,
    required this.title,
    required this.chapterCount,
    required this.learned,
    required this.locked,
    required this.stars,
    required this.isCurrent,
    this.coverUrl,
    this.onTap,
  });

  final int index;
  final String title;
  final int chapterCount;
  final String? coverUrl;
  final bool learned;
  final bool locked;
  final int stars;
  final bool isCurrent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bg = learned
        ? _ProphetColors.accentSoft
        : locked
        ? AppColors.background
        : AppColors.surface;
    final titleColor = locked ? _ProphetColors.locked : AppColors.primary;
    final borderColor = learned
        ? _ProphetColors.accentBorder
        : isCurrent
        ? _ProphetColors.progressFill.withValues(alpha: 0.45)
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
                      color: _ProphetColors.accent.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
            child: Row(
              children: [
                _CoverThumb(
                  index: index,
                  coverUrl: coverUrl,
                  locked: locked,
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
                        _chapterCountLabel(chapterCount),
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: locked
                              ? _ProphetColors.locked
                              : AppColors.textSecondary,
                        ),
                      ),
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
                    color: _ProphetColors.locked.withValues(alpha: 0.9),
                  )
                else if (isCurrent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _ProphetColors.accentSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Сейчас',
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: _ProphetColors.accent,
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

class _CoverThumb extends StatelessWidget {
  const _CoverThumb({
    required this.index,
    required this.locked,
    this.coverUrl,
  });

  final int index;
  final String? coverUrl;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: locked ? AppColors.inputFill : _ProphetColors.accentSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: locked ? AppColors.border : _ProphetColors.accentBorder,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        '$index',
        style: GoogleFonts.literata(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: locked ? _ProphetColors.locked : _ProphetColors.accent,
        ),
      ),
    );

    final url = coverUrl;
    if (url == null || url.isEmpty || locked) {
      return fallback;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 64,
        height: 64,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback,
          loadingBuilder: (context, child, progress) {
            if (progress == null) {
              return child;
            }
            return fallback;
          },
        ),
      ),
    );
  }
}
