import '../../progress/domain/models/progress.dart';
import 'daily_goal.dart';

/// Известная активность в дне календаря стрика.
enum StreakDayKind {
  /// Есть подтверждённая активность (стрик сервера или completedAt).
  active,

  /// Данных нет — слот пустой, историю не выдумываем.
  unknown,
}

/// Один день окна календаря стрика.
class StreakCalendarDay {
  /// Создаёт день календаря.
  const StreakCalendarDay({
    required this.date,
    required this.kind,
    required this.isToday,
  });

  /// Локальная дата (время обнулено).
  final DateTime date;

  /// Известна ли активность в этот день.
  final StreakDayKind kind;

  /// Совпадает ли день с «сегодня» устройства.
  final bool isToday;

  /// День отмечен как активный.
  bool get isActive => kind == StreakDayKind.active;
}

/// Длина окна календаря на главной и полке печатей.
const kStreakCalendarDayCount = 7;

/// Короткие подписи дней недели (Пн…Вс).
const kStreakWeekdayLabels = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

/// Строит окно из [dayCount] дней, заканчивающееся сегодня.
///
/// Известные активные дни:
/// - непрерывный хвост стрика от [lastActivityDate] длиной [currentStreak];
/// - локальные даты из [knownActivityDates] / [progress] (completedAt).
/// Остальные дни остаются [StreakDayKind.unknown] — без «заморозки» и догадок.
List<StreakCalendarDay> buildStreakCalendarDays({
  required int currentStreak,
  DateTime? lastActivityDate,
  List<DateTime> knownActivityDates = const [],
  List<Progress> progress = const [],
  DateTime? now,
  int dayCount = kStreakCalendarDayCount,
}) {
  assert(dayCount >= 7 && dayCount <= 14, 'Окно стрика: 7–14 дней');

  final today = _dateOnly((now ?? DateTime.now()).toLocal());
  final activeKeys = <String>{};

  for (final raw in knownActivityDates) {
    activeKeys.add(_dayKey(_dateOnly(raw.toLocal())));
  }
  for (final item in progress) {
    if (!item.completed) {
      continue;
    }
    final at = item.completedAt ?? item.updatedAt;
    activeKeys.add(_dayKey(_dateOnly(at.toLocal())));
  }

  if (currentStreak > 0 && lastActivityDate != null) {
    final anchor = _dateOnly(lastActivityDate.toLocal());
    final fillCount = currentStreak.clamp(0, dayCount);
    for (var back = 0; back < fillCount; back++) {
      activeKeys.add(_dayKey(anchor.subtract(Duration(days: back))));
    }
  }

  return List<StreakCalendarDay>.generate(dayCount, (index) {
    final offset = dayCount - 1 - index;
    final date = today.subtract(Duration(days: offset));
    final key = _dayKey(date);
    return StreakCalendarDay(
      date: date,
      kind: activeKeys.contains(key)
          ? StreakDayKind.active
          : StreakDayKind.unknown,
      isToday: isSameLocalDay(date, today),
    );
  });
}

/// Подпись «N день/дня/дней» для счётчика стрика.
String streakDaysLabel(int days) {
  final mod100 = days % 100;
  final mod10 = days % 10;
  if (mod100 >= 11 && mod100 <= 14) {
    return '$days дней';
  }
  if (mod10 == 1) {
    return '$days день';
  }
  if (mod10 >= 2 && mod10 <= 4) {
    return '$days дня';
  }
  return '$days дней';
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String _dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
