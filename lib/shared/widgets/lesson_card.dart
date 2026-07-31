import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';
import 'progress_stars.dart';

/// Состояние урока для визуального оформления карточки.
enum LessonCardStatus {
  /// Урок завершён.
  completed,

  /// Текущий урок (продолжить).
  current,

  /// Заблокирован.
  locked,

  /// Доступен, но не текущий и не завершён.
  available,
}

/// Карточка урока с заголовком, звёздами и статусом.
class LessonCard extends StatelessWidget {
  /// Создаёт карточку урока.
  const LessonCard({
    required this.title,
    this.subtitle,
    this.stars = 0,
    this.progress = 0.0,
    this.onTap,
    this.isLocked = false,
    this.status,
    this.showContinueBadge = false,
    super.key,
  });

  /// Название урока.
  final String title;

  /// Подзаголовок (тип урока, описание).
  final String? subtitle;

  /// Количество заработанных звёзд (0–3).
  final int stars;

  /// Прогресс от 0.0 до 1.0.
  final double progress;

  /// Обработчик нажатия.
  final VoidCallback? onTap;

  /// Заблокирован ли урок.
  final bool isLocked;

  /// Явный статус; если `null` — выводится из [isLocked]/[progress].
  final LessonCardStatus? status;

  /// Показать бейдж «Продолжить».
  final bool showContinueBadge;

  LessonCardStatus get _resolvedStatus {
    if (status != null) {
      return status!;
    }
    if (isLocked) {
      return LessonCardStatus.locked;
    }
    if (progress >= 1.0) {
      return LessonCardStatus.completed;
    }
    return LessonCardStatus.available;
  }

  @override
  Widget build(BuildContext context) {
    final resolved = _resolvedStatus;
    final isDone = resolved == LessonCardStatus.completed;
    final isCurrent = resolved == LessonCardStatus.current;
    final locked = resolved == LessonCardStatus.locked;

    final borderColor = isCurrent
        ? AppColors.primary
        : isDone
        ? AppColors.success.withValues(alpha: 0.3)
        : AppColors.primary.withValues(alpha: 0.1);

    return Opacity(
      opacity: locked ? 0.5 : 1,
      child: Material(
        color: isCurrent ? AppColors.primaryLight : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: locked ? null : onTap,
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            decoration: BoxDecoration(
              color: isCurrent ? AppColors.primaryLight : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor, width: 1.5),
              boxShadow: isCurrent
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: isDone
                          ? const Color(0xFFE8F7F0)
                          : isCurrent
                          ? AppColors.primary
                          : const Color(0xFFF0F0F0),
                    ),
                    child: Icon(
                      isDone
                          ? Icons.check_circle_rounded
                          : isCurrent
                          ? Icons.play_circle_filled_rounded
                          : Icons.lock_rounded,
                      size: isLocked || locked ? 16 : 20,
                      color: isDone
                          ? AppColors.success
                          : isCurrent
                          ? Colors.white
                          : const Color(0xFF999999),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: locked
                                ? const Color(0xFF999999)
                                : AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        ProgressStars(count: stars, size: 13),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: GoogleFonts.nunito(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (showContinueBadge || isCurrent)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Продолжить',
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
