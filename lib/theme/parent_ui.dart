import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_radius.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_theme.dart';

/// Цвета спокойного «взрослого» UI (кабинет родителя, PIN).
abstract final class ParentColors {
  /// Холодноватый фон кабинета.
  static const Color background = Color(0xFFF3F4F2);

  /// Поверхность карточек.
  static const Color surface = Color(0xFFFFFFFF);

  /// Приглушённый акцент кабинета — тёмная олива, не детский CTA.
  static const Color accent = Color(0xFF2F4F3E);

  /// Мягкая подложка иконок и чипов в кабинете.
  static const Color accentLight = Color(0xFFDBE7DC);

  /// Вторичный текст.
  static Color get muted => AppColors.textSecondary;

  /// Тонкая обводка.
  static const Color border = Color(0xFFE2E5E0);
}

/// Текст UI родителя: Fredoka, но легче и читаемее.
TextStyle parentTextStyle({
  double fontSize = 15,
  FontWeight fontWeight = FontWeight.w600,
  Color? color,
  double? height,
}) {
  return TextStyle(
    fontFamily: 'Fredoka',
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color ?? AppColors.textPrimary,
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
                    style: TextStyle(
                      fontFamily: 'Literata',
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

/// Нижний отступ прокрутки с учётом системной панели жестов.
EdgeInsets parentScrollPadding(BuildContext context) {
  final bottom = MediaQuery.viewPaddingOf(context).bottom;
  return EdgeInsets.fromLTRB(
    AppSpacing.m + 4,
    AppSpacing.xs,
    AppSpacing.m + 4,
    AppSpacing.l + 4 + bottom,
  );
}

/// Карточка секции настроек.
class ParentSectionCard extends StatelessWidget {
  /// Создаёт карточку секции.
  const ParentSectionCard({required this.children, this.title, super.key});

  /// Заголовок секции.
  final String? title;

  /// Строки секции.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Text(
                title!,
                style: TextStyle(
                  fontFamily: 'Literata',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: ParentColors.accent,
                ),
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}

/// Строка настройки в кабинете родителя.
class ParentSettingRow extends StatelessWidget {
  /// Создаёт строку.
  const ParentSettingRow({
    required this.icon,
    required this.label,
    this.value,
    this.color,
    this.onTap,
    this.isLoading = false,
    super.key,
  });

  /// Иконка слева.
  final IconData icon;

  /// Подпись.
  final String label;

  /// Значение справа.
  final String? value;

  /// Цвет акцента (для опасных действий).
  final Color? color;

  /// Обработчик нажатия.
  final VoidCallback? onTap;

  /// Индикатор загрузки.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final textColor = color ?? AppColors.textPrimary;
    final iconColor = color ?? ParentColors.accent;
    final iconBg = color == null
        ? ParentColors.accentLight
        : color!.withValues(alpha: 0.12);
    final semanticsLabel = value == null ? label : '$label, $value';

    return Semantics(
      button: onTap != null,
      label: semanticsLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: AppSpacing.s + 3,
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(AppRadius.small + 2),
                    ),
                    child: Icon(icon, size: 17, color: iconColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: parentTextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ),
                  if (isLoading)
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: textColor,
                      ),
                    )
                  else ...[
                    if (value != null)
                      Flexible(
                        child: Text(
                          value!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: parentTextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: ParentColors.muted,
                          ),
                        ),
                      ),
                    if (onTap != null) ...[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: ParentColors.muted.withValues(alpha: 0.85),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Разделитель строк настроек.
class ParentSettingDivider extends StatelessWidget {
  /// Создаёт разделитель.
  const ParentSettingDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Divider(height: 1, thickness: 1, color: ParentColors.border),
    );
  }
}

/// Ошибка кабинета родителя.
class ParentErrorView extends StatelessWidget {
  /// Создаёт блок ошибки.
  const ParentErrorView({required this.message, this.onRetry, super.key});

  /// Текст ошибки.
  final String message;

  /// Повтор загрузки.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off_rounded, size: 40, color: AppColors.error),
          const SizedBox(height: AppSpacing.m),
          Text(
            'Не удалось загрузить кабинет',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Literata',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: ParentColors.accent,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: parentTextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: ParentColors.muted,
              height: 1.4,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: AppSpacing.l),
            ParentButton(
              label: 'Повторить',
              onPressed: onRetry,
              variant: ParentButtonVariant.outline,
            ),
          ],
        ],
      ),
    );
  }
}

/// Пустое состояние кабинета родителя.
class ParentEmptyState extends StatelessWidget {
  /// Создаёт пустое состояние.
  const ParentEmptyState({
    required this.title,
    this.subtitle,
    this.icon = Icons.inbox_rounded,
    this.action,
    super.key,
  });

  /// Заголовок.
  final String title;

  /// Пояснение.
  final String? subtitle;

  /// Иконка.
  final IconData icon;

  /// Действие под текстом.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ParentColors.accentLight,
            ),
            child: Icon(icon, color: ParentColors.accent),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Literata',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: ParentColors.accent,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: parentTextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: ParentColors.muted,
                height: 1.4,
              ),
            ),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

/// Диалог подтверждения в стиле родителя.
Future<bool> showParentConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Подтвердить',
  ParentButtonVariant confirmVariant = ParentButtonVariant.filled,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: ParentColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Literata',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: ParentColors.accent,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: parentTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: ParentColors.muted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              ParentButton(
                label: confirmLabel,
                variant: confirmVariant,
                onPressed: () => Navigator.of(dialogContext).pop(true),
              ),
              const SizedBox(height: 10),
              ParentButton(
                label: 'Отмена',
                variant: ParentButtonVariant.outline,
                onPressed: () => Navigator.of(dialogContext).pop(false),
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}
