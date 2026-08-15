import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../theme/parent_ui.dart';
import '../data/reminder_scheduler.dart';
import '../domain/models/parent_dashboard.dart';
import '../domain/time_limit.dart';
import 'providers/parent_dashboard.dart' hide ParentDashboard, ParentSettings;

/// Экран ежедневных напоминаний родителя.
class NotificationsSettingsScreen extends ConsumerWidget {
  /// Создаёт экран уведомлений.
  const NotificationsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(parentSettingsProvider);

    return Scaffold(
      backgroundColor: ParentColors.background,
      body: Column(
        children: [
          const ParentTopBar(
            title: 'Уведомления',
            subtitle: 'Спокойное напоминание на день',
          ),
          Expanded(
            child: settingsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
              error: (error, _) => ParentErrorView(
                message: ErrorMessageMapper.map(error),
                onRetry: () =>
                    ref.read(parentSettingsProvider.notifier).refresh(),
              ),
              data: (settings) {
                return ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: parentScrollPadding(context),
                  children: [
                    Text(
                      'Напоминание приходит один раз в день. '
                      'Разрешение запрашивается только при включении.',
                      style: parentTextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: ParentColors.muted,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ParentSectionCard(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Ежедневное напоминание',
                                  style: parentTextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Switch.adaptive(
                                value: settings.remindersEnabled,
                                activeTrackColor: ParentColors.accent,
                                onChanged: (enabled) => _setEnabled(
                                  context,
                                  ref,
                                  settings,
                                  enabled,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const ParentSettingDivider(),
                        ParentSettingRow(
                          icon: Icons.schedule_rounded,
                          label: 'Время',
                          value: settings.reminderTime ?? 'Не выбрано',
                          onTap: () => _pickTime(context, ref, settings),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _setEnabled(
    BuildContext context,
    WidgetRef ref,
    ParentSettings settings,
    bool enabled,
  ) async {
    if (enabled) {
      final allowed = await ref
          .read(reminderSchedulerProvider)
          .requestPermission();
      if (!allowed) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Разрешите уведомления в настройках телефона, чтобы включить напоминание',
              ),
            ),
          );
        }
        return;
      }
    }

    final reminderTime = enabled
        ? (settings.reminderTime ?? '19:00')
        : settings.reminderTime;

    try {
      final updated = await ref
          .read(parentSettingsProvider.notifier)
          .updateSettings(
            remindersEnabled: enabled,
            reminderTime: reminderTime,
          );
      await ref.read(reminderSchedulerProvider).sync(updated);
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(ErrorMessageMapper.map(error))));
    }
  }

  Future<void> _pickTime(
    BuildContext context,
    WidgetRef ref,
    ParentSettings settings,
  ) async {
    final parsed = parseReminderTime(settings.reminderTime) ?? (19, 0);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: parsed.$1, minute: parsed.$2),
    );
    if (picked == null) {
      return;
    }
    try {
      final updated = await ref
          .read(parentSettingsProvider.notifier)
          .updateSettings(
            reminderTime: formatReminderTime(picked.hour, picked.minute),
            remindersEnabled: true,
          );
      final allowed = await ref
          .read(reminderSchedulerProvider)
          .requestPermission();
      if (!allowed) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Время сохранено, но уведомления запрещены системой',
              ),
            ),
          );
        }
        return;
      }
      await ref.read(reminderSchedulerProvider).sync(updated);
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(ErrorMessageMapper.map(error))));
    }
  }
}
