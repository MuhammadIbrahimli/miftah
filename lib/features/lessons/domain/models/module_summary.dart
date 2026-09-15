import '../../../progress/domain/models/progress.dart';
import '../hidden_modules.dart';
import 'module.dart';

/// Модуль с агрегированным прогрессом для экрана выбора модуля.
class ModuleSummary {
  /// Создаёт сводку модуля.
  const ModuleSummary({
    required this.id,
    required this.title,
    required this.order,
    required this.ageGroup,
    required this.totalLessons,
    required this.completedLessons,
  });

  /// Идентификатор модуля.
  final String id;

  /// Название модуля.
  final String title;

  /// Порядок отображения.
  final int order;

  /// Возрастная группа.
  final String ageGroup;

  /// Число уроков в модуле.
  final int totalLessons;

  /// Число пройденных уроков.
  final int completedLessons;

  /// Доля пройденных уроков от 0.0 до 1.0.
  double get progressFraction =>
      totalLessons == 0 ? 0.0 : completedLessons / totalLessons;

  /// Прогресс в процентах (0–100).
  int get progressPercent => (progressFraction * 100).round();

  /// Собирает сводки модулей из списка [modules] и записей [progress].
  static List<ModuleSummary> fromModules(
    List<Module> modules,
    List<Progress> progress,
  ) {
    final completedLessonIds = {
      for (final item in progress)
        if (item.completed) item.lessonId,
    };

    return [
      for (final module in modules)
        if (!isHiddenFromChildUi(module.id))
          ModuleSummary(
            id: module.id,
            title: module.title,
            order: module.order,
            ageGroup: module.ageGroup,
            totalLessons: module.lessons.length,
            completedLessons: module.lessons
                .where((lesson) => completedLessonIds.contains(lesson.id))
                .length,
          ),
    ];
  }
}
