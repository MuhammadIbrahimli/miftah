import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../onboarding/data/child_learning_preferences.dart';
import '../../../progress/presentation/providers/progress.dart';
import '../../domain/daily_goal.dart';
import '../../domain/today_chapter.dart';
import 'lessons.dart';
import 'modules_screen_hints.dart';

/// Цель на день для профиля [childId]: модуль + прогресс за сегодня.
final dailyGoalProvider = Provider.family<DailyGoalState, String>((
  ref,
  childId,
) {
  final preferred = ref.watch(preferredModuleProvider(childId)).valueOrNull;
  final progress = ref.watch(progressProvider(childId)).valueOrNull ?? const [];

  return computeDailyGoal(preferredModuleId: preferred, progress: progress);
});

/// Урок/модуль для CTA «сегодняшняя глава» с учётом 1★ → повтор.
final todayChapterTargetProvider = Provider.family<TodayChapterTarget?, String>((
  ref,
  childId,
) {
  final preferred = ref.watch(preferredModuleProvider(childId)).valueOrNull;
  if (preferred == null || preferred.isEmpty) {
    return null;
  }

  final progress = ref.watch(progressProvider(childId)).valueOrNull ?? const [];
  final modules = ref.watch(lessonsProvider(childId)).valueOrNull ?? const [];

  for (final module in modules) {
    if (moduleIdsMatch(module.id, preferred)) {
      return resolveTodayChapter(
        preferredModuleId: preferred,
        progress: progress,
        lessonsInPreferredModule: module.lessons,
      );
    }
  }

  return TodayChapterTarget(moduleId: preferred);
});

/// Сохраняет модуль как «цель на день» и обновляет провайдеры.
Future<void> setDailyGoalModule(
  WidgetRef ref, {
  required String childId,
  required String? moduleId,
}) async {
  await ref
      .read(childLearningPreferencesProvider)
      .savePreferredModule(childId, moduleId);
  ref.invalidate(preferredModuleProvider(childId));
}
