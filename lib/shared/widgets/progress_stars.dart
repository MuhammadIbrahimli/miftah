import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Индикатор звёзд (0–3) для отображения результата урока.
class ProgressStars extends StatelessWidget {
  /// Создаёт индикатор с [count] закрашенных звёзд из [maxStars].
  const ProgressStars({
    required this.count,
    this.maxStars = 3,
    this.size = 24,
    super.key,
  }) : assert(count >= 0 && count <= maxStars);

  /// Количество заработанных звёзд.
  final int count;

  /// Максимальное количество звёзд.
  final int maxStars;

  /// Размер каждой звезды.
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxStars, (i) {
        final filled = i < count;
        return Icon(
          filled ? Icons.star_rounded : Icons.star_outline_rounded,
          color: filled ? AppColors.secondary : AppColors.border,
          size: size,
        );
      }),
    );
  }
}
