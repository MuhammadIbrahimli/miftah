/// Идентификатор темы оформления профиля ребёнка (chrome, не ModulePathTheme).
enum ChildThemeId {
  /// Книга — дефолтный бумажный вид.
  book,

  /// Сад — лёгкий листовой декор.
  garden,

  /// Звёзды — мягкие звёздные акценты.
  stars,

  /// Узор — спокойный орнамент.
  ornament,
}

/// Расширения для [ChildThemeId].
extension ChildThemeIdX on ChildThemeId {
  /// Строковый id для API (`theme_id`).
  String get apiId => name;
}

/// Разрешает [ChildThemeId] из строки API; неизвестное → [ChildThemeId.book].
ChildThemeId resolveChildThemeId(String? raw) {
  if (raw == null || raw.isEmpty) {
    return ChildThemeId.book;
  }
  for (final value in ChildThemeId.values) {
    if (value.apiId == raw) {
      return value;
    }
  }
  return ChildThemeId.book;
}

/// Описание темы оформления «Мой стиль».
class ChildThemeStyle {
  /// Создаёт описание темы.
  const ChildThemeStyle({
    required this.id,
    required this.label,
    required this.description,
  });

  /// Идентификатор темы.
  final ChildThemeId id;

  /// Русское имя для UI.
  final String label;

  /// Короткая подсказка для ребёнка.
  final String description;

  /// Книга (дефолт).
  static const book = ChildThemeStyle(
    id: ChildThemeId.book,
    label: 'Книга',
    description: 'Тёплая страница приключений',
  );

  /// Сад.
  static const garden = ChildThemeStyle(
    id: ChildThemeId.garden,
    label: 'Сад',
    description: 'Зелёный сад с веточками',
  );

  /// Звёзды.
  static const stars = ChildThemeStyle(
    id: ChildThemeId.stars,
    label: 'Звёзды',
    description: 'Ночное небо и созвездия',
  );

  /// Узор.
  static const ornament = ChildThemeStyle(
    id: ChildThemeId.ornament,
    label: 'Узор',
    description: 'Арки и восточная мозаика',
  );

  /// Все темы MVP.
  static const List<ChildThemeStyle> all = [book, garden, stars, ornament];

  /// Тема по id; неизвестное → [book].
  static ChildThemeStyle resolve(String? raw) {
    final id = resolveChildThemeId(raw);
    return all.firstWhere((t) => t.id == id, orElse: () => book);
  }

  /// Тема по [ChildThemeId].
  static ChildThemeStyle of(ChildThemeId id) {
    return all.firstWhere((t) => t.id == id, orElse: () => book);
  }
}
