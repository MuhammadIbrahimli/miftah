import 'package:flutter/material.dart';

/// Константы скруглений для UI-компонентов.
abstract final class AppRadius {
  /// 8px — лёгкое скругление (chips, теги).
  static const double small = 8;

  /// 16px — скругление карточек.
  static const double card = 16;

  /// 20px — скругление крупных карточек/панелей.
  static const double cardLarge = 20;

  /// 24px — скругление крупных кнопок.
  static const double button = 24;

  /// [BorderRadius] для стандартной карточки.
  static const BorderRadius cardBorderRadius = BorderRadius.all(
    Radius.circular(card),
  );

  /// [BorderRadius] для крупной карточки.
  static const BorderRadius cardLargeBorderRadius = BorderRadius.all(
    Radius.circular(cardLarge),
  );

  /// [BorderRadius] для крупных кнопок.
  static const BorderRadius buttonBorderRadius = BorderRadius.all(
    Radius.circular(button),
  );
}
