import '../../lessons/domain/daily_goal.dart';
import 'models/child.dart';

/// Факт «открыл главу сегодня» внутри семьи (без рейтинга).
class FamilyChapterActivity {
  /// Создаёт снимок семейной активности за день.
  const FamilyChapterActivity({
    required this.openedToday,
    required this.notOpenedToday,
  });

  /// Имена детей с активностью сегодня ([Child.lastActivityDate]).
  final List<String> openedToday;

  /// Имена детей без активности сегодня.
  final List<String> notOpenedToday;

  /// Есть ли что показать (≥2 детей уже проверено снаружи).
  bool get hasContent =>
      openedToday.isNotEmpty || notOpenedToday.isNotEmpty;
}

/// Считает, кто из [children] открыл главу сегодня.
///
/// Возвращает `null`, если детей меньше двух — плашку не показывают.
FamilyChapterActivity? computeFamilyChapterActivity({
  required List<Child> children,
  DateTime? now,
}) {
  if (children.length < 2) {
    return null;
  }

  final today = (now ?? DateTime.now()).toLocal();
  final opened = <String>[];
  final notOpened = <String>[];

  for (final child in children) {
    final name = child.name.trim().isEmpty ? 'Друг' : child.name.trim();
    final last = child.lastActivityDate?.toLocal();
    final didOpen = last != null && isSameLocalDay(last, today);
    if (didOpen) {
      opened.add(name);
    } else {
      notOpened.add(name);
    }
  }

  return FamilyChapterActivity(
    openedToday: opened,
    notOpenedToday: notOpened,
  );
}

/// Спокойный текст плашки без «кто круче».
String familyChapterBannerText(FamilyChapterActivity activity) {
  final opened = activity.openedToday;
  final notOpened = activity.notOpenedToday;

  if (opened.isNotEmpty && notOpened.isNotEmpty) {
    return 'Сегодня главу открыли: ${_joinNames(opened)}, '
        'ещё нет: ${_joinNames(notOpened)}';
  }
  if (opened.isNotEmpty) {
    return 'Сегодня главу открыли: ${_joinNames(opened)}';
  }
  return 'Сегодня главу ещё не открыли: ${_joinNames(notOpened)}';
}

String _joinNames(List<String> names) => names.join(', ');
