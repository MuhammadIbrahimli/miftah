import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/feedback/ui_feedback.dart';
import '../../core/theme/app_theme.dart';
import '../../theme/kids_ui.dart';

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

/// Карточка модуля: tilt/press, пульс для recommended.
class ModuleCard extends StatefulWidget {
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

  /// Показывает бейдж «Рекомендуем» и пульсирующую обводку.
  final bool isRecommended;

  @override
  State<ModuleCard> createState() => _ModuleCardState();
}

class _ModuleCardState extends State<ModuleCard>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (widget.isRecommended) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant ModuleCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRecommended && !oldWidget.isRecommended) {
      _pulse.repeat(reverse: true);
    } else if (!widget.isRecommended && oldWidget.isRecommended) {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (widget.onTap == null || _pressed == value) {
      return;
    }
    setState(() => _pressed = value);
  }

  void _handleTap() {
    if (widget.onTap == null) {
      return;
    }
    uiFeedbackOf(context)?.buttonTap();
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.moduleId != null
        ? moduleColorScheme(widget.moduleId!)
        : (
            bg: widget.accentColor.withValues(alpha: 0.12),
            border: widget.accentColor.withValues(alpha: 0.35),
            text: widget.accentColor,
          );
    final fraction = (widget.progressPercent.clamp(0, 100)) / 100.0;

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final pulse = widget.isRecommended
            ? Curves.easeInOut.transform(_pulse.value)
            : 0.0;
        final borderColor = widget.isRecommended
            ? Color.lerp(colors.border, colors.text, 0.35 + pulse * 0.55)!
            : colors.border;
        final borderWidth = widget.isRecommended ? 2.0 + pulse * 1.6 : 1.5;
        final glow = widget.isRecommended
            ? BoxShadow(
                color: colors.text.withValues(alpha: 0.12 + pulse * 0.18),
                blurRadius: 8 + pulse * 10,
                spreadRadius: pulse * 1.2,
                offset: const Offset(0, 2),
              )
            : null;

        return AnimatedScale(
          scale: _pressed ? 0.96 : 1,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          child: Transform.rotate(
            angle: _pressed ? -0.028 : 0,
            child: GestureDetector(
              onTapDown: (_) => _setPressed(true),
              onTapUp: (_) {
                _setPressed(false);
                _handleTap();
              },
              onTapCancel: () => _setPressed(false),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(kKidsCardRadius),
                  boxShadow: [
                    ...kKidsCardShadows,
                    ?glow,
                  ],
                ),
                child: Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(kKidsCardRadius),
                  clipBehavior: Clip.antiAlias,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(kKidsCardRadius),
                      border: Border.all(
                        color: borderColor,
                        width: borderWidth,
                      ),
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: Stack(
        children: [
          Column(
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
                child: widget.iconAsset != null
                    ? Image.asset(
                        widget.iconAsset!,
                        width: 28,
                        height: 28,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Icon(
                          widget.icon ?? Icons.school_rounded,
                          color: colors.text,
                          size: 26,
                        ),
                      )
                    : Icon(widget.icon, color: colors.text, size: 26),
              ),
              const SizedBox(height: 14),
              Text(
                widget.title,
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
                  if (widget.completedLessons != null &&
                      widget.totalLessons != null)
                    Expanded(
                      child: Text(
                        '${widget.completedLessons}/${widget.totalLessons}',
                        style: kidsUiTextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  Text(
                    '${widget.progressPercent}%',
                    style: kidsUiTextStyle(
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
          if (widget.isRecommended)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  'Старт',
                  style: kidsUiTextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.success,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
