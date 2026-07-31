import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';

/// Цветовая схема карточки модуля.
typedef ModuleColorScheme = ({Color bg, Color border, Color text});

/// Палитра карточек модулей из Figma.
ModuleColorScheme moduleColorScheme(String moduleId) {
  return switch (moduleId) {
    'alphabet' => (
      bg: const Color(0xFFEBF5F0),
      border: const Color(0xFFB0D9C5),
      text: const Color(0xFF2D6A4F),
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
    required this.icon,
    required this.accentColor,
    this.moduleId,
    this.completedLessons,
    this.totalLessons,
    this.onTap,
    super.key,
  });

  /// Название модуля.
  final String title;

  /// Прогресс модуля в процентах (0–100).
  final int progressPercent;

  /// Иконка модуля.
  final IconData icon;

  /// Акцентный цвет (fallback, если нет [moduleId]).
  final Color accentColor;

  /// Идентификатор модуля для палитры Figma.
  final String? moduleId;

  /// Число пройденных уроков.
  final int? completedLessons;

  /// Общее число уроков.
  final int? totalLessons;

  /// Обработчик нажатия.
  final VoidCallback? onTap;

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
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.border, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.07),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colors.bg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.border),
                  ),
                  child: Icon(icon, color: colors.text, size: 24),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: GoogleFonts.nunito(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (completedLessons != null && totalLessons != null)
                      Expanded(
                        child: Text(
                          '$completedLessons/$totalLessons уроков',
                          style: GoogleFonts.nunito(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    Text(
                      '$progressPercent%',
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: colors.text,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: fraction,
                    minHeight: 4,
                    backgroundColor: colors.bg,
                    valueColor: AlwaysStoppedAnimation(colors.text),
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
