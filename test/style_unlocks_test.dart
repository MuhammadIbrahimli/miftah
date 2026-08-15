import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/features/profiles/domain/style/avatar_frames.dart';
import 'package:miftah/features/profiles/domain/style/child_palettes.dart';
import 'package:miftah/features/profiles/domain/style/style_unlocks.dart';

void main() {
  Child child({int points = 0, int streak = 0, String paletteId = 'olive'}) {
    return Child(
      id: 'c1',
      parentId: 1,
      name: 'Ахмад',
      age: 7,
      avatarId: 'boy_1',
      paletteId: paletteId,
      themeId: 'book',
      avatarFrameId: 'plain',
      currentStreak: streak,
      totalPoints: points,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );
  }

  group('StyleUnlockRequirement', () {
    test('olive и plain открыты сразу', () {
      const req = StyleUnlockRequirement();
      expect(req.isMet(points: 0, streak: 0), isTrue);
    });

    test('sky — очки или streak', () {
      const req = StyleUnlockRequirement(minPoints: 25, minStreak: 2);
      expect(req.isMet(points: 10, streak: 1), isFalse);
      expect(req.isMet(points: 25, streak: 0), isTrue);
      expect(req.isMet(points: 0, streak: 2), isTrue);
    });
  });

  group('StyleUnlockAccess', () {
    test('новый профиль: только olive и plain', () {
      final access = StyleUnlockAccess.fromChild(child());

      expect(access.canSelectPalette(ChildPaletteId.olive), isTrue);
      expect(access.canSelectPalette(ChildPaletteId.sky), isFalse);
      expect(access.canSelectFrame(AvatarFrameId.plain), isTrue);
      expect(access.canSelectFrame(AvatarFrameId.star), isFalse);
    });

    test('активная палитра остаётся доступной', () {
      final access = StyleUnlockAccess.fromChild(
        child(points: 0, paletteId: 'lavender'),
      );

      expect(access.canSelectPalette(ChildPaletteId.lavender), isTrue);
      expect(access.canSelectPalette(ChildPaletteId.rose), isFalse);
    });

    test('достаточно очков открывает sand и ornament', () {
      final access = StyleUnlockAccess.fromChild(child(points: 60, streak: 0));

      expect(access.canSelectPalette(ChildPaletteId.sand), isTrue);
      expect(access.canSelectPalette(ChildPaletteId.lavender), isFalse);
      expect(access.canSelectFrame(AvatarFrameId.ornament), isTrue);
    });

    test('streak открывает star без очков', () {
      final access = StyleUnlockAccess.fromChild(child(points: 0, streak: 3));

      expect(access.canSelectFrame(AvatarFrameId.star), isTrue);
      expect(access.canSelectFrame(AvatarFrameId.ornament), isFalse);
    });

    test('hint содержит условие', () {
      final access = StyleUnlockAccess.fromChild(child());
      expect(
        access.paletteUnlockHint(ChildPaletteId.sky),
        contains('25 очков'),
      );
    });
  });
}
