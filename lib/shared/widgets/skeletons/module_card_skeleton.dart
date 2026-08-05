import 'package:flutter/material.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_theme.dart';
import 'shimmer_box.dart';

/// Skeleton-карточка модуля Soft Storybook.
class ModuleCardSkeleton extends StatelessWidget {
  /// Создаёт плейсхолдер карточки модуля.
  const ModuleCardSkeleton({super.key});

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
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: 52, height: 52, borderRadius: 18),
          SizedBox(height: 14),
          ShimmerBox(width: double.infinity, height: 16, borderRadius: 6),
          SizedBox(height: 8),
          ShimmerBox(width: 90, height: 14, borderRadius: 6),
          Spacer(),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: ShimmerBox(height: 11, borderRadius: 4)),
              SizedBox(width: 12),
              ShimmerBox(width: 28, height: 11, borderRadius: 4),
            ],
          ),
          SizedBox(height: 6),
          ShimmerBox(width: double.infinity, height: 8, borderRadius: 99),
        ],
      ),
    );
  }
}

/// Сетка skeleton-карточек модулей.
class ModulesGridSkeleton extends StatelessWidget {
  /// Создаёт сетку из [itemCount] плейсхолдеров.
  const ModulesGridSkeleton({this.itemCount = 4, super.key});

  /// Число плейсхолдеров.
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemCount: itemCount,
      itemBuilder: (_, _) => const ModuleCardSkeleton(),
    );
  }
}
