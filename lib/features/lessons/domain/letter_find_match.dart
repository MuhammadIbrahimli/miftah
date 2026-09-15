import 'dart:math';

import 'models/letter.dart';

/// Вариант глифа для действия «Найди такую же».
class LetterFindOption {
  /// Создаёт вариант с [glyph] и флагом [isTarget].
  const LetterFindOption({required this.glyph, required this.isTarget});

  /// Отображаемый арабский глиф.
  final String glyph;

  /// Является ли этот вариант правильным ответом.
  final bool isTarget;
}

/// Собирает 3 крупных глифа: целевой + 2 отвлекающих.
///
/// Источник отвлекающих — другие буквы [allLetters]; если их мало —
/// формы текущей буквы. Без новых сетевых сущностей.
List<LetterFindOption> buildLetterFindOptions({
  required Letter target,
  required List<Letter> allLetters,
  Random? random,
}) {
  final rng = random ?? Random();
  final targetGlyph = _primaryGlyph(target);
  if (targetGlyph.isEmpty) {
    return const [];
  }

  final distractors = <String>{};
  for (final letter in allLetters) {
    if (letter.id == target.id) {
      continue;
    }
    final glyph = _primaryGlyph(letter);
    if (glyph.isNotEmpty && glyph != targetGlyph) {
      distractors.add(glyph);
    }
  }

  if (distractors.length < 2) {
    for (final form in [
      target.formInitial,
      target.formMedial,
      target.formFinal,
      target.formIsolated,
      target.letter,
    ]) {
      final trimmed = form.trim();
      if (trimmed.isNotEmpty && trimmed != targetGlyph) {
        distractors.add(trimmed);
      }
      if (distractors.length >= 2) {
        break;
      }
    }
  }

  // Если всё ещё мало — дублируем целевой с пометкой неверных нельзя;
  // лучше показать 1–2 варианта, чем ломать урок.
  final distractorList = distractors.toList()..shuffle(rng);
  while (distractorList.length < 2 && distractorList.isNotEmpty) {
    distractorList.add(distractorList.first);
  }

  final options = <LetterFindOption>[
    LetterFindOption(glyph: targetGlyph, isTarget: true),
    for (final glyph in distractorList.take(2))
      LetterFindOption(glyph: glyph, isTarget: false),
  ]..shuffle(rng);

  return options;
}

String _primaryGlyph(Letter letter) {
  if (letter.formIsolated.trim().isNotEmpty) {
    return letter.formIsolated.trim();
  }
  return letter.letter.trim();
}
