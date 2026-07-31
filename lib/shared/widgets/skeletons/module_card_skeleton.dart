import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'shimmer_box.dart';

/// Skeleton-карточка модуля (зеркало [ModuleCard]).
class ModuleCardSkeleton extends StatelessWidget {
  /// Создаёт плейсхолдер карточки модуля.
  const ModuleCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: 48, height: 48, borderRadius: 14),
          SizedBox(height: 12),
          ShimmerBox(width: double.infinity, height: 14, borderRadius: 6),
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
          SizedBox(height: 5),
          ShimmerBox(width: double.infinity, height: 4, borderRadius: 2),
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        const ShimmerBox(width: 80, height: 13, borderRadius: 4),
        const SizedBox(height: 14),
        GridView.builder(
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
        ),
      ],
    );
  }
}
