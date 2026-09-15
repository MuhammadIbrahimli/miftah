import 'daily_goal.dart';

/// Нужно ли показать карточку «покажи маме и папе» после урока.
bool shouldShowParentShareCard({
  required bool goalJustCompleted,
  required bool alreadyShownToday,
}) {
  return goalJustCompleted && !alreadyShownToday;
}

/// Закроет ли завершение урока [moduleId] сегодняшнюю цель.
bool doesLessonCompleteDailyGoal({
  required DailyGoalState goalBefore,
  required String? completedModuleId,
}) {
  if (goalBefore.isComplete) {
    return false;
  }
  final preferred = goalBefore.preferredModuleId;
  if (preferred != null &&
      preferred.isNotEmpty &&
      (completedModuleId == null ||
          completedModuleId.isEmpty ||
          !moduleIdsMatch(completedModuleId, preferred))) {
    return false;
  }
  return goalBefore.completedLessons + 1 >= goalBefore.targetLessons;
}
