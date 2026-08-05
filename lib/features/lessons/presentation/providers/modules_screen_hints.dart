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

/// Подпись возрастной группы для UI.
String modulesAgeGroupLabel(String ageGroup) => switch (ageGroup) {
  '3-5' => '3–5 лет',
  '6-9' => '6–9 лет',
  '10-13' => '10–13 лет',
  _ => ageGroup,
};
