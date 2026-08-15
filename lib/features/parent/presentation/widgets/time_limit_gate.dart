import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../theme/parent_ui.dart';
import '../../../profiles/presentation/providers/active_child_session.dart';
import '../open_parent_cabinet.dart';

/// Полноэкранная блокировка детского режима после дневного лимита.
class TimeLimitGate extends ConsumerWidget {
  /// Создаёт затвор лимита.
  const TimeLimitGate({required this.childName, super.key});

  /// Имя ребёнка для обращения.
  final String childName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Positioned.fill(
      child: Material(
        color: ParentColors.background.withValues(alpha: 0.96),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ParentColors.surface,
                    border: Border.all(color: ParentColors.border),
                  ),
                  child: Icon(
                    Icons.nightlight_round,
                    color: ParentColors.accent,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'На сегодня достаточно',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Literata',
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: ParentColors.accent,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$childName уже позанимался положенное время. '
                  'Книга знаний подождёт до завтра.',
                  textAlign: TextAlign.center,
                  style: parentTextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: ParentColors.muted,
                    height: 1.4,
                  ),
                ),
                const Spacer(),
                ParentButton(
                  label: 'К списку профилей',
                  icon: Icons.swap_horiz_rounded,
                  onPressed: () {
                    ref.read(activeChildIdProvider.notifier).clear();
                    context.go('/profiles');
                  },
                ),
                const SizedBox(height: 10),
                ParentButton(
                  label: 'Кабинет родителя',
                  icon: Icons.lock_outline_rounded,
                  variant: ParentButtonVariant.outline,
                  onPressed: () => openParentCabinet(context, ref),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
