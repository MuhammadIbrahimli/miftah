import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/theme/app_theme.dart';

/// Базовый прямоугольник со shimmer-пульсацией.
class ShimmerBox extends StatelessWidget {
  /// Создаёт серый плейсхолдер с анимацией shimmer.
  const ShimmerBox({
    this.width,
    this.height,
    this.borderRadius = 8,
    this.shape = BoxShape.rectangle,
    super.key,
  });

  /// Ширина; `null` — растягивается по родителю.
  final double? width;

  /// Высота плейсхолдера.
  final double? height;

  /// Скругление углов (игнорируется для [BoxShape.circle]).
  final double borderRadius;

  /// Форма плейсхолдера.
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.border,
      highlightColor: AppColors.primaryLight.withValues(alpha: 0.85),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.border,
          shape: shape,
          borderRadius: shape == BoxShape.circle
              ? null
              : BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}
