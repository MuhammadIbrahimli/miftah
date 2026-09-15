import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/theme/app_theme.dart';
import 'package:miftah/core/theme/module_colors.dart';
import 'package:miftah/features/profiles/domain/style/child_palettes.dart';
import 'package:miftah/theme/parent_ui.dart';

void main() {
  tearDown(() {
    AppColors.bind(ChildPalette.olive);
  });

  test('AppColors.bind переключает bridge на sky и обратно на olive', () {
    AppColors.bind(ChildPalette.olive);
    expect(AppColors.primary, const Color(0xFF1B8A5C));
    expect(AppColors.textPrimary, const Color(0xFF1A3D2C));
    expect(AppColors.background, const Color(0xFFFFF9F2));

    AppColors.bind(ChildPalette.sky);
    expect(AppColors.primary, ChildPalette.sky.primary);
    expect(AppColors.background, ChildPalette.sky.background);
    expect(AppColors.success, const Color(0xFF22A85A));

    AppColors.bind(ChildPalette.olive);
    expect(AppColors.primary, ChildPalette.olive.primary);
  });

  test('MiftahColors.fromPalette несёт id и токены палитры', () {
    final tokens = MiftahColors.fromPalette(ChildPalette.lavender);
    expect(tokens.paletteId, 'lavender');
    expect(tokens.primary, ChildPalette.lavender.primary);
    expect(tokens.softChip, ChildPalette.lavender.softChip);
  });

  test('ModuleColors отдаёт сочные акценты модулей', () {
    expect(ModuleColors.accentFor('alphabet'), ModuleColors.alphabetAccent);
    expect(ModuleColors.accentFor('surahs'), ModuleColors.surahsAccent);
    expect(ModuleColors.schemeFor('stories').text, ModuleColors.storiesText);
    expect(ModuleColors.schemeFor('dua').bg, ModuleColors.duaBg);
    expect(ModuleColors.accentFor('god_names'), ModuleColors.godNamesAccent);
  });

  test('ParentColors.accent остаётся тёмной оливой вне детского CTA', () {
    AppColors.bind(ChildPalette.sky);
    expect(ParentColors.accent, const Color(0xFF2F4F3E));
    expect(ParentColors.accent, isNot(AppColors.primary));
  });
}
