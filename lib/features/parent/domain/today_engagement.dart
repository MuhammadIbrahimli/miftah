import 'models/parent_dashboard.dart';
import 'time_limit.dart';

/// Совпадает ли [date] с локальным календарным днём [now].
bool isSameLocalCalendarDay(DateTime? date, DateTime now) {
  if (date == null) {
    return false;
  }
  final local = date.toLocal();
  return local.year == now.year &&
      local.month == now.month &&
      local.day == now.day;
}

/// Ребёнок сегодня заходил учиться (по доступным полям дашборда).
///
/// Сигналы (по надёжности): `today_completed_lessons`, затем
/// `today_used_seconds > 0`, затем `last_activity_date` в локальный день.
bool childStudiedToday(DashboardChild child, DateTime now) {
  if (child.todayCompletedLessons.isNotEmpty) {
    return true;
  }
  if (child.todayUsedSeconds > 0) {
    return true;
  }
  return isSameLocalCalendarDay(child.child.lastActivityDate, now);
}

/// Минуты сегодняшнего экранного времени (округление вниз).
int todayUsedMinutes(DashboardChild child) {
  final seconds = child.todayUsedSeconds < 0 ? 0 : child.todayUsedSeconds;
  return seconds ~/ 60;
}

/// Короткая фраза «что сделано сегодня».
String todaySuccessSummary(DashboardChild child, DateTime now) {
  final studied = childStudiedToday(child, now);
  final streak = child.child.currentStreak;
  final minutes = todayUsedMinutes(child);
  final lessons = child.todayCompletedLessons;

  if (!studied) {
    if (streak > 0) {
      return 'Сегодня ещё не заходил · серия $streak ${_dayWord(streak)}';
    }
    return 'Сегодня ещё не заходил учиться';
  }

  final parts = <String>[];
  if (lessons.isNotEmpty) {
    final titles = lessons.map((lesson) => lesson.title).join(', ');
    parts.add('Сегодня: $titles');
  } else {
    parts.add('Сегодня занимался');
  }
  if (minutes > 0) {
    parts.add('$minutes мин');
  } else if (child.todayUsedSeconds > 0 && lessons.isEmpty) {
    parts.add(formatUsedDuration(child.todayUsedSeconds));
  }
  if (streak > 0) {
    parts.add('серия $streak ${_dayWord(streak)}');
  }
  return parts.join(' · ');
}

/// Семейная цель «все сегодня учились» (только при 2+ детях).
class FamilyTodayGoal {
  const FamilyTodayGoal({
    required this.total,
    required this.doneCount,
    required this.entries,
  });

  /// Всего детей.
  final int total;

  /// Сколько уже учились сегодня.
  final int doneCount;

  /// Имя → учился ли сегодня.
  final List<({String name, bool done})> entries;

  /// Цель выполнена.
  bool get isComplete => total > 0 && doneCount == total;
}

/// Собирает семейную цель по детям дашборда.
FamilyTodayGoal? buildFamilyTodayGoal(
  List<DashboardChild> children,
  DateTime now,
) {
  if (children.length < 2) {
    return null;
  }
  final entries = [
    for (final child in children)
      (name: child.child.name, done: childStudiedToday(child, now)),
  ];
  final doneCount = entries.where((e) => e.done).length;
  return FamilyTodayGoal(
    total: entries.length,
    doneCount: doneCount,
    entries: entries,
  );
}

/// Личная цель при одном ребёнке.
bool personalChapterGoalDone(DashboardChild child, DateTime now) {
  return childStudiedToday(child, now);
}

String _dayWord(int count) {
  final mod100 = count % 100;
  final mod10 = count % 10;
  if (mod100 >= 11 && mod100 <= 14) {
    return 'дней';
  }
  if (mod10 == 1) {
    return 'день';
  }
  if (mod10 >= 2 && mod10 <= 4) {
    return 'дня';
  }
  return 'дней';
}
