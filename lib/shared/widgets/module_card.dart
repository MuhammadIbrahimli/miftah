import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_radius.dart';
import '../../core/theme/app_theme.dart';

/// Цветовая схема карточки модуля.
typedef ModuleColorScheme = ({Color bg, Color border, Color text});

/// Палитра карточек модулей Soft Storybook.
ModuleColorScheme moduleColorScheme(String moduleId) {
  return switch (moduleId) {
    'alphabet' => (
      bg: const Color(0xFFDBE7DC),
      border: const Color(0xFFB5C9B8),
      text: const Color(0xFF2F4F3E),
    ),
    'surahs' => (
      bg: const Color(0xFFFDF3E0),
      border: const Color(0xFFF0D090),
      text: const Color(0xFF8B6000),
    ),
    'prophets' || 'stories' => (
      bg: const Color(0xFFEAF0FA),
      border: const Color(0xFFB0C4E8),
      text: const Color(0xFF1A4080),
    ),
    'dua' || 'duas' => (
      bg: const Color(0xFFF5EEF8),
      border: const Color(0xFFC9AAE0),
      text: const Color(0xFF5A2080),
    ),
    _ => (
      bg: AppColors.primaryLight,
      border: AppColors.border,
      text: AppColors.primary,
    ),
  };
}

/// Карточка модуля: иконка, название и прогресс.
class ModuleCard extends StatelessWidget {
  /// Создаёт карточку модуля.
  const ModuleCard({
    required this.title,
    required this.progressPercent,
    required this.accentColor,
    this.icon,
    this.iconAsset,
    this.moduleId,
    this.completedLessons,
    this.totalLessons,
    this.onTap,
    this.isRecommended = false,
    super.key,
  }) : assert(icon != null || iconAsset != null);

  /// Название модуля.
  final String title;

  /// Прогресс модуля в процентах (0–100).
  final int progressPercent;

  /// Material-иконка модуля (fallback, если нет [iconAsset]).
  final IconData? icon;

  /// Путь к PNG-глифу модуля.
  final String? iconAsset;

  /// Акцентный цвет (fallback, если нет [moduleId]).
  final Color accentColor;

  /// Идентификатор модуля для палитры Soft Storybook.
  final String? moduleId;

  /// Число пройденных уроков.
  final int? completedLessons;

  /// Общее число уроков.
  final int? totalLessons;

  /// Обработчик нажатия.
  final VoidCallback? onTap;

  /// Показывает бейдж «Рекомендуем начать здесь».
  final bool isRecommended;

  @override
  Widget build(BuildContext context) {
    final colors = moduleId != null
        ? moduleColorScheme(moduleId!)
        : (
            bg: accentColor.withValues(alpha: 0.12),
            border: accentColor.withValues(alpha: 0.35),
            text: accentColor,
          );
    final fraction = (progressPercent.clamp(0, 100)) / 100.0;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.cardLarge),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.cardLarge),
            border: Border.all(
              color: isRecommended ? colors.text : colors.border,
              width: isRecommended ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.text.withValues(
                  alpha: isRecommended ? 0.14 : 0.08,
                ),
                blurRadius: isRecommended ? 18 : 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: colors.bg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: colors.border),
                      ),
                      alignment: Alignment.center,
                      child: iconAsset != null
                          ? Image.asset(
                              iconAsset!,
                              width: 28,
                              height: 28,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => Icon(
                                icon ?? Icons.school_rounded,
                                color: colors.text,
                                size: 26,
                              ),
                            )
                          : Icon(icon, color: colors.text, size: 26),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      title,
                      style: GoogleFonts.literata(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (completedLessons != null && totalLessons != null)
                          Expanded(
                            child: Text(
                              '$completedLessons/$totalLessons',
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          )
                        else
                          const Spacer(),
                        Text(
                          '$progressPercent%',
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: colors.text,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: fraction,
                        minHeight: 8,
                        backgroundColor: colors.bg,
                        valueColor: AlwaysStoppedAnimation(colors.text),
                      ),
                    ),
                  ],
                ),
              ),
              if (isRecommended)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.success.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      'Рекомендуем начать здесь',
                      style: GoogleFonts.nunito(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
