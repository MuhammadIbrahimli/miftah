import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../progress/domain/models/progress.dart';
import '../domain/models/lesson.dart';
import '../domain/models/module.dart';
import 'widgets/lesson_path_map.dart';
import 'widgets/module_path_palette.dart';

/// Тропинка уроков модуля «Имена Аллаха».
class GodNamesModuleBody extends StatelessWidget {
  /// Создаёт экран модуля для [childId].
  const GodNamesModuleBody({
    required this.childId,
    required this.module,
    required this.progressByLessonId,
    required this.totalPoints,
    this.avatarUrl,
    super.key,
  });

  /// Идентификатор профиля ребёнка.
  final String childId;

  /// Модуль с уроками имён.
  final Module module;

  /// Прогресс по lessonId.
  final Map<String, Progress> progressByLessonId;

  /// Очки ребёнка для бейджа в шапке.
  final int totalPoints;

  /// URL аватарки ребёнка для текущего островка; `null` — маскот.
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final nodes = buildLessonPathNodes(
      lessons: module.lessons,
      completedByLessonId: {
        for (final e in progressByLessonId.entries) e.key: e.value.completed,
      },
      starsByLessonId: {
        for (final e in progressByLessonId.entries) e.key: e.value.stars,
      },
      glyphOf: _lessonGlyph,
      subtitleOf: _lessonSubtitle,
    );

    return LessonPathMap(
      title: 'Имена Аллаха',
      moduleId: module.id,
      nodes: nodes,
      totalPoints: totalPoints,
      avatarUrl: avatarUrl,
      theme: ModulePathTheme.godNames,
      onStartLesson: (node) async {
        await context.push('/god-names-lesson/$childId/${node.lesson.id}');
      },
    );
  }

  static String _lessonGlyph(Lesson lesson) {
    return '${lesson.order}';
  }

  static String _lessonSubtitle(Lesson lesson) {
    return lesson.title;
  }
}
