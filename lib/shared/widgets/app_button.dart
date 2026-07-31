import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/feedback/ui_feedback.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_theme.dart';

/// Вариант кнопки.
enum AppButtonVariant { primary, secondary }

/// Переиспользуемая кнопка приложения с вариантами [primary] и [secondary].
class AppButton extends ConsumerWidget {
  /// Создаёт кнопку с заданным [label] и вариантом [variant].
  const AppButton({
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    super.key,
  });

  /// Текст кнопки.
  final String label;

  /// Обработчик нажатия. `null` = disabled.
  final VoidCallback? onPressed;

  /// Визуальный вариант кнопки.
  final AppButtonVariant variant;

  /// Показывает индикатор загрузки вместо текста.
  final bool isLoading;

  /// Опциональная иконка слева от текста.
  final IconData? icon;

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = isLoading
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          )
        : icon != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 8),
              Text(label),
            ],
          )
        : Text(label);

    void handlePress() {
      ref.read(uiFeedbackProvider).buttonTap();
      onPressed!();
    }

    return switch (variant) {
      AppButtonVariant.primary => ElevatedButton(
        onPressed: _enabled ? handlePress : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.surface,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.4),
          disabledForegroundColor: AppColors.surface.withValues(alpha: 0.6),
          minimumSize: const Size.fromHeight(52),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.buttonBorderRadius,
          ),
        ),
        child: child,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: _enabled ? handlePress : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.secondary,
          minimumSize: const Size.fromHeight(52),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.buttonBorderRadius,
          ),
          side: BorderSide(
            color: _enabled
                ? AppColors.secondary
                : AppColors.secondary.withValues(alpha: 0.4),
            width: 2,
          ),
        ),
        child: child,
      ),
    };
  }
}
