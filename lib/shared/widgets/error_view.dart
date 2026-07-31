import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import 'app_button.dart';

/// Единообразное представление ошибки с кнопкой повтора.
class ErrorView extends StatelessWidget {
  /// Создаёт виджет ошибки.
  const ErrorView({required this.message, this.onRetry, super.key});

  /// Текст ошибки.
  final String message;

  /// Обработчик кнопки «Повторить». Если `null`, кнопка не показывается.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.l),
              SizedBox(
                width: 200,
                child: AppButton(label: 'Повторить', onPressed: onRetry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
