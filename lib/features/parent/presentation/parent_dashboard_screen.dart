import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/sound_settings_controls.dart';
import '../../../theme/parent_ui.dart';
import '../../auth/presentation/providers/auth_state.dart';
import '../../parent/data/parent_pin_repository.dart';
import '../../profiles/domain/avatar_url.dart';
import '../../profiles/domain/style/avatar_frames.dart';
import '../../profiles/presentation/providers/active_child_session.dart';
import '../../profiles/presentation/widgets/avatar_with_frame.dart';
import '../data/reminder_scheduler.dart';
import '../domain/models/parent_dashboard.dart';
import '../domain/time_limit.dart';
import 'providers/parent_dashboard.dart' hide ParentDashboard, ParentSettings;
import 'providers/parent_services.dart';

/// Защищённый родительский кабинет.
class ParentDashboardScreen extends ConsumerStatefulWidget {
  /// Создаёт экран родительского кабинета.
  const ParentDashboardScreen({super.key});

  @override
  ConsumerState<ParentDashboardScreen> createState() =>
      _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends ConsumerState<ParentDashboardScreen> {
  bool _isLoggingOut = false;

  @override
  Widget build(BuildContext context) {
    ref.watch(reminderSyncProvider);
    final dashboardAsync = ref.watch(parentDashboardProvider);

    return Scaffold(
      backgroundColor: ParentColors.background,
      body: Column(
        children: [
          const ParentTopBar(
            title: 'Кабинет родителя',
            subtitle: 'Настройки, прогресс и безопасность',
          ),
          Expanded(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: parentScrollPadding(context),
                  sliver: SliverList.list(
                    children: [
                      Text(
                        'Здесь спокойные настройки для взрослых. '
                        'Игровой интерфейс остаётся в профиле ребёнка.',
                        style: parentTextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: ParentColors.muted,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      dashboardAsync.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                              ),
                            ),
                          ),
                        ),
                        error: (error, _) => ParentCard(
                          child: ParentErrorView(
                            message: ErrorMessageMapper.map(error),
                            onRetry: () => ref
                                .read(parentDashboardProvider.notifier)
                                .refresh(),
                          ),
                        ),
                        data: _FamilySection.new,
                      ),
                      const SizedBox(height: 14),
                      ParentSectionCard(
                        title: 'Управление',
                        children: [
                          ParentSettingRow(
                            icon: Icons.manage_accounts_rounded,
                            label: 'Управление профилями',
                            onTap: () => context.push('/profiles'),
                          ),
                          const ParentSettingDivider(),
                          ParentSettingRow(
                            icon: Icons.schedule_rounded,
                            label: 'Контроль времени',
                            value: _timeLimitSummary(dashboardAsync),
                            onTap: () => context.push('/parent/time'),
                          ),
                          const ParentSettingDivider(),
                          ParentSettingRow(
                            icon: Icons.notifications_rounded,
                            label: 'Уведомления',
                            value: _reminderSummary(dashboardAsync),
                            onTap: () => context.push('/parent/notifications'),
                          ),
                          const ParentSettingDivider(),
                          const SoundSettingsControls(
                            variant: SoundSettingsVariant.parent,
                          ),
                          const ParentSettingDivider(),
                          ParentSettingRow(
                            icon: Icons.shield_rounded,
                            label: 'Безопасность и PIN',
                            value: 'Задан',
                            onTap: () => context.push('/parent/security'),
                          ),
                          const ParentSettingDivider(),
                          ParentSettingRow(
                            icon: Icons.info_outline_rounded,
                            label: 'О приложении',
                            onTap: () => context.push('/parent/about'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ParentSectionCard(
                        children: [
                          ParentSettingRow(
                            icon: Icons.logout_rounded,
                            label: 'Выйти из аккаунта',
                            color: AppColors.error,
                            isLoading: _isLoggingOut,
                            onTap: _isLoggingOut ? null : _confirmLogout,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _timeLimitSummary(AsyncValue<ParentDashboard> dashboard) {
    final data = dashboard.valueOrNull;
    if (data == null || data.children.isEmpty) {
      return 'Настроить';
    }
    final limited = data.children
        .where((child) => child.dailyLimitMinutes != null)
        .length;
    if (limited == 0) {
      return 'Без лимита';
    }
    return '$limited из ${data.children.length}';
  }

  String _reminderSummary(AsyncValue<ParentDashboard> dashboard) {
    final settings = dashboard.valueOrNull?.settings;
    if (settings == null) {
      return '';
    }
    if (!settings.remindersEnabled || settings.reminderTime == null) {
      return 'Выкл.';
    }
    return settings.reminderTime!;
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showParentConfirmDialog(
      context,
      title: 'Выйти из аккаунта?',
      message:
          'Прогресс детей сохранится в облаке. На этом устройстве нужно будет войти снова.',
      confirmLabel: 'Выйти',
      confirmVariant: ParentButtonVariant.danger,
    );
    if (!confirmed || !mounted) {
      return;
    }
    await _logout();
  }

  Future<void> _logout() async {
    if (_isLoggingOut) {
      return;
    }
    setState(() => _isLoggingOut = true);
    try {
      await ref.read(reminderSchedulerProvider).cancel();
      await ref.read(parentPinRepositoryProvider).clearPin();
      ref.read(activeChildIdProvider.notifier).clear();
      await ref.read(authStateProvider.notifier).logout();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(ErrorMessageMapper.map(error))));
    } finally {
      if (mounted) {
        setState(() => _isLoggingOut = false);
      }
    }
  }
}

class _FamilySection extends StatelessWidget {
  const _FamilySection(this.dashboard);

  final ParentDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ParentCard(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dashboard.parent.name,
                style: TextStyle(
                  fontFamily: 'Literata',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: ParentColors.accent,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                dashboard.parent.email,
                style: parentTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: ParentColors.muted,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                dashboard.children.isEmpty
                    ? 'Пока нет детских профилей'
                    : dashboard.children.length == 1
                    ? '1 ребёнок в семье'
                    : '${dashboard.children.length} ребёнка в семье',
                style: parentTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ParentColors.accent,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ParentCard(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Прогресс',
                style: TextStyle(
                  fontFamily: 'Literata',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: ParentColors.accent,
                ),
              ),
              if (dashboard.children.isEmpty)
                const ParentEmptyState(
                  icon: Icons.menu_book_rounded,
                  title: 'Ещё нет занятий',
                  subtitle: 'Добавьте профиль — и здесь появится прогресс.',
                )
              else
                for (final child in dashboard.children)
                  _ChildProgressTile(child: child),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChildProgressTile extends StatelessWidget {
  const _ChildProgressTile({required this.child});

  final DashboardChild child;

  @override
  Widget build(BuildContext context) {
    final totalLessons = child.moduleProgress.fold<int>(
      0,
      (sum, item) => sum + item.totalLessons,
    );
    final completed = child.moduleProgress.fold<int>(
      0,
      (sum, item) => sum + item.completedLessons,
    );
    final percent = totalLessons == 0
        ? 0
        : ((completed / totalLessons) * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AvatarWithFrame(
                initial: child.child.name.isEmpty
                    ? '?'
                    : String.fromCharCode(child.child.name.runes.first),
                avatarUrl: resolveAvatarUrl(child.child.avatarId),
                frameId: resolveAvatarFrameId(child.child.avatarFrameId),
                size: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.child.name,
                      style: parentTextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Сегодня ${formatUsedDuration(child.todayUsedSeconds)} · ${formatDailyLimit(child.dailyLimitMinutes)}',
                      style: parentTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: ParentColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$percent%',
                style: parentTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: ParentColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percent / 100,
              minHeight: 8,
              backgroundColor: AppColors.primaryLight,
              color: ParentColors.accent,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final module in child.moduleProgress)
                _ModuleChip(progress: module),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModuleChip extends StatelessWidget {
  const _ModuleChip({required this.progress});

  final ModuleProgress progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '${progress.title} ${progress.progressPercent}%',
        style: parentTextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: ParentColors.accent,
        ),
      ),
    );
  }
}
