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

  /// CTA: кнопки, навигация и акцентные иконки (не цвет текста).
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

  /// Олива — лиственный CTA на тёплой бумаге.
  static const olive = ChildPalette(
    id: ChildPaletteId.olive,
    label: 'Олива',
    primary: Color(0xFF1B8A5C),
    primaryLight: Color(0xFFC4F0D4),
    secondary: Color(0xFFF0C01A),
    background: Color(0xFFFFF9F2),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1A3D2C),
    textSecondary: Color(0xFF5C7364),
    inputFill: Color(0xFFE8F6EE),
    border: Color(0xFFD4E8D8),
    starBadge: Color(0xFFFFE37A),
    streak: Color(0xFFE8892A),
    softChip: Color(0xFFE5F6EA),
  );

  /// Небо.
  static const sky = ChildPalette(
    id: ChildPaletteId.sky,
    label: 'Небо',
    primary: Color(0xFF2B8FD4),
    primaryLight: Color(0xFFC9E7FA),
    secondary: Color(0xFFF0C01A),
    background: Color(0xFFF0F7FD),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF16344A),
    textSecondary: Color(0xFF4E6E84),
    inputFill: Color(0xFFE3F2FB),
    border: Color(0xFFB7D4EA),
    starBadge: Color(0xFFFFE37A),
    streak: Color(0xFFE8892A),
    softChip: Color(0xFFE3F2FB),
  );

  /// Песок.
  static const sand = ChildPalette(
    id: ChildPaletteId.sand,
    label: 'Песок',
    primary: Color(0xFFD4892A),
    primaryLight: Color(0xFFFBE4C4),
    secondary: Color(0xFFF0C01A),
    background: Color(0xFFFFF6EB),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF3D2A18),
    textSecondary: Color(0xFF7A6048),
    inputFill: Color(0xFFF8E8D0),
    border: Color(0xFFE8CFA8),
    starBadge: Color(0xFFFFE37A),
    streak: Color(0xFFE07020),
    softChip: Color(0xFFF8E8D0),
  );

  /// Лаванда.
  static const lavender = ChildPalette(
    id: ChildPaletteId.lavender,
    label: 'Лаванда',
    primary: Color(0xFF7B5EC8),
    primaryLight: Color(0xFFE6D9FA),
    secondary: Color(0xFFF0C01A),
    background: Color(0xFFF7F2FC),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF2E2450),
    textSecondary: Color(0xFF6B6088),
    inputFill: Color(0xFFEEE4F8),
    border: Color(0xFFD0C0E8),
    starBadge: Color(0xFFFFE37A),
    streak: Color(0xFFE8892A),
    softChip: Color(0xFFEEE4F8),
  );

  /// Заря.
  static const rose = ChildPalette(
    id: ChildPaletteId.rose,
    label: 'Заря',
    primary: Color(0xFFD14B5C),
    primaryLight: Color(0xFFFBD0D4),
    secondary: Color(0xFFF0C01A),
    background: Color(0xFFFFF4F2),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF4A2428),
    textSecondary: Color(0xFF8A5E62),
    inputFill: Color(0xFFFCE4E6),
    border: Color(0xFFF0C8CC),
    starBadge: Color(0xFFFFE37A),
    streak: Color(0xFFE8892A),
    softChip: Color(0xFFFCE4E6),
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
