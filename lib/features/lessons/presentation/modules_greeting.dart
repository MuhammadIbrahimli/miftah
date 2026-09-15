import '../../profiles/domain/child_presentation_mode.dart';
import '../domain/daily_goal.dart';

/// Формирует персонализированное приветствие по имени.
String modulesGreeting({
  String? childName,
  DateTime? now,
  ChildPresentationMode mode = ChildPresentationMode.junior,
}) {
  final prefix = modulesGreetingPrefix();
  final nameSuffix = modulesGreetingNameSuffix(
    childName: childName,
    mode: mode,
  );
  if (nameSuffix == null || nameSuffix.isEmpty) {
    return prefix;
  }
  return '$prefix$nameSuffix';
}

/// Текст саляма без имени.
String modulesGreetingPrefix() => 'Ассаляму алейкум';

/// Суффикс «, Имя!» / «, Имя» или `!` / пустая строка для сборки [Text.rich].
///
/// Junior — с восклицанием; older — спокойнее, без сюсюканья.
String? modulesGreetingNameSuffix({
  String? childName,
  ChildPresentationMode mode = ChildPresentationMode.junior,
}) {
  final name = childName?.trim();
  if (name == null || name.isEmpty) {
    return mode.isOlder ? '' : '!';
  }
  return mode.isOlder ? ', $name' : ', $name!';
}

/// Короткая подпись модуля для «сегодняшней цели».
String modulesGoalTitle(String? moduleId) => switch (moduleId) {
  'alphabet' => 'Арабский алфавит',
  'surahs' => 'Суры',
  'prophets' || 'stories' => 'Истории пророков',
  'dua' || 'duas' => 'Азкары и адабы',
  'god_names' => 'Имена Аллаха',
  _ => '',
};

/// Текст сегодняшней цели на полосе приветствия ModulesScreen.
String modulesTodayGoal({
  String? preferredModuleId,
  DailyGoalState? goal,
  ChildPresentationMode mode = ChildPresentationMode.junior,
}) {
  if (goal != null && goal.isComplete) {
    return mode.isOlder
        ? 'Цель на сегодня выполнена'
        : 'Цель на сегодня выполнена!';
  }
  final title = modulesGoalTitle(preferredModuleId);
  if (title.isEmpty) {
    return mode.isOlder
        ? 'Выбери раздел, чтобы продолжить'
        : 'Сегодня откроем новую главу — выбери раздел!';
  }
  return mode.isOlder
      ? 'Сегодня — глава «$title»'
      : 'Сегодня откроем главу «$title»';
}

/// Подпись прогресса цели на день под основным текстом.
String modulesTodayGoalProgress(
  DailyGoalState goal, {
  ChildPresentationMode mode = ChildPresentationMode.junior,
}) {
  if (goal.isComplete) {
    return mode.isOlder ? 'Так держать' : 'Молодец, так держать!';
  }
  return '${goal.completedLessons} из ${goal.targetLessons} '
      '${_lessonWord(goal.targetLessons)} сегодня';
}

/// Заголовок карты модулей.
String modulesMapTitle({
  ChildPresentationMode mode = ChildPresentationMode.junior,
}) {
  return mode.isOlder ? 'Карта' : 'Твоя карта';
}

/// Подзаголовок карты модулей.
String modulesMapSubtitle({
  ChildPresentationMode mode = ChildPresentationMode.junior,
}) {
  return mode.isOlder ? 'Выбери раздел' : 'Выбери остров и отправляйся в путь';
}

/// Подпись книги в шапке профиля.
String modulesBookSubtitle({
  ChildPresentationMode mode = ChildPresentationMode.junior,
}) {
  return mode.isOlder ? 'Книга знаний' : 'Твоя книга знаний';
}

/// Подсказка смены цели на полосе приветствия.
String modulesChangeGoalHint({
  ChildPresentationMode mode = ChildPresentationMode.junior,
}) {
  return mode.isOlder ? 'Сменить цель' : 'Нажми, чтобы сменить цель';
}

/// CTA открытия сегодняшней главы с главной.
String modulesOpenTodayChapterCta({
  ChildPresentationMode mode = ChildPresentationMode.junior,
  bool hasPreferredModule = true,
  bool isRetry = false,
}) {
  if (!hasPreferredModule) {
    return mode.isOlder ? 'Выбрать главу на сегодня' : 'Выбери главу на сегодня';
  }
  if (isRetry) {
    return mode.isOlder ? 'Повторить урок' : 'Повтори этот урок';
  }
  return mode.isOlder ? 'Открыть сегодняшнюю главу' : 'Открыть сегодняшнюю главу';
}

/// Мягкая подпись под стриком на главной.
String modulesStreakTodayHint({
  ChildPresentationMode mode = ChildPresentationMode.junior,
}) {
  return mode.isOlder ? 'Не пропусти сегодня' : 'Не пропусти сегодня';
}

/// Строка достижения на карточке для взрослых.
String modulesParentShareAchievement(String title) {
  final trimmed = title.trim();
  if (trimmed.isEmpty) {
    return 'Сегодняшняя глава открыта';
  }
  return 'Пройдено: $trimmed';
}

/// Подпись стрика на карточке для взрослых.
String modulesParentShareStreak(String streakLabel) => streakLabel;

/// Призыв показать карточку взрослым (живой контакт, не шаринг).
String modulesParentShareTellAdults() => 'Расскажи маме и папе';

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
