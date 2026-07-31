import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';

/// Общий заголовок урока в стиле Figma (светлый бар с кнопкой «назад»).
class LessonTopBar extends StatelessWidget {
  /// Создаёт верхнюю панель урока.
  const LessonTopBar({
    required this.title,
    this.subtitle,
    this.trailing,
    this.onBack,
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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            bottom: BorderSide(
              color: AppColors.primary.withValues(alpha: 0.08),
            ),
          ),
        ),
        child: Row(
          children: [
            Material(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: onBack ?? () => context.pop(),
                borderRadius: BorderRadius.circular(12),
                child: const SizedBox(
                  width: 36,
                  height: 36,
                  child: Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: GoogleFonts.nunito(
                        fontSize: 11,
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

/// Круглая кнопка воспроизведения аудио в стиле Figma.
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
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: bg.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: bg,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, color: Colors.white, size: size * 0.4),
          ),
        ),
      ),
    );
  }
}
