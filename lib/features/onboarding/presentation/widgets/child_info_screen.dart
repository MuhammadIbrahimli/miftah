import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env.dart';
import '../../../../core/dev/agent_debug_log.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/lesson_chrome.dart';
import '../../../../shared/widgets/optimized_network_image.dart';
import '../../../../theme/kids_ui.dart';
import '../../../profiles/domain/avatar_url.dart';
import '../../../profiles/domain/models/profile_avatar.dart';
import '../../../profiles/presentation/providers/avatars_catalog.dart';
import '../../domain/onboarding_quiz_state.dart';
import 'onboarding_hero_image.dart';
import 'onboarding_quiz_scaffold.dart';

/// Экран имени, пола и выбора аватара.
class ChildInfoScreen extends ConsumerWidget {
  /// Создаёт экран данных ребёнка.
  const ChildInfoScreen({
    required this.name,
    required this.childGender,
    required this.avatarId,
    required this.onNameChanged,
    required this.onGenderChanged,
    required this.onAvatarChanged,
    required this.onSubmit,
    super.key,
  });

  /// Текущее имя ребёнка.
  final String name;

  /// Выбранный пол.
  final ChildGender? childGender;

  /// Выбранный id аватара.
  final String? avatarId;

  /// Обработчик изменения имени.
  final ValueChanged<String> onNameChanged;

  /// Обработчик выбора пола.
  final ValueChanged<ChildGender> onGenderChanged;

  /// Обработчик выбора аватара.
  final ValueChanged<String> onAvatarChanged;

  /// Обработчик кнопки «Создать персональный план».
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avatarsAsync = ref.watch(avatarsCatalogProvider);
    final previewUrl = resolveAvatarUrl(avatarId);

    return OnboardingQuizScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          const OnboardingHeroImage(
            assetPath: 'assets/images/onboarding_child.png',
            aspectRatio: 16 / 10,
            fallbackIcon: Icons.face_rounded,
          ),
          const SizedBox(height: 18),
          Text(
            'Как зовут вашего ребёнка?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Literata',
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(
                      alpha: avatarId != null ? 0.28 : 0.1,
                    ),
                    blurRadius: avatarId != null ? 18 : 8,
                    spreadRadius: avatarId != null ? 2 : 0,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: previewUrl != null
                    ? OptimizedNetworkImage(
                        url: previewUrl,
                        fit: BoxFit.cover,
                        cacheLogicalWidth: 104,
                        errorBuilder: (_, _) => _LetterPreview(name: name),
                      )
                    : _LetterPreview(name: name),
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            onChanged: onNameChanged,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'Например: Ахмад',
              filled: true,
              fillColor: AppColors.inputFill,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 18,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: AppColors.primary, width: 2.5),
              ),
            ),
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          Text(
            'Это мальчик или девочка?',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: KidsButton(
                  label: 'Мальчик',
                  expand: true,
                  height: 48,
                  fontSize: 15,
                  variant: childGender == ChildGender.boy
                      ? KidsButtonVariant.filled
                      : KidsButtonVariant.soft,
                  onPressed: () => onGenderChanged(ChildGender.boy),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: KidsButton(
                  label: 'Девочка',
                  expand: true,
                  height: 48,
                  fontSize: 15,
                  variant: childGender == ChildGender.girl
                      ? KidsButtonVariant.filled
                      : KidsButtonVariant.soft,
                  onPressed: () => onGenderChanged(ChildGender.girl),
                ),
              ),
            ],
          ),
          if (childGender != null) ...[
            const SizedBox(height: AppSpacing.l),
            Text(
              'Выберите аватар',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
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
              error: (error, _) {
                // #region agent log
                agentDebugLog(
                  location: 'child_info_screen.dart:avatarsError',
                  message: 'avatars UI error branch',
                  hypothesisId: 'B',
                  data: {
                    'apiBaseUrl': Env.apiBaseUrl,
                    'error': error.toString(),
                  },
                );
                // #endregion
                return Text(
                  'Не удалось загрузить аватары\n${Env.apiBaseUrl}\n$error',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 13,
                    color: AppColors.error,
                  ),
                );
              },
              data: (avatars) {
                final genderKey = childGender == ChildGender.boy
                    ? 'boy'
                    : 'girl';
                final filtered = avatars
                    .where((a) => a.gender == genderKey)
                    .toList();
                if (filtered.isEmpty) {
                  return Text(
                    'Аватары пока недоступны',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  );
                }
                final selectedValid =
                    avatarId != null && filtered.any((a) => a.id == avatarId);
                if (!selectedValid) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    onAvatarChanged(filtered.first.id);
                  });
                }
                return _AvatarGrid(
                  avatars: filtered,
                  selectedId: selectedValid ? avatarId : filtered.first.id,
                  onSelected: onAvatarChanged,
                );
              },
            ),
          ],
        ],
      ),
      bottom: LessonBottomAction(
        label: 'Создать персональный план',
        onPressed: onSubmit,
      ),
    );
  }
}

class _LetterPreview extends StatelessWidget {
  const _LetterPreview({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final letter = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return ColoredBox(
      color: AppColors.primaryLight,
      child: Center(
        child: Text(
          letter,
          style: TextStyle(
            fontFamily: 'Literata',
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
            fontSize: 36,
          ),
        ),
      ),
    );
  }
}

class _AvatarGrid extends StatelessWidget {
  const _AvatarGrid({
    required this.avatars,
    required this.selectedId,
    required this.onSelected,
  });

  final List<ProfileAvatar> avatars;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        for (final avatar in avatars)
          GestureDetector(
            onTap: () => onSelected(avatar.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selectedId == avatar.id
                      ? AppColors.primary
                      : AppColors.border,
                  width: selectedId == avatar.id ? 3 : 1.5,
                ),
                boxShadow: selectedId == avatar.id
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 14,
                          spreadRadius: 1,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              padding: const EdgeInsets.all(2),
              child: ClipOval(
                child: OptimizedNetworkImage(
                  url: mediaUrlFromPath(avatar.path),
                  fit: BoxFit.cover,
                  cacheLogicalWidth: 80,
                  errorBuilder: (_, _) => ColoredBox(
                    color: AppColors.primaryLight,
                    child: Icon(Icons.person_rounded, color: AppColors.primary),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
