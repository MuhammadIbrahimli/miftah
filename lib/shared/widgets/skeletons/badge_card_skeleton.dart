import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'shimmer_box.dart';

/// Skeleton-карточка бейджа.
class BadgeCardSkeleton extends StatelessWidget {
  /// Создаёт плейсхолдер карточки бейджа.
  const BadgeCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.1),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.all(14),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ShimmerBox(width: 48, height: 48, borderRadius: 14),
          SizedBox(height: 12),
          ShimmerBox(width: double.infinity, height: 13, borderRadius: 5),
          SizedBox(height: 6),
          ShimmerBox(width: 80, height: 11, borderRadius: 4),
        ],
      ),
    );
  }
}

/// Skeleton экрана достижений: карточки статистики + сетка бейджей.
class AchievementsSkeleton extends StatelessWidget {
  /// Создаёт плейсхолдер экрана достижений.
  const AchievementsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      children: [
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.14),
              width: 1.5,
            ),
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
        const SizedBox(height: 14),
        const ShimmerBox(width: double.infinity, height: 72, borderRadius: 20),
        const SizedBox(height: 14),
        const ShimmerBox(width: double.infinity, height: 140, borderRadius: 20),
        const SizedBox(height: 28),
        const ShimmerBox(width: 70, height: 13, borderRadius: 4),
        const SizedBox(height: 12),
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
