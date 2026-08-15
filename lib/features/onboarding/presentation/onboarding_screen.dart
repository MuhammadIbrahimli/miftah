import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/onboarding_preferences.dart';
import '../../profiles/presentation/providers/active_child_session.dart';
import 'providers/onboarding_quiz_notifier.dart';
import 'widgets/age_question_screen.dart';
import 'widgets/child_info_screen.dart';
import 'widgets/completion_screen.dart';
import 'widgets/goal_question_screen.dart';
import 'widgets/loading_screen.dart';
import 'widgets/parent_account_screen.dart';
import 'widgets/parent_pin_screen.dart';
import 'widgets/profile_limit_screen.dart';
import 'widgets/welcome_screen.dart';

/// Интерактивный onboarding-квиз с PageView и Riverpod-состоянием.
class OnboardingScreen extends ConsumerStatefulWidget {
  /// Создаёт экран onboarding-квиза.
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _syncPage(int index) {
    if (!_pageController.hasClients) {
      return;
    }
    if (_pageController.page?.round() == index) {
      return;
    }
    final current = _pageController.page?.round() ?? 0;
    // Скачок через шаг (например 4→6 после логина) — без анимации,
    // иначе PageView не построит целевую страницу вовремя.
    if ((current - index).abs() > 1) {
      _pageController.jumpToPage(index);
      return;
    }
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _buildPage(int index) {
    final quiz = ref.watch(onboardingQuizNotifierProvider);
    final notifier = ref.read(onboardingQuizNotifierProvider.notifier);

    return switch (index) {
      0 => WelcomeScreen(onStart: notifier.nextPage),
      1 => AgeQuestionScreen(onSelect: notifier.selectAge),
      2 => GoalQuestionScreen(onSelect: notifier.selectPreferredModule),
      3 => ChildInfoScreen(
        name: quiz.childName,
        childGender: quiz.childGender,
        avatarId: quiz.avatarId,
        onNameChanged: notifier.setChildName,
        onGenderChanged: notifier.setChildGender,
        onAvatarChanged: notifier.setAvatarId,
        onSubmit: quiz.canProceedToAccount ? notifier.nextPage : null,
      ),
      4 => const ParentAccountScreen(),
      5 => const ParentPinScreen(),
      6 => LoadingScreen(childName: quiz.childName),
      7 => const ProfileLimitScreen(),
      8 => CompletionScreen(
        childName: quiz.childName,
        onStartLearning: () async {
          final childId = quiz.createdChildId;
          if (childId == null) {
            return;
          }
          final router = GoRouter.of(context);
          await ref.read(onboardingPreferencesProvider).markOnboardingSeen();
          ref.read(activeChildIdProvider.notifier).select(childId);
          if (mounted) {
            router.go('/child/$childId/learn');
          }
        },
      ),
      _ => const SizedBox.shrink(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final pageIndex = ref.watch(
      onboardingQuizNotifierProvider.select((state) => state.pageIndex),
    );

    ref.listen(
      onboardingQuizNotifierProvider.select((state) => state.pageIndex),
      (previous, next) {
        if (previous != next) {
          _syncPage(next);
        }
      },
    );

    return PageView.builder(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: OnboardingQuizNotifier.pageCount,
      itemBuilder: (context, index) {
        if (index != pageIndex && (index - pageIndex).abs() > 1) {
          return const SizedBox.shrink();
        }
        return _buildPage(index);
      },
    );
  }
}
