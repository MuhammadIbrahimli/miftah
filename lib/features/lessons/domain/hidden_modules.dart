/// Модули, которые не показываем ребёнку на карте, в целях и в онбординге.
///
/// На карте остаются только алфавит, Коран, азкары и имена Бога.
bool isHiddenFromChildUi(String moduleId) {
  return moduleId == 'prophets' || moduleId == 'stories';
}

/// Оставляет только модули, видимые в детском UI.
List<T> visibleForChildUi<T>(
  Iterable<T> items,
  String Function(T item) idOf,
) {
  return [
    for (final item in items)
      if (!isHiddenFromChildUi(idOf(item))) item,
  ];
}
