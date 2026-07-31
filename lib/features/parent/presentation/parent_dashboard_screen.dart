import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/feedback/sound_preferences.dart';
import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/presentation/providers/auth_state.dart';

/// Защищённый родительский кабинет (пункты-заглушки + выход).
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
      // Редирект на /login выполняет go_router.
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
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.08),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Material(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () => context.pop(),
                      borderRadius: BorderRadius.circular(12),
                      child: const SizedBox(
                        width: 36,
                        height: 36,
                        child: Icon(
                          Icons.chevron_left_rounded,
                          color: AppColors.primary,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(
                    Icons.lock_rounded,
                    color: AppColors.primary,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Для родителей',
                    style: GoogleFonts.nunito(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                _SettingsCard(
                  sectionTitle: 'УПРАВЛЕНИЕ',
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
                      label: 'Звук',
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
                const SizedBox(height: 12),
                _SettingsCard(
                  sectionTitle: 'ПОДПИСКА',
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _showStub('Подписка'),
                          borderRadius: BorderRadius.circular(12),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFFFFF8E7), Color(0xFFFFF3D0)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.secondary.withValues(
                                  alpha: 0.27,
                                ),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.credit_card_rounded,
                                        color: AppColors.secondary,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Оформить подписку',
                                              style: GoogleFonts.nunito(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w800,
                                                color: const Color(0xFF5A4000),
                                              ),
                                            ),
                                            Text(
                                              'Открыть все уроки и функции',
                                              style: GoogleFonts.nunito(
                                                fontSize: 12,
                                                color: const Color(0xFF8A6000),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Подписка оформляется через App Store / '
                                    'Google Play. Нажмите «Оформить» для '
                                    'перехода.',
                                    style: GoogleFonts.nunito(
                                      fontSize: 12,
                                      color: const Color(0xFF7A5200),
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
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
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (sectionTitle != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Text(
                sectionTitle!,
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.08 * 11,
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
    final iconColor = color ?? AppColors.primary;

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
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.nunito(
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
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                if (onTap != null) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: AppColors.textSecondary.withValues(alpha: 0.8),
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
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            value ? 'Вкл.' : 'Выкл.',
            style: GoogleFonts.nunito(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: value,
            activeThumbColor: AppColors.surface,
            activeTrackColor: AppColors.primary,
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Divider(
        height: 1,
        thickness: 1,
        color: AppColors.primary.withValues(alpha: 0.07),
      ),
    );
  }
}
