import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/providers.dart';
import '../../onboarding/data/child_learning_preferences.dart';
import '../../progress/presentation/providers/progress.dart';
import '../domain/daily_goal.dart';
import '../domain/srs_schedule.dart';

/// Локальная очередь SRS в [CachedPayloads] (без серверного API).
class SrsQueueStore {
  /// Создаёт store поверх [database].
  SrsQueueStore(this._database);

  final AppDatabase _database;

  String _key(String childId) => 'srs_queue:$childId';

  /// Все карточки ребёнка.
  Future<List<SrsCard>> loadCards(String childId) async {
    final raw = await _database.getCachedPayload(_key(childId));
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const [];
      }
      return [
        for (final item in decoded)
          if (item is Map<String, dynamic>) SrsCard.fromJson(item),
      ];
    } on Object {
      return const [];
    }
  }

  Future<void> _save(String childId, List<SrsCard> cards) {
    return _database.cachePayload(
      _key(childId),
      jsonEncode([for (final card in cards) card.toJson()]),
    );
  }

  /// Ставит/обновляет карточку после завершения урока (surahs/dua).
  Future<void> enqueueAfterLesson({
    required String childId,
    required String lessonId,
    required String moduleId,
    required String title,
    required int stars,
    DateTime? now,
  }) async {
    if (!isSrsPriorityModule(moduleId)) {
      return;
    }
    final moment = now ?? DateTime.now();
    final cards = [...await loadCards(childId)];
    final existingIndex = cards.indexWhere((c) => c.lessonId == lessonId);
    final currentInterval = existingIndex >= 0
        ? cards[existingIndex].intervalDays
        : kSrsIntervalDays.first;
    final nextInterval = existingIndex >= 0
        ? nextSrsIntervalDays(
            currentIntervalDays: currentInterval,
            stars: stars,
          )
        : kSrsIntervalDays.first;
    final card = SrsCard(
      lessonId: lessonId,
      moduleId: moduleId,
      title: title,
      intervalDays: nextInterval,
      dueAt: srsDueAt(from: moment, intervalDays: nextInterval),
      lastStars: stars,
    );
    if (existingIndex >= 0) {
      cards[existingIndex] = card;
    } else {
      cards.add(card);
    }
    await _save(childId, cards);
  }

  /// Отмечает повтор: сдвигает due по [stars], прогресс урока не трогает.
  Future<void> recordReview({
    required String childId,
    required String lessonId,
    required int stars,
    DateTime? now,
  }) async {
    final moment = now ?? DateTime.now();
    final cards = [...await loadCards(childId)];
    final index = cards.indexWhere((c) => c.lessonId == lessonId);
    if (index < 0) {
      return;
    }
    final current = cards[index];
    final nextInterval = nextSrsIntervalDays(
      currentIntervalDays: current.intervalDays,
      stars: stars,
    );
    cards[index] = current.copyWith(
      intervalDays: nextInterval,
      dueAt: srsDueAt(from: moment, intervalDays: nextInterval),
      lastStars: stars,
    );
    await _save(childId, cards);
  }
}

/// Провайдер [SrsQueueStore].
final srsQueueStoreProvider = Provider<SrsQueueStore>((ref) {
  return SrsQueueStore(ref.watch(appDatabaseProvider));
});

/// Одна карточка «Повтори вчерашнее» или `null`, если скрыть полоску.
///
/// Сначала локальная очередь; если due нет — берём completed surah/dua
/// из прогресса (первый повтор через 1 день от completedAt или сегодня).
final dueSrsCardProvider = FutureProvider.family<SrsCard?, String>((
  ref,
  childId,
) async {
  final store = ref.watch(srsQueueStoreProvider);
  final preferred = await ref
      .watch(childLearningPreferencesProvider)
      .readPreferredModule(childId);
  final cards = await store.loadCards(childId);
  final due = pickDueSrsCard(cards, preferredModuleId: preferred);
  if (due != null) {
    return due;
  }

  final progress = await ref.watch(progressProvider(childId).future);
  final knownIds = {for (final c in cards) c.lessonId};
  final candidates =
      progress.where((p) {
        if (!p.completed) {
          return false;
        }
        if (!isSrsPriorityModule(p.lesson.moduleId)) {
          return false;
        }
        if (knownIds.contains(p.lessonId)) {
          return false;
        }
        return true;
      }).toList()
        ..sort((a, b) {
          final aPref =
              preferred != null &&
                  preferred.isNotEmpty &&
                  moduleIdsMatch(a.lesson.moduleId, preferred)
              ? 0
              : 1;
          final bPref =
              preferred != null &&
                  preferred.isNotEmpty &&
                  moduleIdsMatch(b.lesson.moduleId, preferred)
              ? 0
              : 1;
          if (aPref != bPref) {
            return aPref.compareTo(bPref);
          }
          final aAt = a.completedAt ?? a.updatedAt;
          final bAt = b.completedAt ?? b.updatedAt;
          return aAt.compareTo(bAt);
        });

  if (candidates.isEmpty) {
    return null;
  }

  final pick = candidates.first;
  final completedAt = pick.completedAt ?? pick.updatedAt;
  final dueAt = srsDueAt(from: completedAt, intervalDays: 1);
  final card = SrsCard(
    lessonId: pick.lessonId,
    moduleId: pick.lesson.moduleId,
    title: pick.lesson.title.isNotEmpty ? pick.lesson.title : 'Повторение',
    intervalDays: 1,
    dueAt: dueAt,
    lastStars: pick.stars,
  );
  if (!card.isDueOn(DateTime.now())) {
    return null;
  }
  return card;
});
