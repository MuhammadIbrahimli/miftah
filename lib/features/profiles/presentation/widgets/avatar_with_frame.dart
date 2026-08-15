import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/optimized_network_image.dart';
import '../../domain/style/avatar_frames.dart';

/// Круглый аватар с рамкой из каталога «Мой стиль».
class AvatarWithFrame extends StatelessWidget {
  /// Создаёт аватар [size] с рамкой [frameId].
  const AvatarWithFrame({
    required this.initial,
    required this.frameId,
    this.avatarUrl,
    this.size = 96,
    super.key,
  });

  /// URL картинки; если `null` — буква [initial].
  final String? avatarUrl;

  /// Буква-запасной вариант.
  final String initial;

  /// Выбранная рамка.
  final AvatarFrameId frameId;

  /// Диаметр аватара (без внешней рамки).
  final double size;

  @override
  Widget build(BuildContext context) {
    final scale = (size / 96).clamp(0.55, 1.0);
    final ring = switch (frameId) {
      AvatarFrameId.plain => _FrameStyle(
        borderColor: Colors.white,
        borderWidth: 3 * scale,
        outerColor: null,
        shadowColor: AppColors.primary.withValues(alpha: 0.16),
      ),
      AvatarFrameId.star => _FrameStyle(
        borderColor: AppColors.secondary,
        borderWidth: 3.5 * scale,
        outerColor: AppColors.starBadge,
        shadowColor: AppColors.secondary.withValues(alpha: 0.28),
      ),
      AvatarFrameId.ornament => _FrameStyle(
        borderColor: AppColors.primary,
        borderWidth: 3 * scale,
        outerColor: AppColors.primaryLight,
        shadowColor: AppColors.primary.withValues(alpha: 0.2),
      ),
    };

    final outerPad = ring.outerColor == null ? 0.0 : 3.0 * scale;

    Widget face = SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: avatarUrl != null
            ? OptimizedNetworkImage(
                url: avatarUrl!,
                width: size,
                height: size,
                cacheLogicalWidth: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _) =>
                    _LetterFace(initial: initial, size: size),
              )
            : _LetterFace(initial: initial, size: size),
      ),
    );

    face = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ring.borderColor, width: ring.borderWidth),
        boxShadow: [
          BoxShadow(
            color: ring.shadowColor,
            blurRadius: 10 * scale,
            offset: Offset(0, 4 * scale),
          ),
        ],
      ),
      child: face,
    );

    if (ring.outerColor == null) {
      return face;
    }

    return Container(
      padding: EdgeInsets.all(outerPad),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ring.outerColor!, width: 1.8 * scale),
      ),
      child: face,
    );
  }
}

class _FrameStyle {
  const _FrameStyle({
    required this.borderColor,
    required this.borderWidth,
    required this.outerColor,
    required this.shadowColor,
  });

  final Color borderColor;
  final double borderWidth;
  final Color? outerColor;
  final Color shadowColor;
}

class _LetterFace extends StatelessWidget {
  const _LetterFace({required this.initial, required this.size});

  final String initial;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.primaryLight,
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            fontFamily: 'Literata',
            fontSize: size * 0.38,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
