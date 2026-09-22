import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/lessons/domain/models/map_island.dart';
import 'package:miftah/features/lessons/presentation/modules_map_screen.dart';
import 'package:miftah/features/lessons/presentation/widgets/modules_map/module_island_node.dart';

void main() {
  testWidgets('ModulesMapScreen рисует острова и принимает тап', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1200));
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    MapIsland? tapped;
    const islands = [
      MapIsland(
        id: 'alphabet',
        title: 'Остров Букв',
        subtitle: 'Алфавит',
        accentColor: Color(0xFF2F8F6B),
        totalStars: 3,
        earnedStars: 1,
        isLocked: false,
        positionOffset: -0.78,
      ),
      MapIsland(
        id: 'surahs',
        title: 'Сад Корана',
        subtitle: 'Суры',
        accentColor: Color(0xFF2A9A9A),
        totalStars: 3,
        earnedStars: 0,
        isLocked: false,
        positionOffset: 0.78,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ModulesMapScreen(
            islands: islands,
            onIslandTap: (island) => tapped = island,
          ),
        ),
      ),
    );

    expect(find.byType(ModuleIslandNode), findsNWidgets(2));
    expect(find.text('Остров Букв'), findsOneWidget);
    expect(find.text('Сад Корана'), findsOneWidget);

    await tester.tap(find.text('Остров Букв'));
    await tester.pumpAndSettle();

    expect(tapped?.id, 'alphabet');
  });

  testWidgets('ModulesMapScreen показывает пустое состояние', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ModulesMapScreen(
            islands: const [],
            onIslandTap: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Пока нет доступных модулей'), findsOneWidget);
  });

  testWidgets('нижняя CTA продолжает рекомендованный остров', (tester) async {
    const island = MapIsland(
      id: 'alphabet',
      title: 'Остров Букв',
      subtitle: 'Алфавит',
      accentColor: Color(0xFF2F8F6B),
      totalStars: 3,
      earnedStars: 1,
      isLocked: false,
      positionOffset: -0.78,
    );
    String? continued;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ModulesMapScreen(
            islands: const [island],
            onIslandTap: (_) {},
            continueIsland: island,
            onContinue: (value) => continued = value.id,
          ),
        ),
      ),
    );

    expect(find.text('Продолжить'), findsOneWidget);
    expect(find.text('Остров Букв'), findsNWidgets(2));

    await tester.tap(find.text('Продолжить'));
    await tester.pump();

    expect(continued, 'alphabet');
  });
}
