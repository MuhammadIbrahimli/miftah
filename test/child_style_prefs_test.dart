import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/features/profiles/domain/style/avatar_frames.dart';
import 'package:miftah/features/profiles/domain/style/child_palettes.dart';
import 'package:miftah/features/profiles/domain/style/child_style_prefs.dart';
import 'package:miftah/features/profiles/domain/style/child_themes.dart';

void main() {
  group('Child style catalogs', () {
    test('resolve палитр: известные id и fallback на olive', () {
      expect(resolveChildPaletteId('sky'), ChildPaletteId.sky);
      expect(resolveChildPaletteId('unknown'), ChildPaletteId.olive);
      expect(resolveChildPaletteId(null), ChildPaletteId.olive);
      expect(ChildPalette.resolve('sand').label, 'Песок');
      expect(ChildPalette.olive.primary, const Color(0xFF1B8A5C));
      expect(ChildPalette.olive.textPrimary, const Color(0xFF1A3D2C));
    });

    test('resolve тем и рамок с fallback', () {
      expect(resolveChildThemeId('garden'), ChildThemeId.garden);
      expect(resolveChildThemeId('nope'), ChildThemeId.book);
      expect(resolveAvatarFrameId('star'), AvatarFrameId.star);
      expect(resolveAvatarFrameId(''), AvatarFrameId.plain);
    });

    test('ChildStylePrefs.fromChild читает поля Child', () {
      final child = Child(
        id: 'c1',
        parentId: 1,
        name: 'Аиша',
        age: 8,
        avatarId: 'girl_1',
        paletteId: 'lavender',
        themeId: 'stars',
        avatarFrameId: 'ornament',
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
      );

      final prefs = ChildStylePrefs.fromChild(child);
      expect(prefs.paletteId, ChildPaletteId.lavender);
      expect(prefs.themeId, ChildThemeId.stars);
      expect(prefs.avatarFrameId, AvatarFrameId.ornament);
      expect(prefs.palette.label, 'Лаванда');
    });

    test('Child.fromJson парсит style-поля и дефолтит при отсутствии', () {
      final withStyle = Child.fromJson({
        'id': 'c1',
        'parent_id': 1,
        'name': 'Ахмад',
        'age': 7,
        'avatar_id': 'boy_1',
        'palette_id': 'rose',
        'theme_id': 'ornament',
        'avatar_frame_id': 'star',
        'has_pin': false,
        'current_streak': 0,
        'longest_streak': 0,
        'total_points': 0,
        'created_at': '2026-01-01T00:00:00.000000Z',
        'updated_at': '2026-01-01T00:00:00.000000Z',
      });

      expect(withStyle.paletteId, 'rose');
      expect(withStyle.themeId, 'ornament');
      expect(withStyle.avatarFrameId, 'star');

      final withoutStyle = Child.fromJson({
        'id': 'c2',
        'parent_id': 1,
        'name': 'Ахмад',
        'age': 7,
        'avatar_id': 'boy_1',
        'has_pin': false,
        'current_streak': 0,
        'longest_streak': 0,
        'total_points': 0,
        'created_at': '2026-01-01T00:00:00.000000Z',
        'updated_at': '2026-01-01T00:00:00.000000Z',
      });

      expect(withoutStyle.paletteId, 'olive');
      expect(withoutStyle.themeId, 'book');
      expect(withoutStyle.avatarFrameId, 'plain');
    });
  });
}
