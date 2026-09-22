import 'package:flutter/material.dart';

/// Палитра архипелага на карте модулей.
///
/// Она намеренно отделена от [ModulePathPalette]: пути внутри уроков не должны
/// менять свою тему вместе с картой модулей.
abstract final class ModulesMapPalette {
  static const Color horizon = Color(0xFF9FD5D1);
  static const Color oceanSurface = Color(0xFF6BB3B2);
  static const Color oceanMid = Color(0xFF4C9DA4);
  static const Color oceanDeep = Color(0xFF2F7787);

  static const Color foam = Color(0xFFEAF8EF);
  static const Color foamSoft = Color(0x99EAF8EF);
  static const Color waveLight = Color(0x337EE0D7);
  static const Color waveDeep = Color(0x3322596E);
  static const Color routeShadow = Color(0x33204D61);

  static const Color fish = Color(0x556DE0D3);
  static const Color whale = Color(0x66406273);
}
