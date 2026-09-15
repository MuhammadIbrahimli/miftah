import 'daily_goal.dart';

/// Интервалы лёгкого SRS: 1 → 3 → 7 → 14 дней.
const List<int> kSrsIntervalDays = [1, 3, 7, 14];

/// Следующий интервал (дни) после результата [stars].
///
/// 1★ → снова завтра (интервал 1). 2–3★ → следующий шаг шкалы.
int nextSrsIntervalDays({required int currentIntervalDays, required int stars}) {
  if (stars <= 1) {
    return kSrsIntervalDays.first;
  }
  final index = kSrsIntervalDays.indexOf(currentIntervalDays);
  if (index < 0) {
    return kSrsIntervalDays.first;
  }
  if (index >= kSrsIntervalDays.length - 1) {
    return kSrsIntervalDays.last;
  }
  return kSrsIntervalDays[index + 1];
}

/// Дата следующего повторения от [from] с интервалом [intervalDays].
DateTime srsDueAt({required DateTime from, required int intervalDays}) {
  final day = DateTime(from.year, from.month, from.day);
  return day.add(Duration(days: intervalDays));
}

/// Карточка в локальной очереди повторения.
class SrsCard {
  /// Создаёт карточку SRS.
  const SrsCard({
    required this.lessonId,
    required this.moduleId,
    required this.title,
    required this.intervalDays,
    required this.dueAt,
    this.lastStars = 0,
  });

  /// Идентификатор урока.
  final String lessonId;

  /// Модуль (`surahs` / `dua` …).
  final String moduleId;

  /// Заголовок для полоски на главной.
  final String title;

  /// Текущий интервал в днях.
  final int intervalDays;

  /// Когда карточка снова должна показаться.
  final DateTime dueAt;

  /// Последний результат звёзд (для адаптации).
  final int lastStars;

  /// Десериализация из JSON payload.
  factory SrsCard.fromJson(Map<String, dynamic> json) {
    return SrsCard(
      lessonId: json['lesson_id'] as String? ?? '',
      moduleId: json['module_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      intervalDays: (json['interval_days'] as num?)?.toInt() ?? 1,
      dueAt: DateTime.tryParse(json['due_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      lastStars: (json['last_stars'] as num?)?.toInt() ?? 0,
    );
  }

  /// Сериализация в JSON.
  Map<String, dynamic> toJson() => {
    'lesson_id': lessonId,
    'module_id': moduleId,
    'title': title,
    'interval_days': intervalDays,
    'due_at': dueAt.toIso8601String(),
    'last_stars': lastStars,
  };

  /// Копия с изменениями.
  SrsCard copyWith({
    String? lessonId,
    String? moduleId,
    String? title,
    int? intervalDays,
    DateTime? dueAt,
    int? lastStars,
  }) {
    return SrsCard(
      lessonId: lessonId ?? this.lessonId,
      moduleId: moduleId ?? this.moduleId,
      title: title ?? this.title,
      intervalDays: intervalDays ?? this.intervalDays,
      dueAt: dueAt ?? this.dueAt,
      lastStars: lastStars ?? this.lastStars,
    );
  }

  /// Нужно ли показывать карточку на [now] (сравнение по календарному дню).
  bool isDueOn(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueAt.year, dueAt.month, dueAt.day);
    return !dueDay.isAfter(today);
  }
}

/// Приоритетные модули для полоски «Повтори вчерашнее».
bool isSrsPriorityModule(String moduleId) {
  return moduleId == 'surahs' ||
      moduleId == 'dua' ||
      moduleId == 'duas' ||
      moduleId == 'god_names';
}

/// Выбирает одну карточку к показу: due, приоритет preferred → surahs/dua.
SrsCard? pickDueSrsCard(
  List<SrsCard> cards, {
  DateTime? now,
  String? preferredModuleId,
}) {
  final moment = now ?? DateTime.now();
  final due = cards.where((c) => c.isDueOn(moment)).toList();
  if (due.isEmpty) {
    return null;
  }
  due.sort((a, b) {
    if (preferredModuleId != null && preferredModuleId.isNotEmpty) {
      final aPref = moduleIdsMatch(a.moduleId, preferredModuleId) ? 0 : 1;
      final bPref = moduleIdsMatch(b.moduleId, preferredModuleId) ? 0 : 1;
      if (aPref != bPref) {
        return aPref.compareTo(bPref);
      }
    }
    final aPriority = isSrsPriorityModule(a.moduleId) ? 0 : 1;
    final bPriority = isSrsPriorityModule(b.moduleId) ? 0 : 1;
    if (aPriority != bPriority) {
      return aPriority.compareTo(bPriority);
    }
    return a.dueAt.compareTo(b.dueAt);
  });
  return due.first;
}
