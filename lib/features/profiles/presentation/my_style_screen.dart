import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../../../shared/widgets/optimized_network_image.dart';
import '../../../shared/widgets/skeletons/lesson_content_skeleton.dart';
import '../../../theme/kids_ui.dart';
import '../domain/avatar_url.dart';
import '../domain/child_edit_scope.dart';
import '../domain/models/child.dart';
import '../domain/models/profile_avatar.dart';
import '../domain/style/avatar_frames.dart';
import '../domain/style/child_palettes.dart';
import '../domain/style/child_style_prefs.dart';
import '../domain/style/child_themes.dart';
import '../domain/style/style_unlocks.dart';
import '../../../shared/widgets/sound_settings_controls.dart';
import 'providers/avatars_catalog.dart';
import 'providers/children_list.dart';
import 'widgets/avatar_with_frame.dart';
import 'widgets/child_chrome_background.dart';
import 'widgets/style_unlock_dialog.dart';

/// Экран детской персонализации «Мой стиль».
class MyStyleScreen extends ConsumerStatefulWidget {
  /// Создаёт экран стиля для профиля [childId].
  const MyStyleScreen({required this.childId, super.key});

  /// Идентификатор профиля ребёнка.
  final String childId;

  @override
  ConsumerState<MyStyleScreen> createState() => _MyStyleScreenState();
}

class _MyStyleScreenState extends ConsumerState<MyStyleScreen> {
  bool _saving = false;

  Future<void> _showUnlockDialog({
    required String itemLabel,
    required String requirementHint,
  }) {
    return showStyleUnlockDialog(
      context: context,
      itemLabel: itemLabel,
      requirementHint: requirementHint,
    );
  }

  Future<void> _save({
    String? avatarId,
    String? paletteId,
    String? themeId,
    String? avatarFrameId,
  }) async {
    if (_saving) {
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(childrenListProvider.notifier)
          .updateStyle(
            id: widget.childId,
            avatarId: avatarId,
            paletteId: paletteId,
            themeId: themeId,
            avatarFrameId: avatarFrameId,
          );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Сохранено',
              style: kidsUiTextStyle(fontSize: 14, color: AppColors.surface),
            ),
            duration: const Duration(milliseconds: 900),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ErrorMessageMapper.map(error),
            style: kidsUiTextStyle(fontSize: 14, color: AppColors.surface),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final childrenAsync = ref.watch(childrenListProvider);
    final avatarsAsync = ref.watch(avatarsCatalogProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: childrenAsync.when(
        loading: () => const Column(
          children: [
            LessonTopBar(
              title: 'Мой стиль',
              subtitle: ChildEditScope.childStyleSubtitle,
            ),
            Expanded(child: LessonContentSkeleton()),
          ],
        ),
        error: (error, _) => Column(
          children: [
            const LessonTopBar(
              title: 'Мой стиль',
              subtitle: ChildEditScope.childStyleSubtitle,
            ),
            Expanded(
              child: ErrorView(
                message: ErrorMessageMapper.map(error),
                onRetry: () =>
                    ref.read(childrenListProvider.notifier).refresh(),
              ),
            ),
          ],
        ),
        data: (children) {
          final matches = children.where((c) => c.id == widget.childId);
          final child = matches.isEmpty ? null : matches.first;
          if (child == null) {
            return Column(
              children: [
                const LessonTopBar(
                  title: 'Мой стиль',
                  subtitle: ChildEditScope.childStyleSubtitle,
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      'Профиль не найден',
                      style: TextStyle(
                        fontFamily: 'Literata',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }
          return _MyStyleBody(
            child: child,
            avatarsAsync: avatarsAsync,
            saving: _saving,
            unlockAccess: StyleUnlockAccess.fromChild(child),
            onAvatar: (id) => _save(avatarId: id),
            onPalette: (id) {
              final access = StyleUnlockAccess.fromChild(child);
              if (!access.canSelectPalette(id)) {
                _showUnlockDialog(
                  itemLabel: ChildPalette.of(id).label,
                  requirementHint: paletteUnlockRequirement(id).hintLabel(),
                );
                return;
              }
              _save(paletteId: id.apiId);
            },
            onTheme: (id) {
              final access = StyleUnlockAccess.fromChild(child);
              if (!access.canSelectTheme(id)) {
                _showUnlockDialog(
                  itemLabel: ChildThemeStyle.of(id).label,
                  requirementHint: themeUnlockRequirement(id).hintLabel(),
                );
                return;
              }
              _save(themeId: id.apiId);
            },
            onFrame: (id) {
              final access = StyleUnlockAccess.fromChild(child);
              if (!access.canSelectFrame(id)) {
                _showUnlockDialog(
                  itemLabel: AvatarFrame.of(id).label,
                  requirementHint: frameUnlockRequirement(id).hintLabel(),
                );
                return;
              }
              _save(avatarFrameId: id.apiId);
            },
          );
        },
      ),
    );
  }
}

class _MyStyleBody extends StatelessWidget {
  const _MyStyleBody({
    required this.child,
    required this.avatarsAsync,
    required this.saving,
    required this.unlockAccess,
    required this.onAvatar,
    required this.onPalette,
    required this.onTheme,
    required this.onFrame,
  });

  final Child child;
  final AsyncValue<List<ProfileAvatar>> avatarsAsync;
  final bool saving;
  final StyleUnlockAccess unlockAccess;
  final ValueChanged<String> onAvatar;
  final ValueChanged<ChildPaletteId> onPalette;
  final ValueChanged<ChildThemeId> onTheme;
  final ValueChanged<AvatarFrameId> onFrame;

  @override
  Widget build(BuildContext context) {
    final prefs = ChildStylePrefs.fromChild(child);
    final initial = child.name.isNotEmpty ? child.name[0].toUpperCase() : '?';
    final avatarUrl = resolveAvatarUrl(child.avatarId);

    return Stack(
      children: [
        Positioned.fill(child: ChildChromeBackground(themeId: prefs.themeId)),
        Column(
          children: [
            const LessonTopBar(
              title: 'Мой стиль',
              subtitle: ChildEditScope.childStyleSubtitle,
            ),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                children: [
                  Center(
                    child: AvatarWithFrame(
                      avatarUrl: avatarUrl,
                      initial: initial,
                      frameId: prefs.avatarFrameId,
                      size: 112,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    child.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Literata',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _SectionTitle(title: 'Аватар'),
                  const SizedBox(height: 10),
                  avatarsAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (_, _) => Text(
                      'Не удалось загрузить аватары',
                      style: kidsUiTextStyle(
                        fontSize: 14,
                        color: AppColors.error,
                      ),
                    ),
                    data: (avatars) => _AvatarGrid(
                      avatars: avatars,
                      selectedId: child.avatarId,
                      enabled: !saving,
                      onSelected: onAvatar,
                    ),
                  ),
                  const SizedBox(height: 22),
                  _SectionTitle(title: 'Палитра'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final palette in ChildPalette.all)
                        _PaletteChip(
                          palette: palette,
                          selected: prefs.paletteId == palette.id,
                          locked: !unlockAccess.canSelectPalette(palette.id),
                          unlockHint: unlockAccess.canSelectPalette(palette.id)
                              ? null
                              : paletteUnlockRequirement(
                                  palette.id,
                                ).hintLabel(),
                          enabled: !saving,
                          onTap: () => onPalette(palette.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _SectionTitle(title: 'Тема'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final theme in ChildThemeStyle.all)
                        _ThemeCard(
                          theme: theme,
                          selected: prefs.themeId == theme.id,
                          locked: !unlockAccess.canSelectTheme(theme.id),
                          unlockHint: unlockAccess.canSelectTheme(theme.id)
                              ? null
                              : themeUnlockRequirement(theme.id).hintLabel(),
                          enabled: !saving,
                          onTap: () => onTheme(theme.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _SectionTitle(title: 'Рамка'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (final frame in AvatarFrame.all) ...[
                        if (frame != AvatarFrame.all.first)
                          const SizedBox(width: 10),
                        Expanded(
                          child: _FrameChoice(
                            frame: frame,
                            avatarUrl: avatarUrl,
                            initial: initial,
                            selected: prefs.avatarFrameId == frame.id,
                            locked: !unlockAccess.canSelectFrame(frame.id),
                            unlockHint: unlockAccess.canSelectFrame(frame.id)
                                ? null
                                : frameUnlockRequirement(frame.id).hintLabel(),
                            enabled: !saving,
                            onTap: () => onFrame(frame.id),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 22),
                  _SectionTitle(title: 'Звук'),
                  const SizedBox(height: 10),
                  const SoundSettingsControls(),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: 'Literata',
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
      ),
    );
  }
}

class _AvatarGrid extends StatelessWidget {
  const _AvatarGrid({
    required this.avatars,
    required this.selectedId,
    required this.enabled,
    required this.onSelected,
  });

  final List<ProfileAvatar> avatars;
  final String selectedId;
  final bool enabled;
  final ValueChanged<String> onSelected;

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
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 3 : 2,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.18),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: ClipOval(
            child: OptimizedNetworkImage(
              url: mediaUrlFromPath(avatar.path),
              fit: BoxFit.cover,
              cacheLogicalWidth: 64,
              errorBuilder: (_, _) => ColoredBox(
                color: AppColors.primaryLight,
                child: Icon(Icons.person_rounded, color: AppColors.primary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PaletteChip extends StatelessWidget {
  const _PaletteChip({
    required this.palette,
    required this.selected,
    required this.locked,
    this.unlockHint,
    required this.enabled,
    required this.onTap,
  });

  final ChildPalette palette;
  final bool selected;
  final bool locked;
  final String? unlockHint;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 104,
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 2.5 : 1.5,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _Swatch(color: palette.primary),
                      const SizedBox(width: 4),
                      _Swatch(color: palette.secondary),
                      const SizedBox(width: 4),
                      _Swatch(color: palette.primaryLight),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    palette.label,
                    style: kidsUiTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  if (locked && unlockHint != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      unlockHint!,
                      style: kidsUiTextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                        height: 1.2,
                      ),
                    ),
                  ],
                ],
              ),
              if (locked)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Icon(
                      Icons.lock_rounded,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.theme,
    required this.selected,
    required this.locked,
    this.unlockHint,
    required this.enabled,
    required this.onTap,
  });

  final ChildThemeStyle theme;
  final bool selected;
  final bool locked;
  final String? unlockHint;
  final bool enabled;
  final VoidCallback onTap;

  IconData get _icon => switch (theme.id) {
    ChildThemeId.book => Icons.menu_book_rounded,
    ChildThemeId.garden => Icons.eco_rounded,
    ChildThemeId.stars => Icons.star_rounded,
    ChildThemeId.ornament => Icons.brightness_5_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: locked
          ? '${theme.label}. Закрыто. ${unlockHint ?? ''}'
          : '${theme.label}. ${theme.description}',
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: GestureDetector(
          onTap: enabled ? onTap : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 156,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
                width: selected ? 2.5 : 1.5,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    height: 76,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ChildChromeBackground(themeId: theme.id),
                        Center(
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.surface.withValues(alpha: 0.88),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primary.withValues(
                                  alpha: 0.13,
                                ),
                              ),
                            ),
                            child: Icon(
                              _icon,
                              color: AppColors.primary,
                              size: 21,
                            ),
                          ),
                        ),
                        if (selected)
                          Positioned(
                            top: 7,
                            right: 7,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.surface,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                Icons.check_rounded,
                                size: 15,
                                color: AppColors.surface,
                              ),
                            ),
                          ),
                        if (locked)
                          Positioned(
                            top: 7,
                            right: 7,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Icon(
                                Icons.lock_rounded,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Text(
                    theme.label,
                    style: kidsUiTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Padding(
                  padding: const EdgeInsets.fromLTRB(3, 0, 3, 3),
                  child: Text(
                    locked && unlockHint != null
                        ? unlockHint!
                        : theme.description,
                    style: kidsUiTextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FrameChoice extends StatelessWidget {
  const _FrameChoice({
    required this.frame,
    required this.avatarUrl,
    required this.initial,
    required this.selected,
    required this.locked,
    this.unlockHint,
    required this.enabled,
    required this.onTap,
  });

  final AvatarFrame frame;
  final String? avatarUrl;
  final String initial;
  final bool selected;
  final bool locked;
  final String? unlockHint;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 2.5 : 1.5,
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                children: [
                  AvatarWithFrame(
                    avatarUrl: avatarUrl,
                    initial: initial,
                    frameId: frame.id,
                    size: 56,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    frame.label,
                    textAlign: TextAlign.center,
                    style: kidsUiTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  if (locked && unlockHint != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      unlockHint!,
                      textAlign: TextAlign.center,
                      style: kidsUiTextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                        height: 1.2,
                      ),
                    ),
                  ],
                ],
              ),
              if (locked)
                Positioned(
                  top: 0,
                  right: 4,
                  child: Icon(
                    Icons.lock_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
