import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/feedback/ui_feedback.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_theme.dart';
import '../shared/widgets/presentation_scope.dart';

/// Толщина «подошвы» 3D-кнопки.
const double _kKidsButtonDepth = 5;

/// Радиус скругления [KidsButton] (= [AppRadius.kidsButton]).
const double kKidsButtonRadius = AppRadius.kidsButton;

/// Радиус скругления [KidsCard] (= [AppRadius.kidsCard]).
const double kKidsCardRadius = AppRadius.kidsCard;

/// Мягкая объёмная тень для [KidsCard] из активной палитры.
List<BoxShadow> kidsCardShadows() => [
  BoxShadow(
    color: AppColors.primary.withValues(alpha: 0.10),
    blurRadius: 18,
    offset: const Offset(0, 10),
  ),
  BoxShadow(
    color: AppColors.primary.withValues(alpha: 0.07),
    blurRadius: 6,
    offset: const Offset(0, 3),
  ),
];

/// Визуальный вариант [KidsButton].
enum KidsButtonVariant {
  /// Заливка primary (основной CTA).
  filled,

  /// Светлая «мягкая» кнопка (Отмена / Позже / secondary).
  soft,

  /// Контурная на белом (Войти, второстепенные действия).
  outline,

  /// Деструктивное действие (Удалить).
  danger,
}

/// Стиль текста для детских игровых контролов (Fredoka).
TextStyle kidsUiTextStyle({
  double fontSize = 18,
  FontWeight fontWeight = FontWeight.w700,
  Color? color,
  double? height,
}) {
  return TextStyle(
    fontFamily: 'Fredoka',
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color ?? AppColors.surface,
    height: height,
  );
}

/// 3D-кнопка Soft Storybook: подошва, обводка, просадка + haptic/звук.
class KidsButton extends ConsumerStatefulWidget {
  /// Создаёт игровую 3D-кнопку.
  const KidsButton({
    required this.label,
    this.onPressed,
    this.variant = KidsButtonVariant.filled,
    this.color,
    this.foregroundColor,
    this.borderColor,
    this.height = 56,
    this.width,
    this.expand = true,
    this.icon,
    this.isLoading = false,
    this.fontSize = 17,
    this.padding = const EdgeInsets.symmetric(horizontal: 22),
    super.key,
  });

  /// Мягкая secondary-кнопка («Отмена», «Позже»).
  const KidsButton.soft({
    required this.label,
    this.onPressed,
    this.height = 52,
    this.width,
    this.expand = true,
    this.icon,
    this.isLoading = false,
    this.fontSize = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
    super.key,
  }) : variant = KidsButtonVariant.soft,
       color = null,
       foregroundColor = null,
       borderColor = null;

  /// Контурная кнопка.
  const KidsButton.outline({
    required this.label,
    this.onPressed,
    this.height = 52,
    this.width,
    this.expand = true,
    this.icon,
    this.isLoading = false,
    this.fontSize = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
    super.key,
  }) : variant = KidsButtonVariant.outline,
       color = null,
       foregroundColor = null,
       borderColor = null;

  /// Деструктивная кнопка.
  const KidsButton.danger({
    required this.label,
    this.onPressed,
    this.height = 52,
    this.width,
    this.expand = true,
    this.icon,
    this.isLoading = false,
    this.fontSize = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
    super.key,
  }) : variant = KidsButtonVariant.danger,
       color = null,
       foregroundColor = null,
       borderColor = null;

  /// Текст на кнопке.
  final String label;

  /// Обработчик нажатия. `null` — кнопка неактивна.
  final VoidCallback? onPressed;

  /// Пресет оформления.
  final KidsButtonVariant variant;

  /// Переопределение цвета лица (иначе из [variant]).
  final Color? color;

  /// Переопределение цвета текста/иконки.
  final Color? foregroundColor;

  /// Переопределение обводки.
  final Color? borderColor;

  /// Высота лица кнопки (без учёта 3D-тени).
  final double height;

  /// Фиксированная ширина.
  final double? width;

  /// Растягивать на всю ширину родителя.
  final bool expand;

  /// Опциональная иконка слева от текста.
  final IconData? icon;

  /// Показывает индикатор загрузки.
  final bool isLoading;

  /// Размер шрифта подписи.
  final double fontSize;

  /// Внутренние отступы лица.
  final EdgeInsetsGeometry padding;

  @override
  ConsumerState<KidsButton> createState() => _KidsButtonState();
}

class _KidsButtonState extends ConsumerState<KidsButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  ({Color face, Color fg, Color border, Color shadow}) get _palette {
    switch (widget.variant) {
      case KidsButtonVariant.filled:
        final face = widget.color ?? AppColors.primary;
        return (
          face: face,
          fg: widget.foregroundColor ?? AppColors.surface,
          border: widget.borderColor ?? Colors.white,
          shadow: Color.lerp(face, Colors.black, 0.28)!,
        );
      case KidsButtonVariant.soft:
        return (
          face: widget.color ?? AppColors.primaryLight,
          fg: widget.foregroundColor ?? AppColors.primary,
          border:
              widget.borderColor ??
              Color.lerp(AppColors.primary, Colors.white, 0.55)!,
          shadow: Color.lerp(AppColors.primary, Colors.white, 0.35)!,
        );
      case KidsButtonVariant.outline:
        return (
          face: widget.color ?? AppColors.surface,
          fg: widget.foregroundColor ?? AppColors.primary,
          border: widget.borderColor ?? AppColors.primary,
          shadow: Color.lerp(AppColors.primary, Colors.white, 0.72)!,
        );
      case KidsButtonVariant.danger:
        final face = widget.color ?? AppColors.error;
        return (
          face: face,
          fg: widget.foregroundColor ?? AppColors.surface,
          border: widget.borderColor ?? const Color(0xFFFFE8DE),
          shadow: Color.lerp(face, Colors.black, 0.28)!,
        );
    }
  }

  void _handleTap() {
    if (!_enabled) {
      return;
    }
    ref.read(uiFeedbackProvider).buttonTap();
    widget.onPressed?.call();
  }

  void _setPressed(bool value) {
    if (!_enabled || _pressed == value) {
      return;
    }
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final depth =
        PresentationScope.maybeOf(context)?.density.buttonDepth ??
        _kKidsButtonDepth;
    final faceOffset = _pressed && _enabled ? depth : 0.0;
    final hug = widget.width == null && !widget.expand;
    final palette = _palette;

    Widget buildContent() {
      if (widget.isLoading) {
        return SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2.5, color: palette.fg),
        );
      }

      final label = Text(
        widget.label,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: kidsUiTextStyle(
          fontSize: widget.fontSize,
          fontWeight: FontWeight.w700,
          color: palette.fg,
        ),
      );

      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.icon != null) ...[
            Icon(widget.icon, size: 22, color: palette.fg),
            const SizedBox(width: 8),
          ],
          if (hug) label else Flexible(child: label),
        ],
      );
    }

    Widget buildFace() {
      return Container(
        height: widget.height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette.face,
          borderRadius: BorderRadius.circular(kKidsButtonRadius),
          border: Border.all(color: palette.border, width: 2.5),
        ),
        padding: widget.padding,
        child: buildContent(),
      );
    }

    Widget stack = SizedBox(
      width: widget.width ?? (widget.expand ? double.infinity : null),
      height: widget.height + depth,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (hug)
            Align(
              alignment: Alignment.topCenter,
              child: Visibility(
                visible: false,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: buildFace(),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            top: depth,
            child: Container(
              height: widget.height,
              decoration: BoxDecoration(
                color: palette.shadow,
                borderRadius: BorderRadius.circular(kKidsButtonRadius),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 70),
            curve: Curves.easeOut,
            left: 0,
            right: 0,
            top: faceOffset,
            child: buildFace(),
          ),
        ],
      ),
    );

    if (hug) {
      stack = IntrinsicWidth(child: stack);
    }

    return Opacity(
      opacity: _enabled ? 1 : 0.45,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) {
          _setPressed(false);
          _handleTap();
        },
        onTapCancel: () => _setPressed(false),
        child: stack,
      ),
    );
  }
}

/// Круглая 3D-кнопка (назад, аудио, dismiss).
class KidsIconButton extends ConsumerStatefulWidget {
  /// Создаёт круглую игровую кнопку.
  const KidsIconButton({
    required this.icon,
    this.onPressed,
    this.size = 48,
    this.color,
    this.iconColor,
    this.borderColor,
    this.iconSize,
    super.key,
  });

  /// Иконка.
  final IconData icon;

  /// Обработчик; `null` — disabled.
  final VoidCallback? onPressed;

  /// Диаметр лица.
  final double size;

  /// Цвет лица; по умолчанию [AppColors.surface].
  final Color? color;

  /// Цвет иконки; по умолчанию [AppColors.primary].
  final Color? iconColor;

  /// Цвет обводки; по умолчанию [AppColors.border].
  final Color? borderColor;

  /// Размер иконки; по умолчанию ~42% от [size].
  final double? iconSize;

  @override
  ConsumerState<KidsIconButton> createState() => _KidsIconButtonState();
}

class _KidsIconButtonState extends ConsumerState<KidsIconButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  static const _depth = 3.0;

  void _handleTap() {
    if (!_enabled) {
      return;
    }
    ref.read(uiFeedbackProvider).buttonTap();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final face = widget.color ?? AppColors.surface;
    final iconColor = widget.iconColor ?? AppColors.primary;
    final borderColor = widget.borderColor ?? AppColors.border;
    final shadow = Color.lerp(face, Colors.black, 0.22)!;
    final faceTop = _pressed && _enabled ? _depth : 0.0;
    final iconSz = widget.iconSize ?? widget.size * 0.42;

    return Opacity(
      opacity: _enabled ? 1 : 0.45,
      child: SizedBox(
        width: widget.size,
        height: widget.size + _depth,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) {
            if (_enabled) {
              setState(() => _pressed = true);
            }
          },
          onTapUp: (_) {
            setState(() => _pressed = false);
            _handleTap();
          },
          onTapCancel: () => setState(() => _pressed = false),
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
                    color: shadow,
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
                    color: face,
                    border: Border.all(color: borderColor, width: 2),
                  ),
                  child: Icon(widget.icon, color: iconColor, size: iconSz),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Выбор-чип (табы auth, пол ребёнка) с 3D-эффектом в выбранном состоянии.
class KidsChip extends ConsumerWidget {
  /// Создаёт чип выбора.
  const KidsChip({
    required this.label,
    required this.selected,
    this.onTap,
    this.icon,
    super.key,
  });

  /// Подпись.
  final String label;

  /// Выбран ли чип.
  final bool selected;

  /// Обработчик.
  final VoidCallback? onTap;

  /// Опциональная иконка.
  final IconData? icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return KidsButton(
      label: label,
      onPressed: onTap == null
          ? null
          : () {
              onTap!();
            },
      variant: selected ? KidsButtonVariant.filled : KidsButtonVariant.soft,
      height: 48,
      fontSize: 15,
      expand: true,
      icon: icon,
      padding: const EdgeInsets.symmetric(horizontal: 14),
    );
  }
}

/// Пухлая детская карточка: белая подложка, мягкая объёмная тень.
class KidsCard extends StatelessWidget {
  /// Создаёт контейнер для игровых карточек.
  const KidsCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.width,
    this.height,
    this.border,
    this.clipBehavior = Clip.none,
    this.shadows,
    super.key,
  });

  /// Содержимое карточки.
  final Widget child;

  /// Опциональный тап по карточке.
  final VoidCallback? onTap;

  /// Внутренние отступы.
  final EdgeInsetsGeometry padding;

  /// Цвет фона; по умолчанию [AppColors.surface].
  final Color? color;

  /// Фиксированная ширина.
  final double? width;

  /// Фиксированная высота.
  final double? height;

  /// Опциональная обводка.
  final BoxBorder? border;

  /// Обрезка содержимого по скруглению.
  final Clip clipBehavior;

  /// Тень; `null` — [kidsCardShadows], пустой список — без тени.
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(kKidsCardRadius);
    final face = color ?? AppColors.surface;

    final body = Material(
      color: face,
      borderRadius: radius,
      clipBehavior: clipBehavior == Clip.none ? Clip.antiAlias : clipBehavior,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(borderRadius: radius, border: border),
          child: child,
        ),
      ),
    );

    final resolvedShadows = shadows ?? kidsCardShadows();
    if (resolvedShadows.isEmpty) {
      return body;
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: resolvedShadows,
      ),
      child: body,
    );
  }
}

/// Точки страниц (как в историях): активная удлиняется при перелистывании.
class KidsPageDots extends StatelessWidget {
  /// [currentIndex] — 0-based индекс текущей страницы.
  const KidsPageDots({
    required this.count,
    required this.currentIndex,
    this.onDotTap,
    this.activeColor,
    this.inactiveColor,
    this.activeWidth = 16,
    this.dotSize = 7,
    this.spacing = 4,
    super.key,
  }) : assert(count > 0);

  /// Число страниц.
  final int count;

  /// Текущая страница (0-based).
  final int currentIndex;

  /// Тап по точке — переход к странице.
  final ValueChanged<int>? onDotTap;

  /// Цвет активной точки; по умолчанию [AppColors.primary].
  final Color? activeColor;

  /// Цвет неактивных точек; по умолчанию [AppColors.primaryLight].
  final Color? inactiveColor;

  /// Ширина активной «капли».
  final double activeWidth;

  /// Диаметр / высота точки.
  final double dotSize;

  /// Отступ между точками.
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final active = activeColor ?? AppColors.primary;
    final inactive = inactiveColor ?? AppColors.primaryLight;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          Padding(
            padding: EdgeInsets.only(left: i == 0 ? 0 : spacing),
            child: GestureDetector(
              onTap: onDotTap == null ? null : () => onDotTap!(i),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                width: i == currentIndex ? activeWidth : dotSize,
                height: dotSize,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(dotSize),
                  color: i == currentIndex ? active : inactive,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Пухлый сегментный / pill-прогресс для уроков и квиза.
class KidsStepProgress extends StatelessWidget {
  /// [current] — текущий шаг (1…[total]), [total] — всего шагов.
  ///
  /// Если [segmented] = false — одна сплошная линия прогресса.
  /// Если [width] = null — бар растягивается на всю доступную ширину.
  const KidsStepProgress({
    required this.current,
    required this.total,
    this.width = 88,
    this.height = 10,
    this.activeColor,
    this.trackColor,
    this.segmented = true,
    this.showLabel = true,
    super.key,
  }) : assert(total > 0);

  /// Текущий шаг (1-based).
  final int current;

  /// Всего шагов.
  final int total;

  /// Ширина индикатора; `null` — на всю ширину родителя.
  final double? width;

  /// Высота сегментов / бара.
  final double height;

  /// Цвет заполнения; по умолчанию [AppColors.primary].
  final Color? activeColor;

  /// Цвет дорожки; по умолчанию [AppColors.primaryLight].
  final Color? trackColor;

  /// Делить ли прогресс на сегменты (`false` — сплошная полоса).
  final bool segmented;

  /// Показывать ли подпись `current/total`.
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final filled = current.clamp(0, total);
    final active = activeColor ?? AppColors.primary;
    final track = trackColor ?? AppColors.primaryLight;
    // Для квиза всегда сплошная полоса при segmented: false.
    final useSegments = segmented && total <= 8;

    final bar = SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: useSegments
          ? Row(
              children: [
                for (var i = 0; i < total; i++) ...[
                  if (i > 0) const SizedBox(width: 3),
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOut,
                      decoration: BoxDecoration(
                        color: i < filled ? active : track,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: Colors.white, width: 1.2),
                        boxShadow: i < filled
                            ? [
                                BoxShadow(
                                  color: active.withValues(alpha: 0.35),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),
                ],
              ],
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: track),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedFractionallySizedBox(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      widthFactor: (filled / total).clamp(0.0, 1.0),
                      heightFactor: 1,
                      alignment: Alignment.centerLeft,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              active,
                              Color.lerp(active, Colors.white, 0.18)!,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );

    if (!showLabel) {
      return bar;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$filled/$total',
          style: kidsUiTextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 5),
        bar,
      ],
    );
  }
}

/// Звёзды с поочерёдным «pop» появлением.
class AnimatedProgressStars extends StatefulWidget {
  /// Создаёт анимированные звёзды.
  const AnimatedProgressStars({
    required this.count,
    this.maxStars = 3,
    this.size = 40,
    this.staggerMs = 120,
    super.key,
  });

  /// Число закрашенных звёзд.
  final int count;

  /// Максимум звёзд.
  final int maxStars;

  /// Размер иконки.
  final double size;

  /// Задержка между появлением соседних звёзд.
  final int staggerMs;

  @override
  State<AnimatedProgressStars> createState() => _AnimatedProgressStarsState();
}

class _AnimatedProgressStarsState extends State<AnimatedProgressStars>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _scales;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.maxStars, (i) {
      return AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 420),
      );
    });
    _scales = _controllers
        .map(
          (c) => TweenSequence<double>([
            TweenSequenceItem(tween: Tween(begin: 0.2, end: 1.15), weight: 65),
            TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 35),
          ]).animate(c),
        )
        .toList();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      for (var i = 0; i < widget.maxStars; i++) {
        if (!mounted) {
          return;
        }
        if (i > 0) {
          await Future<void>.delayed(Duration(milliseconds: widget.staggerMs));
        }
        if (!mounted) {
          return;
        }
        await _controllers[i].forward();
      }
    });
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(widget.maxStars, (i) {
        final filled = i < widget.count;
        return ScaleTransition(
          scale: _scales[i],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              filled ? Icons.star_rounded : Icons.star_outline_rounded,
              color: filled ? AppColors.secondary : AppColors.border,
              size: widget.size,
            ),
          ),
        );
      }),
    );
  }
}
