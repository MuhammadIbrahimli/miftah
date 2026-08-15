import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../shared/widgets/pin_entry_dialog.dart';
import '../../../theme/parent_ui.dart';
import '../data/parent_pin_repository.dart';

/// Экран смены PIN родительского кабинета.
class ParentSecurityScreen extends ConsumerWidget {
  /// Создаёт экран безопасности.
  const ParentSecurityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: ParentColors.background,
      body: Column(
        children: [
          const ParentTopBar(
            title: 'Безопасность и PIN',
            subtitle: 'Кабинет открывается только взрослым',
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: parentScrollPadding(context),
              children: [
                Text(
                  'PIN не выключается: он защищает настройки, лимиты и выход. '
                  'Детский интерфейс остаётся без доступа к кабинету.',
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
                    ParentSettingRow(
                      icon: Icons.lock_reset_rounded,
                      label: 'Сменить PIN-код',
                      onTap: () => _changePin(context, ref),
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

  Future<void> _changePin(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(parentPinRepositoryProvider);
    final current = await PinEntryDialog.show(
      context,
      title: 'Текущий PIN-код',
      onVerify: repo.verifyPin,
    );
    if (current == null || !context.mounted) {
      return;
    }
    final next = await PinEntryDialog.show(
      context,
      title: 'Новый PIN-код',
      requireConfirmation: true,
    );
    if (next == null || !context.mounted) {
      return;
    }
    try {
      await repo.savePin(next);
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('PIN-код обновлён')));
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
