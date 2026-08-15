import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_theme.dart';

/// Иллюстрация Soft Storybook для шагов onboarding-квиза.
class OnboardingHeroImage extends StatelessWidget {
  /// Создаёт иллюстрацию с закруглением и мягкой тенью.
  const OnboardingHeroImage({
    required this.assetPath,
    this.aspectRatio = 4 / 3,
    this.fallbackIcon = Icons.menu_book_rounded,
    super.key,
  });

  /// Путь к PNG в `assets/images/`.
  final String assetPath;

  /// Соотношение сторон контейнера.
  final double aspectRatio;

  /// Иконка при ошибке загрузки.
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.hero),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.hero),
          child: Image.asset(
            assetPath,
            fit: BoxFit.cover,
            cacheWidth:
                (MediaQuery.sizeOf(context).width *
                        MediaQuery.devicePixelRatioOf(context))
                    .ceil(),
            errorBuilder: (_, _, _) => ColoredBox(
              color: AppColors.primaryLight,
              child: Center(
                child: Icon(fallbackIcon, size: 56, color: AppColors.primary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
