import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/profiles/domain/style/child_themes.dart';
import 'package:miftah/features/profiles/presentation/widgets/avatar_with_frame.dart';
import 'package:miftah/features/profiles/presentation/widgets/child_chrome_background.dart';
import 'package:miftah/features/profiles/domain/style/avatar_frames.dart';

void main() {
  testWidgets('ChildChromeBackground строится для всех тем', (tester) async {
    for (final themeId in ChildThemeId.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ChildChromeBackground(themeId: themeId)),
        ),
      );
      expect(find.byType(ChildChromeBackground), findsOneWidget);
    }
  });

  test('chromeGreetingGradient различает book и garden', () {
    final book = chromeGreetingGradient(ChildThemeId.book);
    final garden = chromeGreetingGradient(ChildThemeId.garden);
    expect(book.length, 2);
    expect(garden.length, 2);
    expect(book.first, isNot(equals(garden.first)));
  });

  test('chromeThemeSurface даёт каждой теме свой спокойный оттенок', () {
    final colors = {
      for (final themeId in ChildThemeId.values) chromeThemeSurface(themeId),
    };

    expect(colors, hasLength(ChildThemeId.values.length));
  });

  testWidgets('AvatarWithFrame рендерит star и ornament', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              AvatarWithFrame(
                initial: 'A',
                frameId: AvatarFrameId.star,
                size: 48,
              ),
              AvatarWithFrame(
                initial: 'B',
                frameId: AvatarFrameId.ornament,
                size: 48,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
  });
}
