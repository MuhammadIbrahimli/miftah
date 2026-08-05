import 'package:flutter/material.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_theme.dart';
import 'shimmer_box.dart';

/// Универсальный skeleton содержимого урока Soft Storybook.
class LessonContentSkeleton extends StatelessWidget {
  /// Создаёт плейсхолдер экрана урока.
  const LessonContentSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                ShimmerBox(width: 42, height: 42, shape: BoxShape.circle),
                SizedBox(width: 12),
                Expanded(child: ShimmerBox(height: 16, borderRadius: 6)),
                SizedBox(width: 12),
                ShimmerBox(width: 48, height: 16, borderRadius: 6),
              ],
            ),
            const SizedBox(height: 28),
            Expanded(
              child: Container(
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
                padding: const EdgeInsets.all(24),
                child: const Column(
                  children: [
                    ShimmerBox(
                      width: 120,
                      height: 120,
                      borderRadius: AppRadius.hero,
                    ),
                    SizedBox(height: 24),
                    ShimmerBox(
                      width: double.infinity,
                      height: 22,
                      borderRadius: 8,
                    ),
                    SizedBox(height: 12),
                    ShimmerBox(
                      width: double.infinity,
                      height: 14,
                      borderRadius: 6,
                    ),
                    SizedBox(height: 8),
                    ShimmerBox(width: 180, height: 14, borderRadius: 6),
                    Spacer(),
                    ShimmerBox(
                      width: double.infinity,
                      height: 54,
                      borderRadius: AppRadius.button,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton вкладки профиля ребёнка Soft Storybook.
class ChildProfileSkeleton extends StatelessWidget {
  /// Создаёт плейсхолдер вкладки профиля.
  const ChildProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 32, 24, 24),
        child: Column(
          children: [
            ShimmerBox(width: 88, height: 88, shape: BoxShape.circle),
            SizedBox(height: 16),
            ShimmerBox(width: 140, height: 22, borderRadius: 8),
            SizedBox(height: 8),
            ShimmerBox(width: 90, height: 14, borderRadius: 6),
            SizedBox(height: 32),
            ShimmerBox(
              width: double.infinity,
              height: 72,
              borderRadius: AppRadius.cardLarge,
            ),
            SizedBox(height: 12),
            ShimmerBox(
              width: double.infinity,
              height: 72,
              borderRadius: AppRadius.cardLarge,
            ),
          ],
        ),
      ),
    );
  }
}
