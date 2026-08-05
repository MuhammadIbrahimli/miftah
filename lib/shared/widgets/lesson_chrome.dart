import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_radius.dart';
import '../../core/theme/app_theme.dart';

/// Общий заголовок урока Soft Storybook.
class LessonTopBar extends StatelessWidget {
  /// Создаёт верхнюю панель урока.
  const LessonTopBar({
    required this.title,
    this.subtitle,
    this.trailing,
    this.onBack,
    this.showBack = true,
    super.key,
  });

  /// Основной заголовок.
  final String title;

  /// Подзаголовок под названием.
  final String? subtitle;

  /// Виджет справа (прогресс, арабский текст и т.п.).
  final Widget? trailing;

  /// Обработчик «назад»; по умолчанию — [context.pop].
  final VoidCallback? onBack;

  /// Показывать ли кнопку «назад».
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(
          children: [
            if (showBack) ...[
              Material(
                color: AppColors.surface,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: onBack ?? () => context.pop(),
                  customBorder: const CircleBorder(),
                  child: Ink(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surface,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.chevron_left_rounded,
                      color: AppColors.primary,
                      size: 28,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.literata(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

/// Круглая кнопка воспроизведения аудио Soft Storybook.
class LessonAudioFab extends StatelessWidget {
  /// Создаёт кнопку аудио.
  const LessonAudioFab({
    required this.onPressed,
    this.isPlaying = false,
    this.icon = Icons.volume_up_rounded,
    this.size = 64,
    super.key,
  });

  /// Обработчик нажатия.
  final VoidCallback? onPressed;

  /// Активно ли воспроизведение (меняет цвет на accent).
  final bool isPlaying;

  /// Иконка внутри кнопки.
  final IconData icon;

  /// Диаметр кнопки.
  final double size;

  @override
  Widget build(BuildContext context) {
    final bg = isPlaying ? AppColors.secondary : AppColors.primary;
    final enabled = onPressed != null;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: bg.withValues(alpha: enabled ? 0.22 : 0.08),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: enabled ? bg : AppColors.letterLocked,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              isPlaying ? Icons.pause_rounded : icon,
              color: AppColors.surface,
              size: size * 0.4,
            ),
          ),
        ),
      ),
    );
  }
}

/// Полноширинная кнопка действия внизу урока Soft Storybook.
class LessonBottomAction extends StatelessWidget {
  /// Создаёт нижнюю кнопку.
  const LessonBottomAction({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.accentColor,
    super.key,
  });

  /// Текст кнопки.
  final String label;

  /// Обработчик; `null` — кнопка неактивна.
  final VoidCallback? onPressed;

  /// Показать индикатор загрузки.
  final bool isLoading;

  /// Цвет кнопки; по умолчанию [AppColors.primary].
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? AppColors.primary;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.button),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: color,
            borderRadius: BorderRadius.circular(AppRadius.button),
            child: InkWell(
              onTap: isLoading ? null : onPressed,
              borderRadius: BorderRadius.circular(AppRadius.button),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: Center(
                  child: isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.surface,
                          ),
                        )
                      : Text(
                          label,
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.surface,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
