import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../onboarding/data/child_learning_preferences.dart';

/// Предпочитаемый модуль для профиля ребёнка (из onboarding-квиза).
final preferredModuleProvider = FutureProvider.family<String?, String>((
  ref,
  childId,
) {
  return ref
      .watch(childLearningPreferencesProvider)
      .readPreferredModule(childId);
});

/// Закрыт ли информационный баннер возрастной группы.
final ageBannerDismissedProvider = FutureProvider.family<bool, String>((
  ref,
  childId,
) {
  return ref
      .watch(childLearningPreferencesProvider)
      .isAgeBannerDismissed(childId);
});
