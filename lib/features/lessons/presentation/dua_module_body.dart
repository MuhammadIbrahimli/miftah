import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../progress/domain/models/progress.dart';
import '../domain/models/lesson.dart';
import '../domain/models/module.dart';
import 'widgets/lesson_path_map.dart';
import 'widgets/module_path_palette.dart';

/// Тропинка уроков модуля «Азкары» (общий шаблон + декор азкар).
class DuaModuleBody extends StatelessWidget {
  /// Создаёт экран азкар для [childId].
  const DuaModuleBody({
    required this.childId,
    required this.module,
    required this.progressByLessonId,
    required this.totalPoints,
    this.avatarUrl,
    super.key,
  });

  /// Идентификатор профиля ребёнка.
  final String childId;

  /// Модуль азкар с уроками.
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
      title: 'Азкары',
      moduleId: module.id,
      nodes: nodes,
      totalPoints: totalPoints,
      avatarUrl: avatarUrl,
      theme: ModulePathTheme.dua,
      onStartLesson: (node) async {
        await context.push('/dua-lesson/$childId/${node.lesson.id}');
      },
    );
  }

  static String _lessonGlyph(Lesson lesson) {
    return '${lesson.order}';
  }

  static String _lessonSubtitle(Lesson lesson) {
    final title = lesson.title;
    for (final prefix in [
      'Азкар ',
      'Азкары ',
      'Дуа ',
      'Ду‘а ',
      'Молитва ',
      'Зикр ',
    ]) {
      if (title.startsWith(prefix) && title.length > prefix.length) {
        return title.substring(prefix.length);
      }
    }
    return title;
  }
}
