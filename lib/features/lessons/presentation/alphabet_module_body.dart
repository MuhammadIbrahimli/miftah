import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../progress/domain/models/progress.dart';
import '../domain/models/letter.dart';
import '../domain/models/lesson.dart';
import '../domain/models/module.dart';
import 'alphabet_guardian_encounter.dart';
import 'widgets/lesson_path_map.dart';
import 'widgets/module_path_palette.dart';

/// Тропинка уроков модуля «Алфавит» (общий шаблон + декор букв).
class AlphabetModuleBody extends StatelessWidget {
  /// Создаёт экран алфавита для [childId].
  const AlphabetModuleBody({
    required this.childId,
    required this.module,
    required this.progressByLessonId,
    required this.totalPoints,
    this.avatarUrl,
    super.key,
  });

  /// Идентификатор профиля ребёнка.
  final String childId;

  /// Модуль алфавита с уроками и буквами.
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
      title: 'Арабский алфавит',
      moduleId: module.id,
      nodes: nodes,
      totalPoints: totalPoints,
      avatarUrl: avatarUrl,
      theme: ModulePathTheme.alphabet,
      onStartLesson: (node) async {
        if (_needsGuardianEncounter(node)) {
          final passed = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              fullscreenDialog: true,
              builder: (_) => AlphabetGuardianEncounterScreen(childId: childId),
            ),
          );
          if (passed != true || !context.mounted) return;
        }
        if (!context.mounted) return;
        await context.push('/letter-lesson/$childId/${node.lesson.id}');
      },
    );
  }

  bool _needsGuardianEncounter(LessonPathNode node) {
    // Встреча срабатывает только перед четвёртым уроком;
    // никаких отметок на карте до касания ребёнком следующего островка нет.
    return node.lesson.order == 4 &&
        node.status == LessonIslandStatus.current;
  }

  static String _lessonGlyph(Lesson lesson) {
    final letters = lesson.content.letters ?? const <Letter>[];
    if (letters.isNotEmpty) {
      final letter = letters.first;
      if (letter.formIsolated.isNotEmpty) {
        return letter.formIsolated;
      }
      return letter.letter;
    }
    return '${lesson.order}';
  }

  static String _lessonSubtitle(Lesson lesson) {
    final letters = lesson.content.letters ?? const <Letter>[];
    if (letters.isNotEmpty) {
      return letters.first.nameRu;
    }
    return lesson.title;
  }
}
