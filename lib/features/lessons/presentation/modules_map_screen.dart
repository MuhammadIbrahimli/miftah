import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../theme/kids_ui.dart';
import '../domain/models/map_island.dart';
import 'widgets/modules_map/module_island_node.dart';
import 'widgets/modules_map/modules_map_palette.dart';
import 'widgets/modules_map/modules_map_path_painter.dart';

/// Вертикальная карта островов (модулей) с тропинкой и bounce-островами.
class ModulesMapScreen extends StatelessWidget {
  /// Создаёт карту для списка [islands].
  const ModulesMapScreen({
    required this.islands,
    required this.onIslandTap,
    this.onIslandLongPress,
    this.continueIsland,
    this.onContinue,
    this.header,
    this.blendTopColor,
    this.emptyLabel = 'Пока нет доступных модулей',
    this.bottomPadding = 28,
    this.islandSlotHeight = 196,
    this.islandWidth = 156,
    this.topBlendHeight = 20,
    super.key,
  });

  /// Острова сверху вниз.
  final List<MapIsland> islands;

  /// Открытие модуля.
  final ValueChanged<MapIsland> onIslandTap;

  /// Долгое нажатие на остров.
  final ValueChanged<MapIsland>? onIslandLongPress;

  /// Остров, который предлагает продолжить нижняя плавающая CTA.
  final MapIsland? continueIsland;

  /// Открывает [continueIsland] по кнопке «Продолжить».
  final ValueChanged<MapIsland>? onContinue;

  /// Шапка над картой (профиль, приветствие) — внутри общего скролла.
  final Widget? header;

  /// Цвет мягкого перехода сверху карты в фон chrome.
  final Color? blendTopColor;

  /// Текст пустого состояния.
  final String emptyLabel;

  /// Внутренний отступ снизу карты (внутри песочного фона).
  final double bottomPadding;

  /// Вертикальный шаг между центрами островов.
  final double islandSlotHeight;

  /// Ширина виджета острова (для центрирования).
  final double islandWidth;

  /// Высота зоны плавного входа в карту сверху.
  final double topBlendHeight;

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final topColor = blendTopColor ?? AppColors.background;
    final hasContinue = continueIsland != null && onContinue != null;

    if (islands.isEmpty) {
      return CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          if (header != null) SliverToBoxAdapter(child: header),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                emptyLabel,
                style: kidsUiTextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final footer = bottomPadding + safeBottom + (hasContinue ? 84 : 0);
        final mapHeight =
            topBlendHeight + islands.length * islandSlotHeight + footer + 24;
        final centers = <Offset>[
          for (var i = 0; i < islands.length; i++)
            _centerFor(
              index: i,
              width: width,
              offset: islands[i].positionOffset,
            ),
        ];

        return Stack(
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                if (header != null)
                  SliverToBoxAdapter(
                    child: ColoredBox(color: topColor, child: header),
                  ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    width: width,
                    height: mapHeight,
                    child: Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: ModulesMapPathPainter(
                                islandCenters: centers,
                                blendTopColor: topColor,
                                topBlendHeight: topBlendHeight,
                              ),
                              isComplex: true,
                              willChange: false,
                            ),
                          ),
                        ),
                        for (var i = 0; i < islands.length; i++)
                          Positioned(
                            left: centers[i].dx - islandWidth / 2,
                            top: centers[i].dy - 78,
                            width: islandWidth,
                            child: RepaintBoundary(
                              child: ModuleIslandNode(
                                island: islands[i],
                                onTap: islands[i].isLocked
                                    ? null
                                    : () => onIslandTap(islands[i]),
                                onLongPress: onIslandLongPress == null
                                    ? null
                                    : () => onIslandLongPress!(islands[i]),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (hasContinue)
              Positioned(
                left: 16,
                right: 16,
                bottom: 12,
                child: SafeArea(
                  top: false,
                  child: _ContinueIslandButton(
                    island: continueIsland!,
                    onPressed: () => onContinue!(continueIsland!),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Offset _centerFor({
    required int index,
    required double width,
    required double offset,
  }) {
    final dx = width * (0.5 + offset * 0.26);
    final dy = topBlendHeight + islandSlotHeight * (index + 0.42);
    return Offset(
      dx.clamp(islandWidth / 2 + 12, width - islandWidth / 2 - 12),
      dy,
    );
  }
}

class _ContinueIslandButton extends StatelessWidget {
  const _ContinueIslandButton({required this.island, required this.onPressed});

  final MapIsland island;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Продолжить: ${island.title}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: AppColors.surface,
          child: InkWell(
            onTap: onPressed,
            child: Container(
              height: 64,
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: island.accentColor.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.directions_boat_rounded,
                    size: 21,
                    color: island.accentColor,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Продолжить путь',
                        style: kidsUiTextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        island.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Literata',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Text(
                    'Продолжить',
                    style: kidsUiTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.surface,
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
