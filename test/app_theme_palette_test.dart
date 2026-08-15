import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/theme/app_theme.dart';
import 'package:miftah/features/profiles/domain/style/child_palettes.dart';

void main() {
  tearDown(() {
    AppColors.bind(ChildPalette.olive);
  });

  test('AppColors.bind переключает bridge на sky и обратно на olive', () {
    AppColors.bind(ChildPalette.olive);
    expect(AppColors.primary, const Color(0xFF2F4F3E));
    expect(AppColors.background, const Color(0xFFFAF7F2));

    AppColors.bind(ChildPalette.sky);
    expect(AppColors.primary, ChildPalette.sky.primary);
    expect(AppColors.background, ChildPalette.sky.background);
    expect(AppColors.success, const Color(0xFF5A9E78));

    AppColors.bind(ChildPalette.olive);
    expect(AppColors.primary, ChildPalette.olive.primary);
  });

  test('MiftahColors.fromPalette несёт id и токены палитры', () {
    final tokens = MiftahColors.fromPalette(ChildPalette.lavender);
    expect(tokens.paletteId, 'lavender');
    expect(tokens.primary, ChildPalette.lavender.primary);
    expect(tokens.softChip, ChildPalette.lavender.softChip);
  });
}
