import 'package:flutter/material.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import 'shimmer_box.dart';

/// Skeleton-карточка профиля ребёнка Soft Storybook.
class ChildAvatarCardSkeleton extends StatelessWidget {
  /// Создаёт плейсхолдер карточки профиля.
  const ChildAvatarCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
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
      padding: const EdgeInsets.symmetric(
        vertical: 24,
        horizontal: AppSpacing.m,
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ShimmerBox(width: 64, height: 64, shape: BoxShape.circle),
          SizedBox(height: 10),
          ShimmerBox(width: 72, height: 15, borderRadius: 6),
          SizedBox(height: AppSpacing.xs),
          ShimmerBox(width: 56, height: 12, borderRadius: 4),
        ],
      ),
    );
  }
}

/// Сетка skeleton-карточек профилей Soft Storybook.
class ProfilesGridSkeleton extends StatelessWidget {
  /// Создаёт сетку из [itemCount] плейсхолдеров.
  const ProfilesGridSkeleton({this.itemCount = 4, super.key});

  /// Число плейсхолдеров.
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 48, 24, 16),
        child: Column(
          children: [
            const ShimmerBox(width: 180, height: 22, borderRadius: 6),
            const SizedBox(height: 8),
            const ShimmerBox(width: 120, height: 13, borderRadius: 4),
            const SizedBox(height: 28),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.85,
                ),
                itemCount: itemCount,
                itemBuilder: (_, _) => const ChildAvatarCardSkeleton(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
