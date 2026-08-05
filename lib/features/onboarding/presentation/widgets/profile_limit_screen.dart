import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/network/error_message_mapper.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/child_avatar_card.dart';
import '../../../profiles/domain/child_profile_limits.dart';
import '../../../profiles/presentation/providers/children_list.dart';
import '../providers/onboarding_quiz_notifier.dart';
import 'onboarding_quiz_scaffold.dart';

/// Подпись возрастной группы.
String _ageGroupLabel(String ageGroup) => switch (ageGroup) {
  '3-5' => '3–5 лет',
  '6-9' => '6–9 лет',
  '10-13' => '10–13 лет',
  _ => ageGroup,
};

/// Шаг выбора существующего профиля при достижении лимита.
class ProfileLimitScreen extends ConsumerWidget {
  /// Создаёт экран выбора профиля.
  const ProfileLimitScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(childrenListProvider);
    final quiz = ref.watch(onboardingQuizNotifierProvider);
    final notifier = ref.read(onboardingQuizNotifierProvider.notifier);

    return OnboardingQuizScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.starBadge.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.secondary.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.secondary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'У вас уже $kMaxChildProfiles профиля. Новый создать '
                    'нельзя — выберите, для кого применить этот план.',
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Кому открыть план?',
            textAlign: TextAlign.center,
            style: GoogleFonts.literata(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            quiz.childName.trim().isEmpty
                ? 'Мы сохраним выбранный модуль и возрастные настройки.'
                : 'Настройки для «${quiz.childName.trim()}» применим к '
                      'выбранному профилю.',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          childrenAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Text(
              ErrorMessageMapper.map(error),
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(color: AppColors.error),
            ),
            data: (children) {
              if (children.isEmpty) {
                return Text(
                  'Профили не найдены',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(color: AppColors.textSecondary),
                );
              }

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemCount: children.length,
                itemBuilder: (context, index) {
                  final child = children[index];
                  return ChildAvatarCard(
                    name: child.name,
                    subtitle: _ageGroupLabel(child.ageGroup),
                    colorIndex: index,
                    onTap: () => notifier.selectExistingChild(child),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
