import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/network/error_message_mapper.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/utils/child_age.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/lesson_chrome.dart';
import '../../../shared/widgets/skeletons/lesson_content_skeleton.dart';
import '../../../theme/kids_ui.dart';
import '../../../theme/parent_ui.dart';
import '../../parent/presentation/open_parent_cabinet.dart';
import '../domain/avatar_url.dart';
import '../domain/models/child.dart';
import 'providers/children_list.dart';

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
                            style: GoogleFonts.literata(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          KidsButton(
                            label: 'К списку профилей',
                            onPressed: () => context.go('/profiles'),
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

    return Column(
      children: [
        const LessonTopBar(
          title: 'Профиль',
          subtitle: 'Твоя карточка ученика',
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
                    Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.16),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: avatarUrl != null
                            ? Image.network(
                                avatarUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    _LetterAvatar(initial: initial),
                              )
                            : _LetterAvatar(initial: initial),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      child.name,
                      style: GoogleFonts.literata(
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
                            icon: Icons.local_fire_department_rounded,
                            iconColor: const Color(0xFFE67E22),
                            label: '${child.currentStreak} дн.',
                            face: const Color(0xFFFFF0E4),
                          ),
                        _StatChip(
                          icon: Icons.monetization_on_rounded,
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
                label: 'Сменить профиль',
                icon: Icons.swap_horiz_rounded,
                onPressed: () => context.push('/profiles'),
                height: 54,
                fontSize: 16,
              ),
              const SizedBox(height: 10),
              ParentButton(
                label: 'Родительский кабинет',
                icon: Icons.lock_rounded,
                variant: ParentButtonVariant.outline,
                onPressed: () => openParentCabinet(context, ref),
              ),
            ],
          ),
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
        boxShadow: const [
          BoxShadow(
            color: Color(0x332F4F3E),
            blurRadius: 0,
            offset: Offset(0, 3),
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

class _LetterAvatar extends StatelessWidget {
  const _LetterAvatar({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.primaryLight,
      child: Center(
        child: Text(
          initial,
          style: GoogleFonts.literata(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
