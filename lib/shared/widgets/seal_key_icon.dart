import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Печать с ключом — круглая обрезка без квадрата PNG.
class SealKeyIcon extends StatelessWidget {
  /// Создаёт иконку печати диаметром [size].
  const SealKeyIcon({required this.size, this.semanticLabel, super.key});

  /// Диаметр круга.
  final double size;

  /// Подпись для accessibility.
  final String? semanticLabel;

  static const _assetPath = 'assets/images/seal_key_book.png';

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Container(
        width: size,
        height: size,
        color: AppColors.starBadge,
        alignment: Alignment.center,
        child: Image.asset(
          _assetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
          cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
              .ceil()
              .clamp(1, 4096),
          filterQuality: FilterQuality.low,
          semanticLabel: semanticLabel,
          errorBuilder: (_, _, _) => Icon(
            Icons.vpn_key_rounded,
            size: size * 0.72,
            color: AppColors.secondary,
          ),
        ),
      ),
    );
  }
}
