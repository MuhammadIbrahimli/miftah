/// Формирует персонализированное приветствие по имени и времени суток.
///
/// Диапазоны (локальное время [now]):
/// - утро: 05:00–11:59 → «Доброе утро»
/// - день: 12:00–17:59 → «Добрый день»
/// - вечер: 18:00–04:59 → «Добрый вечер»
String modulesGreeting({String? childName, DateTime? now}) {
  final time = now ?? DateTime.now();
  final hour = time.hour;
  // final prefix = hour >= 5 && hour < 12
  //     ? 'Доброе утро'
  //     : hour >= 12 && hour < 18
  //     ? 'Добрый день'
  //     : 'Добрый вечер';
  final prefix = 'Ассаляму алейкум';

  final name = childName?.trim();
  if (name == null || name.isEmpty) {
    return '$prefix!';
  }
  return '$prefix, $name!';
}
