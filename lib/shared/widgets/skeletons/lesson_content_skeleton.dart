import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'shimmer_box.dart';

/// Универсальный skeleton содержимого урока.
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
                ShimmerBox(width: 36, height: 36, borderRadius: 12),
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
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                ),
                padding: const EdgeInsets.all(24),
                child: const Column(
                  children: [
                    ShimmerBox(width: 120, height: 120, borderRadius: 24),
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
                      height: 52,
                      borderRadius: 16,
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

/// Skeleton вкладки профиля ребёнка.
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
            ShimmerBox(width: double.infinity, height: 72, borderRadius: 16),
            SizedBox(height: 12),
            ShimmerBox(width: double.infinity, height: 72, borderRadius: 16),
          ],
        ),
      ),
    );
  }
}
