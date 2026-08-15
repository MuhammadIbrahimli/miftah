import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/theme/app_theme.dart';

/// Один shimmer-контроллер для группы плейсхолдеров.
class ShimmerGroup extends StatelessWidget {
  /// Создаёт общую shimmer-анимацию для всех вложенных [ShimmerBox].
  const ShimmerGroup({required this.child, super.key});

  /// Статичные плейсхолдеры группы.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.border,
      highlightColor: AppColors.surface,
      child: _ShimmerScope(child: child),
    );
  }
}

class _ShimmerScope extends InheritedWidget {
  const _ShimmerScope({required super.child});

  static bool contains(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShimmerScope>() != null;

  @override
  bool updateShouldNotify(_ShimmerScope oldWidget) => false;
}

/// Базовый прямоугольник со shimmer Soft Storybook.
class ShimmerBox extends StatelessWidget {
  /// Создаёт кремовый плейсхолдер с анимацией shimmer.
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
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.border,
        shape: shape,
        borderRadius: shape == BoxShape.circle
            ? null
            : BorderRadius.circular(borderRadius),
      ),
    );
    if (_ShimmerScope.contains(context)) {
      return box;
    }
    return Shimmer.fromColors(
      baseColor: AppColors.border,
      highlightColor: AppColors.surface,
      child: box,
    );
  }
}
