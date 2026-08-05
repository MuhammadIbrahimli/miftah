import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/child_avatar_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/islamic_decor.dart';
import '../../../shared/widgets/skeletons/child_avatar_card_skeleton.dart';
import '../../parent/presentation/open_parent_cabinet.dart';
import '../data/children_repository.dart';
import '../domain/avatar_url.dart';
import '../domain/models/child.dart';
import '../domain/models/profile_avatar.dart';
import 'providers/avatars_catalog.dart';
import 'providers/children_list.dart';

/// Допустимые возрастные группы API (`age_group`).
const _ageGroups = <String>['3-5', '6-9', '10-13'];

/// Аватар по умолчанию при создании профиля.
const _defaultAvatarId = 'boy_1';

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
          const TopArchDecor(opacity: 0.08),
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
              onAdd: () => _showChildFormDialog(context, ref),
              onSelect: (child) => _openChildProfile(context, child),
              onEdit: (child) =>
                  _showChildFormDialog(context, ref, child: child),
              onDelete: (child) => _confirmDeleteChild(context, ref, child),
              onOpenParent: () => openParentCabinet(context, ref),
            ),
          ),
        ],
      ),
    );
  }

  void _openChildProfile(BuildContext context, Child child) {
    // go сбрасывает стек: иначе два StatefulShellRoute делят GlobalKey веток.
    context.go('/child/${child.id}/learn');
  }

  Future<void> _showChildFormDialog(
    BuildContext context,
    WidgetRef ref, {
    Child? child,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _ChildFormDialog(child: child),
    );

    if (saved == true && context.mounted) {
      await ref.read(childrenListProvider.notifier).refresh();
    }
  }

  Future<void> _confirmDeleteChild(
    BuildContext context,
    WidgetRef ref,
    Child child,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        ),
        title: Text(
          'Удалить профиль?',
          style: GoogleFonts.literata(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: AppColors.primary,
          ),
        ),
        content: Text(
          'Профиль «${child.name}» и весь прогресс будут удалены без возможности восстановления.',
          style: GoogleFonts.nunito(
            fontSize: 14,
            height: 1.4,
            color: AppColors.textSecondary,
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
                  onPressed: () => Navigator.of(dialogContext).pop(false),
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
                child: TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.error.withValues(alpha: 0.12),
                    foregroundColor: AppColors.error,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Удалить',
                    style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    try {
      await ref.read(childrenRepositoryProvider).deleteChild(child.id);
      if (!context.mounted) {
        return;
      }
      await ref.read(childrenListProvider.notifier).refresh();
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Профиль «${child.name}» удалён')),
      );
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ErrorMessageMapper.map(error))),
      );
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
    required this.onEdit,
    required this.onDelete,
    required this.onOpenParent,
  });

  final List<Child> children;
  final bool canPop;
  final VoidCallback onBack;
  final VoidCallback onAdd;
  final ValueChanged<Child> onSelect;
  final ValueChanged<Child> onEdit;
  final ValueChanged<Child> onDelete;
  final VoidCallback onOpenParent;

  @override
  Widget build(BuildContext context) {
    final title = canPop ? 'Управление профилями' : 'Кто учится сегодня?';
    final subtitle = canPop
        ? 'Добавьте или выберите профиль'
        : 'Выберите профиль и откройте книгу знаний';

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, canPop ? 8 : 28, 20, 8),
            child: Column(
              children: [
                if (canPop)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: onBack,
                      icon: const Icon(
                        Icons.chevron_left_rounded,
                        color: AppColors.primary,
                        size: 28,
                      ),
                    ),
                  ),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.literata(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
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
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.82,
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
                        avatarUrl: resolveAvatarUrl(child.avatarId),
                        colorIndex: index,
                        onTap: () => onSelect(child),
                        onEdit: () => onEdit(child),
                        onDelete: () => onDelete(child),
                      );
                    },
                  ),
          ),
          if (children.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: SizedBox(
                height: 140,
                child: AddProfileCard(onTap: onAdd),
              ),
            ),
          if (!canPop)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: OutlinedButton.icon(
                onPressed: onOpenParent,
                icon: const Icon(Icons.lock_outline_rounded, size: 16),
                label: Text(
                  'Панель родителя',
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  minimumSize: const Size.fromHeight(48),
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.button),
                  ),
                ),
              ),
            )
          else
            const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// Диалог создания или редактирования профиля ребёнка.
class _ChildFormDialog extends ConsumerStatefulWidget {
  const _ChildFormDialog({this.child});

  final Child? child;

  @override
  ConsumerState<_ChildFormDialog> createState() => _ChildFormDialogState();
}

class _ChildFormDialogState extends ConsumerState<_ChildFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _ageGroup;
  late String _avatarId;
  bool _isLoading = false;

  bool get _isEditing => widget.child != null;

  @override
  void initState() {
    super.initState();
    final child = widget.child;
    _nameController = TextEditingController(text: child?.name ?? '');
    _ageGroup = child?.ageGroup ?? '6-9';
    final existing = child?.avatarId;
    _avatarId = (existing != null &&
            existing != 'default' &&
            int.tryParse(existing) == null)
        ? existing
        : _defaultAvatarId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isLoading) {
      return;
    }

    setState(() => _isLoading = true);
    try {
      final repository = ref.read(childrenRepositoryProvider);
      final name = _nameController.text.trim();
      if (_isEditing) {
        await repository.updateChild(
          id: widget.child!.id,
          name: name,
          ageGroup: _ageGroup,
          avatarId: _avatarId,
        );
      } else {
        await repository.createChild(
          name: name,
          ageGroup: _ageGroup,
          avatarId: _avatarId,
        );
      }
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
      if (!_isEditing && ErrorMessageMapper.isChildProfileLimitError(error)) {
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

  @override
  Widget build(BuildContext context) {
    final avatarsAsync = ref.watch(avatarsCatalogProvider);

    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
      ),
      title: Text(
        _isEditing ? 'Изменить профиль' : 'Новый профиль',
        style: GoogleFonts.literata(
          fontWeight: FontWeight.w700,
          fontSize: 18,
          color: AppColors.primary,
        ),
      ),
      content: SizedBox(
        width: 320,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    hintText: 'Например: Ахмад',
                    labelText: 'Имя ребёнка',
                    filled: true,
                    fillColor: AppColors.inputFill,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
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
                const SizedBox(height: AppSpacing.m),
                Text(
                  'Аватар',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                avatarsAsync.when(
                  loading: () => const SizedBox(
                    height: 72,
                    child: Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                  error: (_, _) => Text(
                    'Не удалось загрузить аватары',
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      color: AppColors.error,
                    ),
                  ),
                  data: (avatars) => _AvatarPicker(
                    avatars: avatars,
                    selectedId: _avatarId,
                    enabled: !_isLoading,
                    onSelected: (id) => setState(() => _avatarId = id),
                  ),
                ),
              ],
            ),
          ),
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
                label: _isEditing ? 'Сохранить' : 'Создать',
                onPressed: _isLoading ? null : _submit,
                isLoading: _isLoading,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AvatarPicker extends StatelessWidget {
  const _AvatarPicker({
    required this.avatars,
    required this.selectedId,
    required this.onSelected,
    required this.enabled,
  });

  final List<ProfileAvatar> avatars;
  final String selectedId;
  final ValueChanged<String> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final avatar in avatars)
          _AvatarChoice(
            avatar: avatar,
            selected: avatar.id == selectedId,
            enabled: enabled,
            onTap: () => onSelected(avatar.id),
          ),
      ],
    );
  }
}

class _AvatarChoice extends StatelessWidget {
  const _AvatarChoice({
    required this.avatar,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final ProfileAvatar avatar;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2.5 : 1,
          ),
        ),
        padding: const EdgeInsets.all(2),
        child: ClipOval(
          child: Image.network(
            mediaUrlFromPath(avatar.path),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const ColoredBox(
              color: AppColors.primaryLight,
              child: Icon(Icons.person_rounded, color: AppColors.primary),
            ),
          ),
        ),
      ),
    );
  }
}
