import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/feedback/sound_preferences.dart';
import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../theme/kids_ui.dart';
import '../../../theme/parent_ui.dart';
import '../../auth/presentation/providers/auth_state.dart';

/// Защищённый родительский кабинет (настройки + подписка + выход).
class ParentDashboardScreen extends ConsumerStatefulWidget {
  /// Создаёт экран родительского кабинета.
  const ParentDashboardScreen({super.key});

  @override
  ConsumerState<ParentDashboardScreen> createState() =>
      _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends ConsumerState<ParentDashboardScreen> {
  bool _isLoggingOut = false;

  Future<void> _logout() async {
    if (_isLoggingOut) {
      return;
    }

    setState(() => _isLoggingOut = true);
    try {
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

  void _showStub(String title) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$title — скоро появится')));
  }

  @override
  Widget build(BuildContext context) {
    final soundEnabled = ref.watch(soundEnabledProvider);

    return Scaffold(
      backgroundColor: ParentColors.background,
      body: Column(
        children: [
          ParentTopBar(
            title: 'Кабинет родителя',
            subtitle: 'Настройки, подписка и безопасность',
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: ParentColors.accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: ParentColors.accent.withValues(alpha: 0.15),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.verified_user_rounded,
                    size: 16,
                    color: ParentColors.accent.withValues(alpha: 0.9),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'PIN',
                    style: parentTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: ParentColors.accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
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
                _SettingsCard(
                  sectionTitle: 'Управление',
                  children: [
                    _SettingRow(
                      icon: Icons.manage_accounts_rounded,
                      label: 'Управление профилями',
                      onTap: () => context.push('/profiles'),
                    ),
                    const _SettingDivider(),
                    _SettingRow(
                      icon: Icons.schedule_rounded,
                      label: 'Контроль времени',
                      value: '30 мин/день',
                      onTap: () => _showStub('Контроль времени'),
                    ),
                    const _SettingDivider(),
                    _SettingRow(
                      icon: Icons.notifications_rounded,
                      label: 'Уведомления',
                      value: 'Включены',
                      onTap: () => _showStub('Уведомления'),
                    ),
                    const _SettingDivider(),
                    _SettingSwitchRow(
                      icon: Icons.volume_up_rounded,
                      label: 'Звук в приложении',
                      value: soundEnabled,
                      onChanged: (enabled) {
                        ref
                            .read(soundEnabledProvider.notifier)
                            .setEnabled(enabled);
                      },
                    ),
                    const _SettingDivider(),
                    _SettingRow(
                      icon: Icons.language_rounded,
                      label: 'Язык приложения',
                      value: 'Русский',
                      onTap: () => _showStub('Язык'),
                    ),
                    const _SettingDivider(),
                    _SettingRow(
                      icon: Icons.shield_rounded,
                      label: 'Безопасный режим',
                      value: 'Вкл.',
                      onTap: () => _showStub('Безопасный режим'),
                    ),
                    const _SettingDivider(),
                    _SettingRow(
                      icon: Icons.info_outline_rounded,
                      label: 'О приложении',
                      onTap: () => _showStub('О приложении'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Подписка — заметный 3D-CTA (единственный «игровой» акцент).
                ParentCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Подписка',
                        style: GoogleFonts.literata(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: ParentColors.accent,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFF8F0DC),
                              Color(0xFFF4E8C1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.secondary.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: ParentColors.surface,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.secondary.withValues(
                                          alpha: 0.22,
                                        ),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.workspace_premium_rounded,
                                    color: AppColors.secondary,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Оформить подписку',
                                        style: GoogleFonts.literata(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          color: ParentColors.accent,
                                        ),
                                      ),
                                      Text(
                                        'Полный доступ ко всем урокам',
                                        style: parentTextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: ParentColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Оплата через App Store / Google Play. '
                              'Управление подпиской — в настройках магазина.',
                              style: parentTextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: ParentColors.muted,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 14),
                            KidsButton(
                              label: 'Оформить',
                              icon: Icons.arrow_forward_rounded,
                              color: AppColors.secondary,
                              foregroundColor: AppColors.primary,
                              onPressed: () => _showStub('Подписка'),
                              height: 52,
                              fontSize: 16,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _SettingsCard(
                  children: [
                    _SettingRow(
                      icon: Icons.logout_rounded,
                      label: 'Выйти из аккаунта',
                      color: AppColors.error,
                      isLoading: _isLoggingOut,
                      onTap: _isLoggingOut ? null : _logout,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children, this.sectionTitle});

  final String? sectionTitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (sectionTitle != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Text(
                sectionTitle!,
                style: GoogleFonts.literata(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: ParentColors.accent,
                ),
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.label,
    this.value,
    this.color,
    this.onTap,
    this.isLoading = false,
  });

  final IconData icon;
  final String label;
  final String? value;
  final Color? color;
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final textColor = color ?? AppColors.textPrimary;
    final iconColor = color ?? ParentColors.accent;
    final iconBg = color == null
        ? AppColors.primaryLight
        : color!.withValues(alpha: 0.12);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: AppSpacing.s + 3,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(AppRadius.small + 2),
                ),
                child: Icon(icon, size: 17, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: parentTextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
              if (isLoading)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: textColor,
                  ),
                )
              else ...[
                if (value != null)
                  Text(
                    value!,
                    style: parentTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: ParentColors.muted,
                    ),
                  ),
                if (onTap != null) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: ParentColors.muted.withValues(alpha: 0.85),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingSwitchRow extends StatelessWidget {
  const _SettingSwitchRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: AppSpacing.s + 3,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppRadius.small + 2),
            ),
            child: Icon(icon, size: 17, color: ParentColors.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: parentTextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            value ? 'Вкл.' : 'Выкл.',
            style: parentTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: ParentColors.muted,
            ),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: value,
            activeThumbColor: ParentColors.surface,
            activeTrackColor: ParentColors.accent,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _SettingDivider extends StatelessWidget {
  const _SettingDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Divider(height: 1, thickness: 1, color: ParentColors.border),
    );
  }
}
