import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Пути к ассетам фирменного знака Miftah.
abstract final class MiftahLogoAssets {
  /// Знак для UI и app icon.
  static const String icon = 'assets/brand/miftah_logo_icon.png';

  /// Горизонтальный lockup: знак + надпись «Miftah».
  static const String wordmark = 'assets/brand/miftah_logo_wordmark.png';

  /// Полная композиция для маркетинга и store listings.
  static const String full = 'assets/brand/miftah_logo_full.png';
}

/// Способ отображения фирменного знака.
enum MiftahLogoStyle {
  /// Круглый бейдж с тенью — для splash и auth.
  badge,

  /// Плоское изображение без обводки.
  flat,
}

/// Фирменный знак Miftah (ключ-книга).
///
/// Использует сгенерированный Soft Storybook-ассет из [MiftahLogoAssets].
class MiftahLogo extends StatelessWidget {
  /// Создаёт логотип Miftah.
  const MiftahLogo({
    this.size = 72,
    this.variant = MiftahLogoVariant.icon,
    this.style = MiftahLogoStyle.badge,
    super.key,
  });

  /// Сторона квадрата / диаметр круглого бейджа.
  final double size;

  /// Вариант ассета.
  final MiftahLogoVariant variant;

  /// Стиль отображения.
  final MiftahLogoStyle style;

  @override
  Widget build(BuildContext context) {
    final asset = switch (variant) {
      MiftahLogoVariant.icon => MiftahLogoAssets.icon,
      MiftahLogoVariant.wordmark => MiftahLogoAssets.wordmark,
      MiftahLogoVariant.full => MiftahLogoAssets.full,
    };

    final aspectRatio = switch (variant) {
      MiftahLogoVariant.icon => 1.0,
      MiftahLogoVariant.wordmark => 16 / 9,
      MiftahLogoVariant.full => 1.0,
    };

    final image = Image.asset(
      asset,
      width: size,
      height: size / aspectRatio,
      fit: BoxFit.contain,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
      filterQuality: FilterQuality.low,
      semanticLabel: 'Miftah',
    );

    if (style == MiftahLogoStyle.flat || variant != MiftahLogoVariant.icon) {
      return image;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.14),
            blurRadius: size * 0.16,
            offset: Offset(0, size * 0.05),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: image,
    );
  }
}

/// Варианты фирменного знака.
enum MiftahLogoVariant {
  /// Ключ-книга — для UI и иконки приложения.
  icon,

  /// Горизонтальный lockup с надписью.
  wordmark,

  /// Полная иллюстрированная композиция.
  full,
}
