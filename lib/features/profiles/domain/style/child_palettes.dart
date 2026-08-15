import 'package:flutter/material.dart';

/// Идентификатор цветовой палитры профиля ребёнка.
enum ChildPaletteId {
  /// Текущий Soft Storybook (дефолт).
  olive,

  /// Спокойное небо.
  sky,

  /// Песчаник / земля.
  sand,

  /// Дикая лаванда.
  lavender,

  /// Мягкая заря.
  rose,
}

/// Расширения для [ChildPaletteId].
extension ChildPaletteIdX on ChildPaletteId {
  /// Строковый id для API (`palette_id`).
  String get apiId => name;
}

/// Разрешает [ChildPaletteId] из строки API; неизвестное → [ChildPaletteId.olive].
ChildPaletteId resolveChildPaletteId(String? raw) {
  if (raw == null || raw.isEmpty) {
    return ChildPaletteId.olive;
  }
  for (final value in ChildPaletteId.values) {
    if (value.apiId == raw) {
      return value;
    }
  }
  return ChildPaletteId.olive;
}

/// Готовая цветовая палитра «Мой стиль» (токены как у [AppColors], без success/error).
class ChildPalette {
  /// Создаёт описание палитры.
  const ChildPalette({
    required this.id,
    required this.label,
    required this.primary,
    required this.primaryLight,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.inputFill,
    required this.border,
    required this.starBadge,
    required this.streak,
    required this.softChip,
  });

  /// Идентификатор палитры.
  final ChildPaletteId id;

  /// Русское имя для UI.
  final String label;

  /// Primary actions и заголовки.
  final Color primary;

  /// Мягкий контейнер primary.
  final Color primaryLight;

  /// Акцент наград / звёзд.
  final Color secondary;

  /// Фон экранов.
  final Color background;

  /// Поверхности карточек.
  final Color surface;

  /// Основной текст.
  final Color textPrimary;

  /// Вторичный текст.
  final Color textSecondary;

  /// Заливка полей и мягких панелей.
  final Color inputFill;

  /// Обводки.
  final Color border;

  /// Фон бейджа со звёздами.
  final Color starBadge;

  /// Акцент стрика.
  final Color streak;

  /// Фон soft-chip статистики.
  final Color softChip;

  /// Олива — байт-в-байт текущий Soft Storybook.
  static const olive = ChildPalette(
    id: ChildPaletteId.olive,
    label: 'Олива',
    primary: Color(0xFF2F4F3E),
    primaryLight: Color(0xFFDBE7DC),
    secondary: Color(0xFFD4A017),
    background: Color(0xFFFAF7F2),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF2F4F3E),
    textSecondary: Color(0xFF8A8F84),
    inputFill: Color(0xFFF3EFE7),
    border: Color(0xFFE8E2D6),
    starBadge: Color(0xFFF4E8C1),
    streak: Color(0xFFB8834A),
    softChip: Color(0xFFF3EFE7),
  );

  /// Небо.
  static const sky = ChildPalette(
    id: ChildPaletteId.sky,
    label: 'Небо',
    primary: Color(0xFF3D5A73),
    primaryLight: Color(0xFFD9E6F0),
    secondary: Color(0xFFD4A017),
    background: Color(0xFFF5F8FB),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF2C3E4E),
    textSecondary: Color(0xFF7A8794),
    inputFill: Color(0xFFEAF0F5),
    border: Color(0xFFD8E2EA),
    starBadge: Color(0xFFF4E8C1),
    streak: Color(0xFFB8834A),
    softChip: Color(0xFFEAF0F5),
  );

  /// Песок.
  static const sand = ChildPalette(
    id: ChildPaletteId.sand,
    label: 'Песок',
    primary: Color(0xFF6B5344),
    primaryLight: Color(0xFFEDE3D8),
    secondary: Color(0xFFC4922A),
    background: Color(0xFFFBF6EF),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF4A3B32),
    textSecondary: Color(0xFF8F8378),
    inputFill: Color(0xFFF3EBE1),
    border: Color(0xFFE6D9CB),
    starBadge: Color(0xFFF5E6C4),
    streak: Color(0xFFA87A45),
    softChip: Color(0xFFF3EBE1),
  );

  /// Лаванда.
  static const lavender = ChildPalette(
    id: ChildPaletteId.lavender,
    label: 'Лаванда',
    primary: Color(0xFF5A4E6D),
    primaryLight: Color(0xFFE6E0EF),
    secondary: Color(0xFFD4A017),
    background: Color(0xFFF8F6FA),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF3F384C),
    textSecondary: Color(0xFF8A8496),
    inputFill: Color(0xFFEEEAF3),
    border: Color(0xFFDDD6E6),
    starBadge: Color(0xFFF4E8C1),
    streak: Color(0xFFB8834A),
    softChip: Color(0xFFEEEAF3),
  );

  /// Заря.
  static const rose = ChildPalette(
    id: ChildPaletteId.rose,
    label: 'Заря',
    primary: Color(0xFF7A4E4E),
    primaryLight: Color(0xFFF0E0E0),
    secondary: Color(0xFFD4A017),
    background: Color(0xFFFBF6F4),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF4E3838),
    textSecondary: Color(0xFF92807E),
    inputFill: Color(0xFFF3E9E7),
    border: Color(0xFFE8D9D6),
    starBadge: Color(0xFFF4E8C1),
    streak: Color(0xFFB8834A),
    softChip: Color(0xFFF3E9E7),
  );

  /// Все палитры MVP в порядке отображения.
  static const List<ChildPalette> all = [olive, sky, sand, lavender, rose];

  /// Палитра по id; неизвестное → [olive].
  static ChildPalette resolve(String? raw) {
    final id = resolveChildPaletteId(raw);
    return all.firstWhere((p) => p.id == id, orElse: () => olive);
  }

  /// Палитра по [ChildPaletteId].
  static ChildPalette of(ChildPaletteId id) {
    return all.firstWhere((p) => p.id == id, orElse: () => olive);
  }
}
