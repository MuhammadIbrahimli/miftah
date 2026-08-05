import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';

/// Палитра аватаров Soft Storybook (fallback, если нет картинки).
const avatarPalette = <Color>[
  Color(0xFF2F4F3E),
  Color(0xFF8B6000),
  Color(0xFF1A4080),
  Color(0xFF5A2080),
  Color(0xFF5A9E78),
];

/// Карточка профиля ребёнка с аватаром и именем.
class ChildAvatarCard extends StatelessWidget {
  /// Создаёт карточку профиля ребёнка.
  const ChildAvatarCard({
    required this.name,
    this.subtitle,
    this.avatarUrl,
    this.colorIndex,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.isSelected = false,
    super.key,
  });

  /// Имя ребёнка.
  final String name;

  /// Подпись под именем (например, возрастная группа).
  final String? subtitle;

  /// URL аватара. Если `null`, отображается первая буква имени.
  final String? avatarUrl;

  /// Индекс цвета аватара в [avatarPalette]. Если `null` — из хэша имени.
  final int? colorIndex;

  /// Обработчик нажатия.
  final VoidCallback? onTap;

  /// Обработчик редактирования.
  final VoidCallback? onEdit;

  /// Обработчик удаления.
  final VoidCallback? onDelete;

  /// Выделена ли карточка.
  final bool isSelected;

  Color get _avatarColor {
    final index = colorIndex ?? name.hashCode.abs();
    return avatarPalette[index % avatarPalette.length];
  }

  bool get _hasActions => onEdit != null || onDelete != null;

  @override
  Widget build(BuildContext context) {
    final color = _avatarColor;
    final radius = BorderRadius.circular(AppRadius.cardLarge);

    return Material(
      color: AppColors.surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.m,
                _hasActions ? 28 : 22,
                AppSpacing.m,
                18,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _AvatarCircle(
                    name: name,
                    avatarUrl: avatarUrl,
                    color: color,
                    size: 64,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    name,
                    style: GoogleFonts.literata(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppColors.primary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: GoogleFonts.nunito(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            if (_hasActions)
              Positioned(
                top: 2,
                right: 2,
                child: PopupMenuButton<_ProfileCardAction>(
                  tooltip: 'Действия с профилем',
                  padding: EdgeInsets.zero,
                  offset: const Offset(0, 36),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  color: AppColors.surface,
                  elevation: 2,
                  onSelected: (action) {
                    switch (action) {
                      case _ProfileCardAction.edit:
                        onEdit?.call();
                      case _ProfileCardAction.delete:
                        onDelete?.call();
                    }
                  },
                  itemBuilder: (context) => [
                    if (onEdit != null)
                      PopupMenuItem(
                        value: _ProfileCardAction.edit,
                        child: Text(
                          'Изменить',
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    if (onDelete != null)
                      PopupMenuItem(
                        value: _ProfileCardAction.delete,
                        child: Text(
                          'Удалить',
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w600,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                  ],
                  icon: const Icon(
                    Icons.more_horiz_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Круглый аватар: картинка или буква имени.
class _AvatarCircle extends StatelessWidget {
  const _AvatarCircle({
    required this.name,
    required this.color,
    required this.size,
    this.avatarUrl,
  });

  final String name;
  final String? avatarUrl;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: avatarUrl != null
            ? Image.network(
                avatarUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _LetterFallback(
                  name: name,
                  color: color,
                  size: size,
                ),
              )
            : _LetterFallback(name: name, color: color, size: size),
      ),
    );
  }
}

class _LetterFallback extends StatelessWidget {
  const _LetterFallback({
    required this.name,
    required this.color,
    required this.size,
  });

  final String name;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: color,
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: GoogleFonts.literata(
            color: AppColors.surface,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.4,
          ),
        ),
      ),
    );
  }
}

enum _ProfileCardAction { edit, delete }

/// Карточка «Добавить» с пунктирной рамкой.
class AddProfileCard extends StatelessWidget {
  /// Создаёт карточку добавления профиля.
  const AddProfileCard({required this.onTap, super.key});

  /// Обработчик нажатия.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.cardLarge);

    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: CustomPaint(
          painter: _DashedBorderPainter(
            color: AppColors.primary.withValues(alpha: 0.25),
            radius: AppRadius.cardLarge,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryLight,
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    size: 26,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Добавить',
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.75, 0.75, size.width - 1.5, size.height - 1.5),
      Radius.circular(radius),
    );
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0, metric.length)),
          paint,
        );
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
