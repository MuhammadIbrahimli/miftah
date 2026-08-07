/// Формирует персонализированное приветствие по времени суток и имени.
String modulesGreeting({String? childName, DateTime? now}) {
  // final time = now ?? DateTime.now();
  // final hour = time.hour;
  final String prefix;
  // if (hour >= 5 && hour < 12) {
  //   prefix = 'Доброе утро';
  // } else if (hour >= 12 && hour < 18) {
  //   prefix = 'Добрый день';
  // } else {
  //   prefix = 'Добрый вечер';
  // }
  prefix = 'Ассаляму алейкум';

  final name = childName?.trim();
  if (name == null || name.isEmpty) {
    return '$prefix!';
  }
  return '$prefix, $name!';
}

/// Короткая подпись модуля для «сегодняшней цели».
String modulesGoalTitle(String? moduleId) => switch (moduleId) {
  'alphabet' => 'Арабский алфавит',
  'surahs' => 'Суры',
  'prophets' || 'stories' => 'Истории пророков',
  'dua' || 'duas' => 'Дуа и адабы',
  _ => '',
};

/// Текст сегодняшней цели на hero ModulesScreen.
String modulesTodayGoal({String? preferredModuleId}) {
  final title = modulesGoalTitle(preferredModuleId);
  if (title.isEmpty) {
    return 'Сегодняшняя цель: выбрать раздел и сделать первый шаг!';
  }
  return 'Сегодняшняя цель: открыть «$title»';
}
