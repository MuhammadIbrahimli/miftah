import 'package:flutter/material.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_theme.dart';
import 'shimmer_box.dart';

/// Skeleton-карточка бейджа Soft Storybook.
class BadgeCardSkeleton extends StatelessWidget {
  /// Создаёт плейсхолдер карточки бейджа.
  const BadgeCardSkeleton({super.key});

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
      padding: const EdgeInsets.all(14),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ShimmerBox(width: 48, height: 48, shape: BoxShape.circle),
          SizedBox(height: 12),
          ShimmerBox(width: double.infinity, height: 13, borderRadius: 5),
          SizedBox(height: 6),
          ShimmerBox(width: 80, height: 11, borderRadius: 4),
        ],
      ),
    );
  }
}

/// Skeleton экрана достижений Soft Storybook.
class AchievementsSkeleton extends StatelessWidget {
  /// Создаёт плейсхолдер экрана достижений.
  const AchievementsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 80),
      children: [
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.cardLarge),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ShimmerBox(width: 44, height: 44, shape: BoxShape.circle),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerBox(width: 100, height: 18, borderRadius: 6),
                        SizedBox(height: 6),
                        ShimmerBox(width: 80, height: 12, borderRadius: 4),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14),
              ShimmerBox(width: double.infinity, height: 10, borderRadius: 8),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const ShimmerBox(
          width: double.infinity,
          height: 72,
          borderRadius: AppRadius.cardLarge,
        ),
        const SizedBox(height: 12),
        const ShimmerBox(
          width: double.infinity,
          height: 140,
          borderRadius: AppRadius.cardLarge,
        ),
        const SizedBox(height: 24),
        const ShimmerBox(width: 90, height: 18, borderRadius: 6),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.92,
          ),
          itemCount: 4,
          itemBuilder: (_, _) => const BadgeCardSkeleton(),
        ),
      ],
    );
  }
}
