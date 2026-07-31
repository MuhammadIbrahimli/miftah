import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/pin_entry_dialog.dart';
import '../data/parent_pin_repository.dart';

/// Проверяет или задаёт PIN и открывает родительский кабинет.
///
/// PIN хранится только локально (задаётся при регистрации). Если его нет —
/// например, после входа на новом устройстве — предлагает задать новый.
Future<void> openParentCabinet(BuildContext context, WidgetRef ref) async {
  final repo = ref.read(parentPinRepositoryProvider);
  final stored = await repo.getPin();
  if (!context.mounted) {
    return;
  }

  if (stored == null) {
    final pin = await PinEntryDialog.show(
      context,
      title: 'Задайте PIN-код',
      requireConfirmation: true,
    );
    if (pin == null || !context.mounted) {
      return;
    }
    await repo.savePin(pin);
    if (!context.mounted) {
      return;
    }
    context.push('/parent');
    return;
  }

  final entered = await PinEntryDialog.show(context);
  if (entered == null || !context.mounted) {
    return;
  }

  final ok = await repo.verifyPin(entered);
  if (!context.mounted) {
    return;
  }
  if (!ok) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Неверный PIN-код')));
    return;
  }

  context.push('/parent');
}
