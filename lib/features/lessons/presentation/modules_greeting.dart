import '../domain/daily_goal.dart';

/// Формирует персонализированное приветствие по имени.
String modulesGreeting({String? childName, DateTime? now}) {
  final prefix = modulesGreetingPrefix();
  final nameSuffix = modulesGreetingNameSuffix(childName: childName);
  if (nameSuffix == null) {
    return prefix;
  }
  return '$prefix$nameSuffix';
}

/// Текст саляма без имени.
String modulesGreetingPrefix() => 'Ассаляму алейкум';

/// Суффикс «, Имя!» или `!` / `null` для сборки [Text.rich].
///
/// Возвращает `!`, если имени нет; `, Name!`, если есть.
String? modulesGreetingNameSuffix({String? childName}) {
  final name = childName?.trim();
  if (name == null || name.isEmpty) {
    return '!';
  }
  return ', $name!';
}

/// Короткая подпись модуля для «сегодняшней цели».
String modulesGoalTitle(String? moduleId) => switch (moduleId) {
  'alphabet' => 'Арабский алфавит',
  'surahs' => 'Суры',
  'prophets' || 'stories' => 'Истории пророков',
  'dua' || 'duas' => 'Дуа и адабы',
  _ => '',
};

/// Текст сегодняшней цели на полосе приветствия ModulesScreen.
String modulesTodayGoal({String? preferredModuleId, DailyGoalState? goal}) {
  if (goal != null && goal.isComplete) {
    return 'Цель на сегодня выполнена!';
  }
  final title = modulesGoalTitle(preferredModuleId);
  if (title.isEmpty) {
    return 'Сегодня откроем новую главу — выбери раздел!';
  }
  return 'Сегодня откроем главу «$title»';
}

/// Подпись прогресса цели на день под основным текстом.
String modulesTodayGoalProgress(DailyGoalState goal) {
  if (goal.isComplete) {
    return 'Молодец, так держать!';
  }
  return '${goal.completedLessons} из ${goal.targetLessons} '
      '${_lessonWord(goal.targetLessons)} сегодня';
}

String _lessonWord(int count) {
  final mod10 = count % 10;
  final mod100 = count % 100;
  if (mod10 == 1 && mod100 != 11) {
    return 'урок';
  }
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return 'урока';
  }
  return 'уроков';
}
