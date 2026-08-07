import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../theme/kids_ui.dart';

/// Вариант кнопки.
enum AppButtonVariant { primary, secondary }

/// Переиспользуемая кнопка приложения на базе [KidsButton].
class AppButton extends StatelessWidget {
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

  @override
  Widget build(BuildContext context) {
    if (variant == AppButtonVariant.secondary) {
      return KidsButton(
        label: label,
        onPressed: onPressed,
        isLoading: isLoading,
        icon: icon,
        variant: KidsButtonVariant.soft,
        height: 52,
        fontSize: 16,
      );
    }

    return KidsButton(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      icon: icon,
      color: AppColors.primary,
      height: 52,
      fontSize: 16,
    );
  }
}
