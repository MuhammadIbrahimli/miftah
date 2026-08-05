import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/lesson_chrome.dart';
import '../../../profiles/domain/avatar_url.dart';
import '../../../profiles/domain/models/profile_avatar.dart';
import '../../../profiles/presentation/providers/avatars_catalog.dart';
import '../../domain/onboarding_quiz_state.dart';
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
          const SizedBox(height: 8),
          Text(
            'Как зовут вашего ребёнка?',
            textAlign: TextAlign.center,
            style: GoogleFonts.literata(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: ClipOval(
              child: SizedBox(
                width: 96,
                height: 96,
                child: previewUrl != null
                    ? Image.network(
                        previewUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _LetterPreview(name: name),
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
                horizontal: 14,
                vertical: 14,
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
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          Text(
            'Это мальчик или девочка?',
            style: GoogleFonts.nunito(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _GenderChip(
                  label: 'Мальчик',
                  selected: childGender == ChildGender.boy,
                  onTap: () => onGenderChanged(ChildGender.boy),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _GenderChip(
                  label: 'Девочка',
                  selected: childGender == ChildGender.girl,
                  onTap: () => onGenderChanged(ChildGender.girl),
                ),
              ),
            ],
          ),
          if (childGender != null) ...[
            const SizedBox(height: AppSpacing.l),
            Text(
              'Выберите аватар',
              style: GoogleFonts.nunito(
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
              error: (_, _) => Text(
                'Не удалось загрузить аватары',
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  color: AppColors.error,
                ),
              ),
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
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  );
                }
                final selectedValid = avatarId != null &&
                    filtered.any((a) => a.id == avatarId);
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
          style: GoogleFonts.literata(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
            fontSize: 36,
          ),
        ),
      ),
    );
  }
}

class _GenderChip extends StatelessWidget {
  const _GenderChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primaryLight : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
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
              duration: const Duration(milliseconds: 150),
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selectedId == avatar.id
                      ? AppColors.primary
                      : AppColors.border,
                  width: selectedId == avatar.id ? 2.5 : 1,
                ),
              ),
              padding: const EdgeInsets.all(2),
              child: ClipOval(
                child: Image.network(
                  mediaUrlFromPath(avatar.path),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const ColoredBox(
                    color: AppColors.primaryLight,
                    child: Icon(
                      Icons.person_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
