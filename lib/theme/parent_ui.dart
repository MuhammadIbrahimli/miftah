import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_theme.dart';

/// Цвета спокойного «взрослого» UI (кабинет родителя, PIN).
abstract final class ParentColors {
  /// Холодноватый фон кабинета.
  static const Color background = Color(0xFFF3F4F2);

  /// Поверхность карточек.
  static const Color surface = Color(0xFFFFFFFF);

  /// Приглушённый акцент (тот же green, чуть спокойнее в использовании).
  static const Color accent = AppColors.primary;

  /// Вторичный текст.
  static const Color muted = AppColors.textSecondary;

  /// Тонкая обводка.
  static const Color border = Color(0xFFE2E5E0);
}

/// Текст UI родителя: Fredoka, но легче и читаемее.
TextStyle parentTextStyle({
  double fontSize = 15,
  FontWeight fontWeight = FontWeight.w600,
  Color color = AppColors.textPrimary,
  double? height,
}) {
  return GoogleFonts.fredoka(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
  );
}

/// Верхняя панель кабинета родителя (без игровой 3D-кнопки).
class ParentTopBar extends StatelessWidget {
  /// Создаёт шапку.
  const ParentTopBar({
    required this.title,
    this.subtitle,
    this.onBack,
    this.trailing,
    super.key,
  });

  /// Заголовок.
  final String title;

  /// Подзаголовок.
  final String? subtitle;

  /// Назад; по умолчанию [context.pop].
  final VoidCallback? onBack;

  /// Виджет справа.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 16, 10),
        child: Row(
          children: [
            IconButton(
              onPressed: onBack ?? () => context.pop(),
              tooltip: 'Назад',
              style: IconButton.styleFrom(
                backgroundColor: ParentColors.surface,
                foregroundColor: ParentColors.accent,
                side: const BorderSide(color: ParentColors.border),
                shape: const CircleBorder(),
              ),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.literata(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: ParentColors.accent,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle case final subtitle?)
                    Text(
                      subtitle,
                      style: parentTextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: ParentColors.muted,
                      ),
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// Спокойная карточка секции (без пухлой игровой тени).
class ParentCard extends StatelessWidget {
  /// Создаёт карточку.
  const ParentCard({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.color = ParentColors.surface,
    super.key,
  });

  /// Содержимое.
  final Widget child;

  /// Отступы.
  final EdgeInsetsGeometry padding;

  /// Фон.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ParentColors.border),
        boxShadow: [
          BoxShadow(
            color: ParentColors.accent.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Вариант спокойной кнопки родителя.
enum ParentButtonVariant { filled, outline, danger }

/// Плоская кнопка без 3D-просадки — для взрослых экранов.
class ParentButton extends StatelessWidget {
  /// Создаёт кнопку.
  const ParentButton({
    required this.label,
    this.onPressed,
    this.variant = ParentButtonVariant.filled,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    super.key,
  });

  /// Подпись.
  final String label;

  /// Обработчик.
  final VoidCallback? onPressed;

  /// Стиль.
  final ParentButtonVariant variant;

  /// Иконка слева.
  final IconData? icon;

  /// Индикатор загрузки.
  final bool isLoading;

  /// На всю ширину.
  final bool expand;

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (variant) {
      ParentButtonVariant.filled => (
        ParentColors.accent,
        ParentColors.surface,
        Colors.transparent,
      ),
      ParentButtonVariant.outline => (
        ParentColors.surface,
        ParentColors.accent,
        ParentColors.border,
      ),
      ParentButtonVariant.danger => (
        AppColors.error.withValues(alpha: 0.1),
        AppColors.error,
        AppColors.error.withValues(alpha: 0.25),
      ),
    };

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: parentTextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
            ],
          );

    return Opacity(
      opacity: _enabled ? 1 : 0.45,
      child: SizedBox(
        width: expand ? double.infinity : null,
        height: 48,
        child: Material(
          color: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: border, width: 1.5),
          ),
          child: InkWell(
            onTap: !_enabled
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onPressed!();
                  },
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}
