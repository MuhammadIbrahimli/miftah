import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_theme.dart';
import '../../../theme/parent_ui.dart';
import '../domain/models/parent_dashboard.dart';
import '../domain/time_limit.dart';
import 'providers/parent_dashboard.dart' hide ParentDashboard, ParentSettings;

/// Экран дневных лимитов времени по детям.
class TimeLimitScreen extends ConsumerWidget {
  /// Создаёт экран контроля времени.
  const TimeLimitScreen({super.key});

  static const _options = <int?>[null, 15, 30, 45, 60];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(parentDashboardProvider);

    return Scaffold(
      backgroundColor: ParentColors.background,
      body: Column(
        children: [
          const ParentTopBar(
            title: 'Контроль времени',
            subtitle: 'Сколько можно заниматься в день',
          ),
          Expanded(
            child: dashboardAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
              error: (error, _) => ParentErrorView(
                message: ErrorMessageMapper.map(error),
                onRetry: () =>
                    ref.read(parentDashboardProvider.notifier).refresh(),
              ),
              data: (dashboard) {
                if (dashboard.children.isEmpty) {
                  return const ParentEmptyState(
                    icon: Icons.schedule_rounded,
                    title: 'Сначала добавьте ребёнка',
                    subtitle:
                        'Лимит времени настраивается отдельно для каждого профиля.',
                  );
                }
                return ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: parentScrollPadding(context),
                  children: [
                    Text(
                      'Считается только время, когда приложение открыто. '
                      'За 5 минут до конца появится напоминание.',
                      style: parentTextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: ParentColors.muted,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final child in dashboard.children) ...[
                      _ChildLimitCard(
                        child: child,
                        options: _options,
                        onSelected: (minutes) async {
                          try {
                            await ref
                                .read(parentDashboardProvider.notifier)
                                .updateTimeLimit(
                                  childId: child.child.id,
                                  dailyLimitMinutes: minutes,
                                );
                          } catch (error) {
                            if (!context.mounted) {
                              return;
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(ErrorMessageMapper.map(error)),
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ChildLimitCard extends StatelessWidget {
  const _ChildLimitCard({
    required this.child,
    required this.options,
    required this.onSelected,
  });

  final DashboardChild child;
  final List<int?> options;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            child.child.name,
            style: TextStyle(
              fontFamily: 'Literata',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: ParentColors.accent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Сегодня ${formatUsedDuration(child.todayUsedSeconds)}',
            style: parentTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: ParentColors.muted,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in options)
                _LimitChip(
                  label: formatDailyLimit(option),
                  selected: child.dailyLimitMinutes == option,
                  onTap: () => onSelected(option),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LimitChip extends StatelessWidget {
  const _LimitChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? ParentColors.accent : AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Text(
                label,
                style: parentTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? ParentColors.surface : ParentColors.accent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
