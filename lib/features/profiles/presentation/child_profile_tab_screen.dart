import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/skeletons/lesson_content_skeleton.dart';
import '../../parent/presentation/open_parent_cabinet.dart';
import '../domain/models/child.dart';
import 'providers/children_list.dart';

/// Подписи возрастных групп для UI.
String _ageGroupLabel(String ageGroup) => switch (ageGroup) {
  '3-5' => '3–5 лет',
  '6-9' => '6–9 лет',
  '10-13' => '10–13 лет',
  _ => ageGroup,
};

/// Вкладка профиля выбранного ребёнка.
class ChildProfileTabScreen extends ConsumerWidget {
  /// Создаёт вкладку профиля для [childId].
  const ChildProfileTabScreen({required this.childId, super.key});

  /// Идентификатор профиля ребёнка.
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(childrenListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: childrenAsync.when(
        loading: () => const ChildProfileSkeleton(),
        error: (error, _) => ErrorView(
          message: ErrorMessageMapper.map(error),
          onRetry: () => ref.read(childrenListProvider.notifier).refresh(),
        ),
        data: (children) {
          final matches = children.where((c) => c.id == childId);
          final child = matches.isEmpty ? null : matches.first;
          if (child == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.m),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Профиль не найден',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.m),
                    AppButton(
                      label: 'К списку профилей',
                      onPressed: () => context.go('/profiles'),
                    ),
                  ],
                ),
              ),
            );
          }
          return _ProfileBody(child: child);
        },
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.child});

  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.m),
      children: [
        const SizedBox(height: AppSpacing.m),
        Center(
          child: CircleAvatar(
            radius: 48,
            backgroundColor: AppColors.primaryLight,
            child: Text(
              child.name.isNotEmpty ? child.name[0].toUpperCase() : '?',
              style: theme.textTheme.displaySmall?.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.m),
        Text(
          child.name,
          style: theme.textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          _ageGroupLabel(child.ageGroup),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: 'Сменить ребёнка',
          icon: Icons.swap_horiz_rounded,
          onPressed: () => context.push('/profiles'),
        ),
        const SizedBox(height: AppSpacing.s),
        AppButton(
          label: 'Родительский кабинет',
          variant: AppButtonVariant.secondary,
          icon: Icons.lock_rounded,
          onPressed: () => openParentCabinet(context, ref),
        ),
      ],
    );
  }
}
