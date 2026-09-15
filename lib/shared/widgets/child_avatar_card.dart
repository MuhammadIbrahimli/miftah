import 'package:flutter/material.dart';

import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/module_colors.dart';
import '../../features/profiles/domain/style/avatar_frames.dart';
import '../../features/profiles/presentation/widgets/avatar_with_frame.dart';
import '../../theme/kids_ui.dart';

/// Палитра аватаров Soft Storybook (fallback, если нет картинки).
const avatarPalette = <Color>[
  ModuleColors.alphabetAccent,
  ModuleColors.surahsAccent,
  ModuleColors.storiesAccent,
  ModuleColors.duaAccent,
  AppColors.success,
];

/// Карточка профиля ребёнка с аватаром и именем.
class ChildAvatarCard extends StatelessWidget {
  /// Создаёт карточку профиля ребёнка.
  const ChildAvatarCard({
    required this.name,
    this.subtitle,
    this.avatarUrl,
    this.frameId = AvatarFrameId.plain,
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

  /// Рамка аватара из «Мой стиль».
  final AvatarFrameId frameId;

  /// Индекс цвета аватара в [avatarPalette] (legacy; рамка важнее для UI).
  final int? colorIndex;

  /// Обработчик нажатия.
  final VoidCallback? onTap;

  /// Обработчик редактирования.
  final VoidCallback? onEdit;

  /// Обработчик удаления.
  final VoidCallback? onDelete;

  /// Выделена ли карточка.
  final bool isSelected;

  bool get _hasActions => onEdit != null || onDelete != null;

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return KidsCard(
      onTap: onTap,
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.zero,
      border: Border.all(
        color: isSelected ? AppColors.primary : AppColors.border,
        width: isSelected ? 1.5 : 1,
      ),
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
                AvatarWithFrame(
                  avatarUrl: avatarUrl,
                  initial: initial,
                  frameId: frameId,
                  size: 64,
                ),
                const SizedBox(height: 12),
                Text(
                  name,
                  style: TextStyle(
                    fontFamily: 'Literata',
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
                    style: kidsUiTextStyle(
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
                        style: kidsUiTextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  if (onDelete != null)
                    PopupMenuItem(
                      value: _ProfileCardAction.delete,
                      child: Text(
                        'Удалить',
                        style: kidsUiTextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.error,
                          fontSize: 14,
                        ),
                      ),
                    ),
                ],
                icon: Icon(
                  Icons.more_horiz_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
        ],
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
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryLight,
                  ),
                  child: Icon(
                    Icons.add_rounded,
                    size: 26,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Добавить',
                  style: kidsUiTextStyle(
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
