import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/parent_repository.dart';
import '../../data/usage_sync_service.dart';
import '../../domain/models/parent_dashboard.dart' as models;

part 'parent_dashboard.g.dart';

/// Состояние данных родительской панели.
@Riverpod(keepAlive: true)
class ParentDashboard extends _$ParentDashboard {
  @override
  Future<models.ParentDashboard> build() {
    ref.watch(usageSyncServiceProvider);
    var disposed = false;
    ref.onDispose(() => disposed = true);
    return ref
        .watch(parentRepositoryProvider)
        .getDashboard(
          onRevalidated: (fresh) {
            if (!disposed) state = AsyncData(fresh);
          },
        );
  }

  /// Принудительно обновляет dashboard с сервера.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(parentRepositoryProvider).getDashboard(forceRefresh: true),
    );
  }

  /// Оптимистично меняет дневной лимит с rollback при ошибке.
  Future<void> updateTimeLimit({
    required String childId,
    required int? dailyLimitMinutes,
  }) async {
    final previous = state;
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData(
        current.copyWith(
          children: [
            for (final item in current.children)
              if (item.child.id == childId)
                item.copyWith(dailyLimitMinutes: dailyLimitMinutes)
              else
                item,
          ],
        ),
      );
    }

    try {
      final child = await ref
          .read(parentRepositoryProvider)
          .updateTimeLimit(
            childId: childId,
            dailyLimitMinutes: dailyLimitMinutes,
          );
      final latest = state.valueOrNull;
      if (latest != null) {
        state = AsyncData(
          latest.copyWith(
            children: [
              for (final item in latest.children)
                if (item.child.id == childId)
                  item.copyWith(
                    child: child,
                    dailyLimitMinutes: dailyLimitMinutes,
                  )
                else
                  item,
            ],
          ),
        );
      }
    } on Object catch (error, stackTrace) {
      state = previous;
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  /// Применяет уже сохранённые настройки без запроса.
  void applySettings(models.ParentSettings settings) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    state = AsyncData(current.copyWith(settings: settings));
  }
}

/// Состояние настроек родительского аккаунта.
@Riverpod(keepAlive: true)
class ParentSettings extends _$ParentSettings {
  @override
  Future<models.ParentSettings> build() {
    ref.watch(usageSyncServiceProvider);
    var disposed = false;
    ref.onDispose(() => disposed = true);
    return ref
        .watch(parentRepositoryProvider)
        .getSettings(
          onRevalidated: (fresh) {
            if (!disposed) state = AsyncData(fresh);
          },
        );
  }

  /// Принудительно обновляет настройки с сервера.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(parentRepositoryProvider).getSettings(forceRefresh: true),
    );
  }

  /// Оптимистично применяет частичный PATCH и откатывает состояние при ошибке.
  Future<models.ParentSettings> updateSettings({
    bool? remindersEnabled,
    Object? reminderTime = parentSettingNotProvided,
    String? timezone,
  }) async {
    final previous = state;
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData(
        models.ParentSettings(
          remindersEnabled: remindersEnabled ?? current.remindersEnabled,
          reminderTime: identical(reminderTime, parentSettingNotProvided)
              ? current.reminderTime
              : reminderTime as String?,
          timezone: timezone ?? current.timezone,
        ),
      );
    }

    try {
      final updated = await ref
          .read(parentRepositoryProvider)
          .updateSettings(
            remindersEnabled: remindersEnabled,
            reminderTime: reminderTime,
            timezone: timezone,
          );
      state = AsyncData(updated);
      ref.read(parentDashboardProvider.notifier).applySettings(updated);
      return updated;
    } on Object catch (error, stackTrace) {
      state = previous;
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
