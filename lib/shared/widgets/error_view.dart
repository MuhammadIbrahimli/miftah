import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../theme/kids_ui.dart';

/// Единообразное представление ошибки Soft Storybook с кнопкой повтора.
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
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.error.withValues(alpha: 0.12),
              ),
              child: Icon(
                Icons.cloud_off_rounded,
                size: 40,
                color: AppColors.error.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            Text(
              'Что-то пошло не так',
              style: GoogleFonts.literata(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: kidsUiTextStyle(
                fontSize: 14,
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.l),
              SizedBox(
                width: 200,
                child: KidsButton(
                  label: 'Повторить',
                  onPressed: onRetry,
                  height: 50,
                  fontSize: 15,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
