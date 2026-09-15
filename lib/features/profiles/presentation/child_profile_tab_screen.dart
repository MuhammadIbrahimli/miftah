import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/utils/child_age.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../../../shared/widgets/skeletons/lesson_content_skeleton.dart';
import '../../../theme/kids_ui.dart';
import '../../parent/presentation/open_parent_cabinet.dart';
import '../domain/avatar_url.dart';
import '../domain/models/child.dart';
import '../domain/style/child_style_prefs.dart';
import 'providers/active_child_session.dart';
import 'providers/children_list.dart';
import 'widgets/avatar_with_frame.dart';
import 'widgets/child_chrome_background.dart';

/// Вкладка профиля выбранного ребёнка — детский UI.
class ChildProfileTabScreen extends ConsumerWidget {
  /// Создаёт вкладку профиля для [childId].
  const ChildProfileTabScreen({required this.childId, super.key});

  /// Идентификатор профиля ребёнка.
  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(childrenListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: childrenAsync.when(
        loading: () => const Column(
          children: [
            LessonTopBar(title: 'Профиль', showBack: false),
            Expanded(child: ChildProfileSkeleton()),
          ],
        ),
        error: (error, _) => Column(
          children: [
            const LessonTopBar(title: 'Профиль', showBack: false),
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
          final matches = children.where((c) => c.id == childId);
          final child = matches.isEmpty ? null : matches.first;
          if (child == null) {
            return Column(
              children: [
                const LessonTopBar(title: 'Профиль', showBack: false),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Профиль не найден',
                            style: TextStyle(
                              fontFamily: 'Literata',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          KidsButton(
                            label: 'К списку профилей',
                            onPressed: () {
                              ref.read(activeChildIdProvider.notifier).clear();
                              context.go('/profiles');
                            },
                            height: 52,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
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
    final avatarUrl = resolveAvatarUrl(child.avatarId);
    final initial = child.name.isNotEmpty ? child.name[0].toUpperCase() : '?';
    final prefs = ChildStylePrefs.fromChild(child);

    return Stack(
      children: [
        Positioned.fill(child: ChildChromeBackground(themeId: prefs.themeId)),
        Column(
          children: [
            const LessonTopBar(
              title: 'Профиль',
              subtitle: 'Твоя страница в книге',
              showBack: false,
            ),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  KidsCard(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
                    child: Column(
                      children: [
                        AvatarWithFrame(
                          avatarUrl: avatarUrl,
                          initial: initial,
                          frameId: prefs.avatarFrameId,
                          size: 104,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          child.name,
                          style: TextStyle(
                            fontFamily: 'Literata',
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ageLabel(child.age),
                          style: kidsUiTextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            if (child.currentStreak > 0)
                              _StatChip(
                                icon: Icons.auto_stories_rounded,
                                iconColor: AppColors.streak,
                                label: '${child.currentStreak} дн.',
                                face: AppColors.softChip,
                              ),
                            _StatChip(
                              icon: Icons.star_rounded,
                              iconColor: AppColors.secondary,
                              label: '${child.totalPoints}',
                              face: AppColors.starBadge,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  KidsButton(
                    label: 'Мой стиль',
                    icon: Icons.palette_rounded,
                    onPressed: () =>
                        context.push('/child/${child.id}/profile/style'),
                    height: 54,
                    fontSize: 16,
                  ),
                  const SizedBox(height: 10),
                  KidsButton.soft(
                    label: 'Сменить профиль',
                    icon: Icons.swap_horiz_rounded,
                    onPressed: () {
                      ref.read(activeChildIdProvider.notifier).clear();
                      context.push('/profiles');
                    },
                    height: 48,
                    fontSize: 15,
                  ),
                  const SizedBox(height: 10),
                  KidsButton.soft(
                    label: 'Для мамы и папы',
                    icon: Icons.lock_outline_rounded,
                    onPressed: () => openParentCabinet(context, ref),
                    height: 48,
                    fontSize: 15,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.face,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final Color face;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 7, 12, 7),
      decoration: BoxDecoration(
        color: face,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 0,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: kidsUiTextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
