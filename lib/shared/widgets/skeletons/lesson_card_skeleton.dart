import 'package:flutter/material.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import 'shimmer_box.dart';

/// Skeleton-карточка урока Soft Storybook.
class LessonCardSkeleton extends StatelessWidget {
  /// Создаёт плейсхолдер карточки урока.
  const LessonCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: const Row(
        children: [
          ShimmerBox(width: 40, height: 40, borderRadius: 12),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: double.infinity, height: 14, borderRadius: 6),
                SizedBox(height: 8),
                ShimmerBox(width: 60, height: 13, borderRadius: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Список skeleton-карточек уроков.
class LessonsListSkeleton extends StatelessWidget {
  /// Создаёт список из [itemCount] плейсхолдеров.
  const LessonsListSkeleton({this.itemCount = 6, super.key});

  /// Число плейсхолдеров.
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, AppSpacing.l),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, _) => const LessonCardSkeleton(),
    );
  }
}
