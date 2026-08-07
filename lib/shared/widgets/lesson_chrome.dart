import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/feedback/ui_feedback.dart';
import '../../core/theme/app_theme.dart';
import '../../theme/kids_ui.dart';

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
              KidsIconButton(
                icon: Icons.chevron_left_rounded,
                onPressed: onBack ?? () => context.pop(),
                size: 44,
                iconSize: 28,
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
                  if (subtitle case final subtitle?)
                    Text(
                      subtitle,
                      style: kidsUiTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// Пухлый круглый audio-FAB с тенью-подошвой (как KidsButton).
class LessonAudioFab extends ConsumerStatefulWidget {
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

  /// Диаметр лица кнопки.
  final double size;

  @override
  ConsumerState<LessonAudioFab> createState() => _LessonAudioFabState();
}

class _LessonAudioFabState extends ConsumerState<LessonAudioFab> {
  static const double _depth = 6;

  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  Color get _face =>
      widget.isPlaying ? AppColors.secondary : AppColors.primary;

  Color get _iconColor =>
      widget.isPlaying ? AppColors.primary : AppColors.surface;

  Color get _sole => Color.lerp(_face, Colors.black, 0.32)!;

  void _setPressed(bool value) {
    if (!_enabled || _pressed == value) {
      return;
    }
    setState(() => _pressed = value);
  }

  void _handleTap() {
    if (!_enabled) {
      return;
    }
    ref.read(uiFeedbackProvider).buttonTap();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final faceTop = _pressed && _enabled ? _depth : 0.0;
    final icon = widget.isPlaying ? Icons.pause_rounded : widget.icon;

    return Opacity(
      opacity: _enabled ? 1 : 0.45,
      child: SizedBox(
        width: widget.size,
        height: widget.size + _depth,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) {
            _setPressed(false);
            _handleTap();
          },
          onTapCancel: () => _setPressed(false),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: _depth,
                child: Container(
                  height: widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _sole,
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 70),
                curve: Curves.easeOut,
                left: 0,
                right: 0,
                top: faceTop,
                child: Container(
                  height: widget.size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _face,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: _face.withValues(alpha: 0.28),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: _iconColor, size: widget.size * 0.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Полноширинная 3D-кнопка действия внизу урока ([KidsButton]).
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
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: KidsButton(
          label: label,
          onPressed: onPressed,
          isLoading: isLoading,
          color: accentColor,
          height: 56,
          fontSize: 17,
        ),
      ),
    );
  }
}
