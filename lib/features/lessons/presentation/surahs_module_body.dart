import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../progress/domain/models/progress.dart';
import '../domain/models/lesson.dart';
import '../domain/models/module.dart';
import 'widgets/lesson_path_map.dart';
import 'widgets/module_path_palette.dart';

/// Номера коротких сур по id урока (как в SurahLessonSeeder).
const Map<String, int> _surahNumbers = {
  'SUR-001': 112,
  'SUR-002': 113,
  'SUR-003': 114,
  'SUR-004': 108,
  'SUR-005': 103,
  'SUR-006': 105,
  'SUR-007': 111,
  'SUR-008': 110,
  'SUR-009': 109,
  'SUR-010': 106,
};

/// Тропинка уроков модуля «Суры» (общий шаблон + декор сур).
class SurahsModuleBody extends StatelessWidget {
  /// Создаёт экран сур для [childId].
  const SurahsModuleBody({
    required this.childId,
    required this.module,
    required this.progressByLessonId,
    required this.totalPoints,
    this.avatarUrl,
    super.key,
  });

  /// Идентификатор профиля ребёнка.
  final String childId;

  /// Модуль сур с уроками и аятами.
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
      title: 'Короткие суры',
      moduleId: module.id,
      nodes: nodes,
      totalPoints: totalPoints,
      avatarUrl: avatarUrl,
      theme: ModulePathTheme.surahs,
      onStartLesson: (node) async {
        await context.push('/surah-lesson/$childId/${node.lesson.id}');
      },
    );
  }

  static String _lessonGlyph(Lesson lesson) {
    final number = _surahNumbers[lesson.id];
    if (number != null) {
      return '$number';
    }
    return '${lesson.order}';
  }

  static String _lessonSubtitle(Lesson lesson) {
    final title = lesson.title;
    const prefix = 'Сура ';
    if (title.startsWith(prefix) && title.length > prefix.length) {
      return title.substring(prefix.length);
    }
    return title;
  }
}
