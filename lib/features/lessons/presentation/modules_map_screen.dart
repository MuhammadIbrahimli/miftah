import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../theme/kids_ui.dart';
import '../domain/models/map_island.dart';
import 'widgets/modules_map/module_island_node.dart';
import 'widgets/modules_map/modules_map_path_painter.dart';

/// Вертикальная карта островов (модулей) с тропинкой и bounce-островами.
class ModulesMapScreen extends StatelessWidget {
  /// Создаёт карту для списка [islands].
  const ModulesMapScreen({
    required this.islands,
    required this.onIslandTap,
    this.onIslandLongPress,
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
        final footer = bottomPadding + safeBottom;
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

        return CustomScrollView(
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
