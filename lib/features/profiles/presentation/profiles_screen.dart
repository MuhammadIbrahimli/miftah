import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/child_avatar_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/islamic_decor.dart';
import '../../../shared/widgets/pin_entry_dialog.dart';
import '../../../shared/widgets/skeletons/child_avatar_card_skeleton.dart';
import '../../parent/presentation/open_parent_cabinet.dart';
import '../data/children_repository.dart';
import '../domain/models/child.dart';
import 'providers/children_list.dart';

/// Допустимые возрастные группы API (`age_group`).
const _ageGroups = <String>['3-5', '6-9', '10-13'];

/// Подписи возрастных групп для UI.
String _ageGroupLabel(String ageGroup) => switch (ageGroup) {
  '3-5' => '3–5 лет',
  '6-9' => '6–9 лет',
  '10-13' => '10–13 лет',
  _ => ageGroup,
};

/// Экран списка детских профилей и добавления нового.
class ProfilesScreen extends ConsumerWidget {
  /// Создаёт экран профилей.
  const ProfilesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(childrenListProvider);
    final router = GoRouter.maybeOf(context);
    final canPop = router != null
        ? router.canPop()
        : Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const TopArchDecor(),
          childrenAsync.when(
            loading: () => const ProfilesGridSkeleton(),
            error: (error, _) => ErrorView(
              message: ErrorMessageMapper.map(error),
              onRetry: () => ref.read(childrenListProvider.notifier).refresh(),
            ),
            data: (children) => _ProfilesBody(
              children: children,
              canPop: canPop,
              onBack: () {
                final goRouter = GoRouter.maybeOf(context);
                if (goRouter != null) {
                  goRouter.pop();
                } else {
                  Navigator.of(context).maybePop();
                }
              },
              onAdd: () => _showCreateChildDialog(context, ref),
              onSelect: (child) => _openChildProfile(context, ref, child),
              onOpenParent: () => openParentCabinet(context, ref),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openChildProfile(
    BuildContext context,
    WidgetRef ref,
    Child child,
  ) async {
    if (child.hasPin) {
      final pin = await PinEntryDialog.show(
        context,
        title: 'PIN профиля «${child.name}»',
        onVerify: (entered) {
          return ref
              .read(childrenRepositoryProvider)
              .verifyPin(childId: child.id, pinCode: entered);
        },
      );
      if (pin == null || !context.mounted) {
        return;
      }
    }

    if (!context.mounted) {
      return;
    }
    context.push('/child/${child.id}/learn');
  }

  Future<void> _showCreateChildDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => const _CreateChildDialog(),
    );

    if (created == true && context.mounted) {
      await ref.read(childrenListProvider.notifier).refresh();
    }
  }
}

class _ProfilesBody extends StatelessWidget {
  const _ProfilesBody({
    required this.children,
    required this.canPop,
    required this.onBack,
    required this.onAdd,
    required this.onSelect,
    required this.onOpenParent,
  });

  final List<Child> children;
  final bool canPop;
  final VoidCallback onBack;
  final VoidCallback onAdd;
  final ValueChanged<Child> onSelect;
  final VoidCallback onOpenParent;

  @override
  Widget build(BuildContext context) {
    final title = canPop ? 'Управление профилями' : 'Кто учится сегодня?';
    final subtitle = canPop
        ? 'Добавьте или выберите профиль'
        : 'Выберите профиль';

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, canPop ? 12 : 36, 20, 20),
            child: Column(
              children: [
                if (canPop)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Material(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: onBack,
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
                  ),
                if (canPop) const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Star8Decor(size: 14, opacity: 0.7),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.nunito(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Star8Decor(size: 14, opacity: 0.7),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: children.isEmpty
                ? const EmptyState(
                    icon: Icons.child_care_rounded,
                    title: 'Здесь пока тихо',
                    subtitle: 'Добавьте первый профиль — и учёба начнётся!',
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.85,
                        ),
                    itemCount: children.length + 1,
                    itemBuilder: (context, index) {
                      if (index == children.length) {
                        return AddProfileCard(onTap: onAdd);
                      }
                      final child = children[index];
                      return ChildAvatarCard(
                        name: child.name,
                        subtitle: _ageGroupLabel(child.ageGroup),
                        colorIndex: index,
                        hasPin: child.hasPin,
                        onTap: () => onSelect(child),
                      );
                    },
                  ),
          ),
          if (children.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: AddProfileCard(onTap: onAdd),
            ),
          if (!canPop)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
              child: OutlinedButton.icon(
                onPressed: onOpenParent,
                icon: const Icon(Icons.lock_outline, size: 15),
                label: Text(
                  'Панель родителя',
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  minimumSize: const Size.fromHeight(46),
                  side: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.18),
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            )
          else
            const SizedBox(height: 28),
        ],
      ),
    );
  }
}

class _CreateChildDialog extends ConsumerStatefulWidget {
  const _CreateChildDialog();

  @override
  ConsumerState<_CreateChildDialog> createState() => _CreateChildDialogState();
}

class _CreateChildDialogState extends ConsumerState<_CreateChildDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _pinKey = GlobalKey<PinDigitsInputState>();
  String _ageGroup = '6-9';
  String _pin = '';
  bool _isLoading = false;

  /// 0 — имя/возраст, 1 — опциональный PIN.
  int _step = 0;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _goToPinStep() {
    if (!_formKey.currentState!.validate() || _isLoading) {
      return;
    }
    setState(() => _step = 1);
  }

  Future<void> _submit({String? pinCode}) async {
    if (_isLoading) {
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref
          .read(childrenRepositoryProvider)
          .createChild(
            name: _nameController.text.trim(),
            ageGroup: _ageGroup,
            pinCode: pinCode,
          );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      final message = ErrorMessageMapper.map(error);
      if (ErrorMessageMapper.isChildProfileLimitError(error)) {
        Navigator.of(context).pop(false);
        messenger.showSnackBar(SnackBar(content: Text(message)));
      } else {
        messenger.showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _submitWithPin() async {
    final error = validateParentPin(_pin);
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    await _submit(pinCode: _pin);
  }

  @override
  Widget build(BuildContext context) {
    if (_step == 1) {
      return AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Установить PIN для этого профиля',
          textAlign: TextAlign.center,
          style: GoogleFonts.nunito(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Необязательно. PIN защитит профиль от случайного выбора другим ребёнком.',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            PinDigitsInput(
              key: _pinKey,
              enabled: !_isLoading,
              onChanged: (value) => setState(() => _pin = value),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(
          AppSpacing.m,
          0,
          AppSpacing.m,
          AppSpacing.m,
        ),
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppButton(
                label: 'Сохранить PIN',
                onPressed: _isLoading ? null : _submitWithPin,
                isLoading: _isLoading,
              ),
              const SizedBox(height: AppSpacing.s),
              AppButton(
                label: 'Пропустить',
                variant: AppButtonVariant.secondary,
                onPressed: _isLoading ? null : () => _submit(),
              ),
            ],
          ),
        ],
      );
    }

    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Имя ребёнка',
        style: GoogleFonts.nunito(
          fontWeight: FontWeight.w800,
          fontSize: 16,
          color: AppColors.textPrimary,
        ),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: 'Например: Амина',
                filled: true,
                fillColor: AppColors.inputFill,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    width: 1.5,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    width: 1.5,
                  ),
                ),
              ),
              enabled: !_isLoading,
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Введите имя';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.s + AppSpacing.xs),
            DropdownButtonFormField<String>(
              initialValue: _ageGroup,
              decoration: InputDecoration(
                labelText: 'Возраст',
                filled: true,
                fillColor: AppColors.inputFill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: [
                for (final group in _ageGroups)
                  DropdownMenuItem(
                    value: group,
                    child: Text(_ageGroupLabel(group)),
                  ),
              ],
              onChanged: _isLoading
                  ? null
                  : (value) {
                      if (value != null) {
                        _ageGroup = value;
                      }
                    },
            ),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        0,
        AppSpacing.m,
        AppSpacing.m,
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: _isLoading
                    ? null
                    : () => Navigator.of(context).pop(false),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.inputFill,
                  foregroundColor: AppColors.textSecondary,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Отмена',
                  style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppButton(
                label: 'Далее',
                onPressed: _isLoading ? null : _goToPinStep,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
