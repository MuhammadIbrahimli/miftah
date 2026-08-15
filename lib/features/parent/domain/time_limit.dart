/// Допустимые дневные лимиты в минутах.
const allowedDailyLimitMinutes = <int>{15, 30, 45, 60};

/// Порог предупреждения до конца лимита.
const timeLimitWarning = Duration(minutes: 5);

/// Форматирует секунды использования в короткую подпись.
String formatUsedDuration(int seconds) {
  final safe = seconds < 0 ? 0 : seconds;
  final hours = safe ~/ 3600;
  final minutes = (safe % 3600) ~/ 60;
  if (hours > 0) {
    return '$hours ч $minutes мин';
  }
  if (minutes > 0) {
    return '$minutes мин';
  }
  return '$safe сек';
}

/// Подпись лимита для строк настроек.
String formatDailyLimit(int? minutes) {
  if (minutes == null) {
    return 'Без лимита';
  }
  return '$minutes мин/день';
}

/// Дата `YYYY-MM-DD` в локальном календаре [now].
String localUsageDate(DateTime now) {
  final year = now.year.toString().padLeft(4, '0');
  final month = now.month.toString().padLeft(2, '0');
  final day = now.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Время `HH:MM` из часов и минут.
String formatReminderTime(int hour, int minute) {
  return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

/// Разбирает `HH:MM` в пару час/минута или `null`.
(int hour, int minute)? parseReminderTime(String? value) {
  if (value == null || value.isEmpty) {
    return null;
  }
  final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(value);
  if (match == null) {
    return null;
  }
  final hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  if (hour > 23 || minute > 59) {
    return null;
  }
  return (hour, minute);
}

/// Идентификатор usage-сессии, допустимый бэкендом.
String newUsageSessionId(DateTime now, [int? random]) {
  final stamp = now.microsecondsSinceEpoch;
  final suffix = random ?? stamp.remainder(1000000);
  return 's$stamp$suffix';
}
