import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';
import 'geometric_ornament.dart';

/// Декоративное пустое состояние с иллюстрацией и тёплым текстом.
class EmptyState extends StatelessWidget {
  /// Создаёт пустое состояние.
  const EmptyState({
    required this.title,
    this.subtitle,
    this.icon = Icons.inbox_rounded,
    this.child,
    super.key,
  });

  /// Основной текст.
  final String title;

  /// Дополнительное пояснение.
  final String? subtitle;

  /// Иконка в декоративном круге.
  final IconData icon;

  /// Опциональный виджет под текстом (например, CTA).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 112,
              height: 112,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  const Positioned(
                    top: -6,
                    left: -2,
                    child: GeometricOrnament(size: 28, backgroundOpacity: 0.55),
                  ),
                  const Positioned(
                    bottom: -4,
                    right: -4,
                    child: GeometricOrnament(size: 26, backgroundOpacity: 0.4),
                  ),
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryLight.withValues(alpha: 0.7),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(icon, size: 40, color: AppColors.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            if (child != null) ...[const SizedBox(height: 20), child!],
          ],
        ),
      ),
    );
  }
}
