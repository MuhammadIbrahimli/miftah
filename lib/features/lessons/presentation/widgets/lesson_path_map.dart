import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/feedback/ui_feedback.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/module_icons.dart';
import '../../../../shared/widgets/optimized_network_image.dart';
import '../../../../theme/kids_ui.dart';
import '../../domain/models/lesson.dart';
import '../../domain/models/map_island.dart';
import 'lesson_path_geometry.dart';
import 'module_path_painter.dart';
import 'module_path_palette.dart';

/// Состояние островка на тропинке уроков.
enum LessonIslandStatus {
  /// Урок пройден.
  completed,

  /// Текущий доступный урок.
  current,

  /// Урок ещё закрыт.
  locked,
}

/// Узел тропинки уроков.
class LessonPathNode {
  /// Создаёт узел для [lesson].
  const LessonPathNode({
    required this.lesson,
    required this.glyph,
    required this.subtitle,
    required this.status,
    this.stars = 0,
  });

  /// Урок.
  final Lesson lesson;

  /// Крупный символ на островке (буква / номер суры).
  final String glyph;

  /// Подпись под островком.
  final String subtitle;

  /// Состояние.
  final LessonIslandStatus status;

  /// Звёзды прогресса.
  final int stars;
}

/// Собирает узлы тропинки по порядку уроков и прогрессу.
List<LessonPathNode> buildLessonPathNodes({
  required List<Lesson> lessons,
  required Map<String, bool> completedByLessonId,
  required String Function(Lesson lesson) glyphOf,
  required String Function(Lesson lesson) subtitleOf,
  Map<String, int> starsByLessonId = const {},
}) {
  final sorted = [...lessons]..sort((a, b) => a.order.compareTo(b.order));

  Lesson? currentLesson;
  for (final lesson in sorted) {
    if (!(completedByLessonId[lesson.id] ?? false)) {
      currentLesson = lesson;
      break;
    }
  }
  final currentOrder = currentLesson?.order;

  return [
    for (final lesson in sorted)
      LessonPathNode(
        lesson: lesson,
        glyph: glyphOf(lesson),
        subtitle: subtitleOf(lesson),
        status: () {
          final done = completedByLessonId[lesson.id] ?? false;
          if (done) {
            return LessonIslandStatus.completed;
          }
          if (currentOrder != null && lesson.order > currentOrder) {
            return LessonIslandStatus.locked;
          }
          return LessonIslandStatus.current;
        }(),
        stars: starsByLessonId[lesson.id] ?? 0,
      ),
  ];
}

/// Карта-тропинка уроков: скролл фона + островки + шапка.
class LessonPathMap extends StatelessWidget {
  /// Создаёт карту модуля.
  const LessonPathMap({
    required this.title,
    required this.nodes,
    required this.totalPoints,
    required this.theme,
    required this.onStartLesson,
    this.moduleId,
    this.avatarUrl,
    this.fallbackBackground = ModulePathPalette.fallback,
    this.islandSize = 76,
    this.nodeSpacing = 148,
    this.nodesPerTile = 5,
    this.completedIslandColor = ModulePathPalette.islandCompleted,
    this.currentIslandColor = ModulePathPalette.islandCurrent,
    this.lockedIslandColor = ModulePathPalette.islandLocked,
    super.key,
  });

  /// Заголовок модуля в шапке.
  final String title;

  /// Id модуля для [Hero] перелёта с карты островов.
  final String? moduleId;

  /// Узлы тропинки.
  final List<LessonPathNode> nodes;

  /// Очки ребёнка.
  final int totalPoints;

  /// Тематический декор фона модуля.
  final ModulePathTheme theme;

  /// Цвет «подложки» под картой.
  final Color fallbackBackground;

  /// Старт урока после диалога.
  final Future<void> Function(LessonPathNode node) onStartLesson;

  /// Аватар на текущем островке.
  final String? avatarUrl;

  final double islandSize;
  final double nodeSpacing;
  final int nodesPerTile;
  final Color completedIslandColor;
  final Color currentIslandColor;
  final Color lockedIslandColor;

  @override
  Widget build(BuildContext context) {
    final completedCount = nodes
        .where((n) => n.status == LessonIslandStatus.completed)
        .length;

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: fallbackBackground,
          child: nodes.isEmpty
              ? Center(
                  child: Text(
                    'В этом модуле пока нет уроков',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 16,
                      color: AppColors.primary,
                    ),
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final tileWidth = constraints.maxWidth;
                    final tileHeight = nodesPerTile * nodeSpacing;
                    final tileCount = LessonPathGeometry.tileCountFor(
                      nodes.length,
                      nodesPerTile: nodesPerTile,
                    );
                    final positions = LessonPathGeometry.islandPositions(
                      count: nodes.length,
                      tileCount: tileCount,
                      tileWidth: tileWidth,
                      tileHeight: tileHeight,
                      nodesPerTile: nodesPerTile,
                    );
                    final currentIndex = nodes.indexWhere(
                      (n) => n.status == LessonIslandStatus.current,
                    );

                    return _PathMapScroll(
                      tileWidth: tileWidth,
                      tileHeight: tileHeight,
                      tileCount: tileCount,
                      nodes: nodes,
                      positions: positions,
                      islandSize: islandSize,
                      currentIndex: currentIndex,
                      avatarUrl: avatarUrl,
                      topPadding: MediaQuery.paddingOf(context).top + 76,
                      theme: theme,
                      completedIslandColor: completedIslandColor,
                      currentIslandColor: currentIslandColor,
                      lockedIslandColor: lockedIslandColor,
                      onIslandTap: (node) =>
                          _showStartLessonDialog(context, node),
                    );
                  },
                ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: RepaintBoundary(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: _PathHeader(
                  title: title,
                  moduleId: moduleId,
                  totalPoints: totalPoints,
                  completedCount: completedCount,
                  totalLessons: nodes.length,
                  onBack: () => context.pop(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showStartLessonDialog(
    BuildContext context,
    LessonPathNode node,
  ) async {
    final started = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: KidsCard(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  node.glyph,
                  style: arabicLargeTextStyle(
                    fontSize: 48,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  node.lesson.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Literata',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  node.status == LessonIslandStatus.completed
                      ? 'Повторить урок'
                      : 'Готов начать урок?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                KidsButton(
                  label: node.status == LessonIslandStatus.completed
                      ? 'Повторить'
                      : 'Начать!',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                ),
                const SizedBox(height: 8),
                KidsButton.soft(
                  label: 'Позже',
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  expand: true,
                  height: 48,
                  fontSize: 15,
                ),
              ],
            ),
          ),
        );
      },
    );

    if (started == true && context.mounted) {
      await onStartLesson(node);
    }
  }
}

class _PathMapScroll extends StatefulWidget {
  const _PathMapScroll({
    required this.tileWidth,
    required this.tileHeight,
    required this.tileCount,
    required this.nodes,
    required this.positions,
    required this.islandSize,
    required this.currentIndex,
    required this.avatarUrl,
    required this.topPadding,
    required this.theme,
    required this.completedIslandColor,
    required this.currentIslandColor,
    required this.lockedIslandColor,
    required this.onIslandTap,
  });

  final double tileWidth;
  final double tileHeight;
  final int tileCount;
  final List<LessonPathNode> nodes;
  final List<Offset> positions;
  final double islandSize;
  final int currentIndex;
  final String? avatarUrl;
  final double topPadding;
  final ModulePathTheme theme;
  final Color completedIslandColor;
  final Color currentIslandColor;
  final Color lockedIslandColor;
  final ValueChanged<LessonPathNode> onIslandTap;

  @override
  State<_PathMapScroll> createState() => _PathMapScrollState();
}

class _PathMapScrollState extends State<_PathMapScroll> {
  final GlobalKey _currentKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCurrent());
  }

  void _scrollToCurrent() {
    final ctx = _currentKey.currentContext;
    if (ctx == null) {
      return;
    }
    Scrollable.ensureVisible(
      ctx,
      alignment: 0.45,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.tileHeight;
    // Верхний буфер кратен тайлу (место под шапку + тропа после последнего урока).
    final endTiles = (math.max(widget.topPadding + 48, h * 0.85) / h).ceil();
    final endBuffer = endTiles * h;
    const startBuffer = 40.0;
    final contentHeight = widget.tileCount * h;
    final mapHeight = endBuffer + contentHeight + startBuffer;

    final belowTiles = (startBuffer / h).ceil() + 1;
    final aboveTiles = endTiles;
    final paintCount = belowTiles + widget.tileCount + aboveTiles;
    final paintTop = endBuffer - aboveTiles * h;

    return SingleChildScrollView(
      controller: _scrollController,
      reverse: true,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 28),
      child: SizedBox(
        width: widget.tileWidth,
        height: mapHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              width: widget.tileWidth,
              top: paintTop,
              height: paintCount * h,
              child: Stack(
                children: [
                  for (var t = 0; t < paintCount; t++)
                    Positioned(
                      left: 0,
                      // t=0 — самый нижний тайл (ниже старта пути).
                      top: (paintCount - 1 - t) * h,
                      width: widget.tileWidth,
                      height: h,
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: CachedModulePathPainter(
                            tileIndex: t,
                            theme: widget.theme,
                          ),
                          isComplex: true,
                          willChange: false,
                          size: Size(widget.tileWidth, h),
                        ),
                      ),
                    ),
                  // Одна сплошная тропа поверх тайлов — без обрывов на стыках.
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: ContinuousModulePathPainter(tileHeight: h),
                        isComplex: true,
                        willChange: false,
                        size: Size(widget.tileWidth, paintCount * h),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            for (var i = 0; i < widget.nodes.length; i++)
              Positioned(
                left: widget.positions[i].dx - (widget.islandSize + 36) / 2,
                top:
                    endBuffer +
                    widget.positions[i].dy -
                    widget.islandSize / 2 -
                    (widget.nodes[i].status == LessonIslandStatus.current
                        ? 40
                        : 0),
                width: widget.islandSize + 36,
                child: RepaintBoundary(
                  child: KeyedSubtree(
                    key: ValueKey('lesson-island-${widget.nodes[i].lesson.id}'),
                    child: _LessonIsland(
                      key: i == widget.currentIndex ? _currentKey : null,
                      glyph: widget.nodes[i].glyph,
                      subtitle: widget.nodes[i].subtitle,
                      status: widget.nodes[i].status,
                      size: widget.islandSize,
                      avatarUrl: widget.avatarUrl,
                      completedColor: widget.completedIslandColor,
                      currentColor: widget.currentIslandColor,
                      lockedColor: widget.lockedIslandColor,
                      onTap: widget.nodes[i].status == LessonIslandStatus.locked
                          ? null
                          : () => widget.onIslandTap(widget.nodes[i]),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PathHeader extends StatelessWidget {
  const _PathHeader({
    required this.title,
    required this.totalPoints,
    required this.completedCount,
    required this.totalLessons,
    required this.onBack,
    this.moduleId,
  });

  final String title;
  final String? moduleId;
  final int totalPoints;
  final int completedCount;
  final int totalLessons;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    // Визуально совпадает с [LessonTopBar]: back 44, Literata 18, star chip.
    final accent = moduleId != null
        ? ModuleIcons.accentColorFor(moduleId!)
        : AppColors.primary;
    final iconAsset = moduleId != null ? ModuleIcons.assetFor(moduleId!) : null;
    final fallbackIcon = moduleId != null
        ? ModuleIcons.fallbackIconFor(moduleId!)
        : Icons.school_rounded;

    return Row(
      children: [
        KidsIconButton(
          icon: Icons.chevron_left_rounded,
          onPressed: onBack,
          size: 44,
          iconSize: 28,
        ),
        const SizedBox(width: 8),
        if (moduleId != null) ...[
          Hero(
            tag: MapIsland.heroTagFor(moduleId!),
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                alignment: Alignment.center,
                child: iconAsset != null
                    ? Image.asset(
                        iconAsset,
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            Icon(fallbackIcon, size: 22, color: accent),
                      )
                    : Icon(fallbackIcon, size: 22, color: accent),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Literata',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '$completedCount из $totalLessons уроков',
                style: kidsUiTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.starBadge,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.star_rounded,
                size: 16,
                color: AppColors.secondary.withValues(alpha: 0.95),
              ),
              const SizedBox(width: 4),
              Text(
                '$totalPoints',
                style: kidsUiTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LessonIsland extends StatefulWidget {
  const _LessonIsland({
    required this.glyph,
    required this.subtitle,
    required this.status,
    required this.size,
    required this.avatarUrl,
    required this.completedColor,
    required this.currentColor,
    required this.lockedColor,
    required this.onTap,
    super.key,
  });

  final String glyph;
  final String subtitle;
  final LessonIslandStatus status;
  final double size;
  final String? avatarUrl;
  final Color completedColor;
  final Color currentColor;
  final Color lockedColor;
  final VoidCallback? onTap;

  @override
  State<_LessonIsland> createState() => _LessonIslandState();
}

class _LessonIslandState extends State<_LessonIsland> {
  static const double _depth = 7;
  bool _pressed = false;

  bool get _enabled => widget.onTap != null;

  Color get _faceColor => switch (widget.status) {
    LessonIslandStatus.completed => widget.completedColor,
    LessonIslandStatus.current => widget.currentColor,
    LessonIslandStatus.locked => widget.lockedColor,
  };

  Color get _shadowColor => Color.lerp(_faceColor, Colors.black, 0.3)!;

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
    uiFeedbackOf(context)?.buttonTap();
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final isCurrent = widget.status == LessonIslandStatus.current;
    final island = _buildIslandBody();
    final body = isCurrent ? _PulsingIsland(child: island) : island;

    return SizedBox(
      width: widget.size + 36,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: widget.size + 8,
            height: widget.size + _depth + (isCurrent ? 44 : 0),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Positioned(top: isCurrent ? 40 : 0, child: body),
                if (isCurrent) ...[
                  const Positioned(top: 0, child: _HerePointer()),
                  Positioned(
                    top: 26,
                    child: _CurrentAvatarBadge(avatarUrl: widget.avatarUrl),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.subtitle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
              shadows: const [
                Shadow(
                  color: Color(0x99FFFFFF),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIslandBody() {
    final faceTop = _pressed && _enabled ? _depth : 0.0;
    final content = switch (widget.status) {
      LessonIslandStatus.completed => const _CompletedMarkPop(
        child: Icon(Icons.star_rounded, color: Colors.white, size: 34),
      ),
      LessonIslandStatus.locked => const Icon(
        Icons.lock_rounded,
        color: Colors.white,
        size: 28,
      ),
      LessonIslandStatus.current => Text(
        widget.glyph,
        textAlign: TextAlign.center,
        style: widget.glyph.length <= 2
            ? arabicLargeTextStyle(fontSize: 30, color: Colors.white)
            : TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
      ),
    };

    return AnimatedScale(
      scale: _pressed && _enabled ? 0.94 : 1,
      duration: const Duration(milliseconds: 80),
      curve: Curves.easeOut,
      child: SizedBox(
        width: widget.size,
        height: widget.size + _depth,
        child: GestureDetector(
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) {
            _setPressed(false);
            _handleTap();
          },
          onTapCancel: () => _setPressed(false),
          behavior: HitTestBehavior.opaque,
          child: Stack(
            // Иначе свечение/пульс обрезаются в квадрат.
            clipBehavior: Clip.none,
            children: [
              if (widget.status == LessonIslandStatus.current)
                Positioned(
                  left: -10,
                  top: faceTop - 10,
                  child: IgnorePointer(
                    child: Container(
                      width: widget.size + 20,
                      height: widget.size + 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: widget.currentColor.withValues(alpha: 0.35),
                            blurRadius: 14,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              // Непрозрачная «подошва» 3D.
              Positioned(
                left: 0,
                top: _depth,
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    color: _shadowColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              // Непрозрачное лицо островка.
              AnimatedPositioned(
                duration: const Duration(milliseconds: 70),
                curve: Curves.easeOut,
                left: 0,
                top: faceTop,
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _faceColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3.5),
                    boxShadow: [
                      BoxShadow(
                        color: Color.lerp(
                          _faceColor,
                          Colors.black,
                          0.25,
                        )!.withValues(alpha: 0.45),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: content,
                ),
              ),
              if (widget.status == LessonIslandStatus.completed)
                const Positioned(
                  right: 2,
                  bottom: 8,
                  child: _CompletedCheckBadge(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Бейдж «ты здесь» + стрелка вниз к текущему островку.
class _HerePointer extends StatefulWidget {
  const _HerePointer();

  @override
  State<_HerePointer> createState() => _HerePointerState();
}

class _HerePointerState extends State<_HerePointer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bob;
  late final Animation<double> _dy;

  @override
  void initState() {
    super.initState();
    _bob = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _dy = Tween<double>(
      begin: 0,
      end: 4,
    ).animate(CurvedAnimation(parent: _bob, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _dy,
      builder: (context, child) {
        return Transform.translate(offset: Offset(0, _dy.value), child: child);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.18),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              'ты здесь',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
          Icon(
            Icons.arrow_drop_down_rounded,
            size: 26,
            color: AppColors.secondary,
            shadows: [
              Shadow(color: Colors.white.withValues(alpha: 0.9), blurRadius: 2),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompletedCheckBadge extends StatelessWidget {
  const _CompletedCheckBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.success,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: const Icon(Icons.check_rounded, size: 13, color: Colors.white),
    );
  }
}

/// Pop-появление звезды на завершённом островке.
class _CompletedMarkPop extends StatefulWidget {
  const _CompletedMarkPop({required this.child});

  final Widget child;

  @override
  State<_CompletedMarkPop> createState() => _CompletedMarkPopState();
}

class _CompletedMarkPopState extends State<_CompletedMarkPop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.2, end: 1.18), weight: 65),
      TweenSequenceItem(tween: Tween(begin: 1.18, end: 1), weight: 35),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scale, child: widget.child);
  }
}

class _CurrentAvatarBadge extends StatelessWidget {
  const _CurrentAvatarBadge({required this.avatarUrl});

  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surface,
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: avatarUrl != null
          ? OptimizedNetworkImage(
              url: avatarUrl!,
              fit: BoxFit.cover,
              cacheLogicalWidth: 38,
              errorBuilder: (_, _) => Image.asset(
                'assets/images/mascot/mascot_happy.png',
                fit: BoxFit.cover,
                cacheWidth: (38 * MediaQuery.devicePixelRatioOf(context))
                    .ceil(),
              ),
            )
          : Image.asset(
              'assets/images/mascot/mascot_happy.png',
              fit: BoxFit.cover,
              cacheWidth: (38 * MediaQuery.devicePixelRatioOf(context)).ceil(),
            ),
    );
  }
}

class _PulsingIsland extends StatefulWidget {
  const _PulsingIsland({required this.child});

  final Widget child;

  @override
  State<_PulsingIsland> createState() => _PulsingIslandState();
}

class _PulsingIslandState extends State<_PulsingIsland>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _scale = Tween<double>(
      begin: 1,
      end: 1.07,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scale, child: widget.child);
  }
}
