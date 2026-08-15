import 'package:flutter/material.dart';

/// Константы скруглений Soft Storybook UI.
abstract final class AppRadius {
  /// 8px — лёгкое скругление (chips, теги).
  static const double small = 8;

  /// 16px — скругление мелких карточек и soft-chip.
  static const double card = 16;

  /// 24px — скругление крупных карточек/панелей.
  static const double cardLarge = 24;

  /// Радиус детских карточек ([KidsCard], [ModuleCard]).
  static const double kidsCard = cardLarge;

  /// Радиус детских 3D-кнопок ([KidsButton]).
  static const double kidsButton = cardLarge;

  /// 28px — скругление крупных кнопок и плиток букв.
  static const double button = 28;

  /// 32px — hero-иллюстрации и крупные поверхности.
  static const double hero = 32;

  /// [BorderRadius] для стандартной карточки.
  static const BorderRadius cardBorderRadius = BorderRadius.all(
    Radius.circular(card),
  );

  /// [BorderRadius] для крупной карточки.
  static const BorderRadius cardLargeBorderRadius = BorderRadius.all(
    Radius.circular(cardLarge),
  );

  /// [BorderRadius] для детских карточек.
  static const BorderRadius kidsCardBorderRadius = BorderRadius.all(
    Radius.circular(kidsCard),
  );

  /// [BorderRadius] для детских кнопок.
  static const BorderRadius kidsButtonBorderRadius = BorderRadius.all(
    Radius.circular(kidsButton),
  );

  /// [BorderRadius] для крупных кнопок.
  static const BorderRadius buttonBorderRadius = BorderRadius.all(
    Radius.circular(button),
  );
}
