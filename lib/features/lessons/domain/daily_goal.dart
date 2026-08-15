import '../../progress/domain/models/progress.dart';

/// Сколько уроков нужно пройти за день (MVP).
const kDailyGoalLessonsTarget = 1;

/// Состояние «цели на день» для greeting и карточек модулей.
class DailyGoalState {
  /// Создаёт состояние цели на день.
  const DailyGoalState({
    required this.targetLessons,
    required this.completedLessons,
    required this.preferredModuleId,
    required this.isComplete,
  });

  /// Целевое число уроков за день.
  final int targetLessons;

  /// Сколько уроков уже пройдено сегодня (с учётом [preferredModuleId]).
  final int completedLessons;

  /// Предпочитаемый модуль из onboarding / выбора ребёнка.
  final String? preferredModuleId;

  /// Цель на сегодня выполнена.
  final bool isComplete;

  /// Доля выполнения 0.0–1.0.
  double get progressFraction {
    if (targetLessons <= 0) {
      return 1;
    }
    return (completedLessons / targetLessons).clamp(0.0, 1.0);
  }
}

/// Считает цель на день по прогрессу и предпочитаемому модулю.
DailyGoalState computeDailyGoal({
  required String? preferredModuleId,
  required List<Progress> progress,
  DateTime? now,
  int targetLessons = kDailyGoalLessonsTarget,
}) {
  final completed = countTodayCompletions(
    progress,
    moduleId: preferredModuleId,
    now: now,
  );

  return DailyGoalState(
    targetLessons: targetLessons,
    completedLessons: completed,
    preferredModuleId: preferredModuleId,
    isComplete: completed >= targetLessons,
  );
}

/// Число уроков, завершённых сегодня (локальная дата устройства).
int countTodayCompletions(
  List<Progress> progress, {
  String? moduleId,
  DateTime? now,
}) {
  final today = (now ?? DateTime.now()).toLocal();

  return progress.where((item) {
    if (!item.completed) {
      return false;
    }
    final at = (item.completedAt ?? item.updatedAt).toLocal();
    if (!isSameLocalDay(at, today)) {
      return false;
    }
    if (moduleId == null || moduleId.isEmpty) {
      return true;
    }
    return moduleIdsMatch(item.lesson.moduleId, moduleId);
  }).length;
}

/// Совпадают ли id модулей с учётом алиасов API/UI.
bool moduleIdsMatch(String a, String b) {
  if (a == b) {
    return true;
  }
  return _normalizeModuleId(a) == _normalizeModuleId(b);
}

String _normalizeModuleId(String id) => switch (id) {
  'stories' => 'prophets',
  'duas' => 'dua',
  _ => id,
};

bool isSameLocalDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
