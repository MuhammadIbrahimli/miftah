import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/geometric_ornament.dart';
import '../../../shared/widgets/islamic_decor.dart';
import '../data/onboarding_preferences.dart';

/// Знакомство с возможностями приложения при первом запуске.
class OnboardingScreen extends ConsumerStatefulWidget {
  /// Создаёт onboarding из трёх страниц.
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isFinishing = false;

  static const _pages = [
    _OnboardingPageData(
      title: 'Учите Коран и основы ислама вместе с ребёнком',
      description:
          'Проводите время вместе, открывая знания шаг за шагом в тёплой и понятной форме.',
      illustration: _FamilyLearningIllustration(),
    ),
    _OnboardingPageData(
      title: 'Увлекательные уроки для разных возрастов',
      description:
          'Короткие задания для детей 6–9 лет, звёзды за старание и награды за новые успехи.',
      illustration: _RewardsIllustration(),
    ),
    _OnboardingPageData(
      title: 'Учитесь офлайн, где угодно',
      description:
          'Загруженные уроки остаются рядом — дома, в дороге и там, где нет интернета.',
      illustration: _OfflineIllustration(),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_isFinishing) return;
    setState(() => _isFinishing = true);
    try {
      await ref.read(onboardingPreferencesProvider).markOnboardingSeen();
    } finally {
      if (mounted) context.go('/auth-choice');
    }
  }

  void _next() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const TopArchDecor(opacity: 0.08),
          const BottomArchDecor(opacity: 0.07),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.s,
                      right: AppSpacing.m,
                    ),
                    child: TextButton(
                      onPressed: _isFinishing ? null : _finish,
                      child: const Text('Пропустить'),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      return _OnboardingPage(data: _pages[index]);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.l,
                    AppSpacing.s,
                    AppSpacing.l,
                    AppSpacing.l,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _pages.length,
                          (index) => AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: index == _currentPage ? 28 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: index == _currentPage
                                  ? AppColors.primary
                                  : AppColors.primary.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.l),
                      ElevatedButton(
                        onPressed: _isFinishing
                            ? null
                            : isLastPage
                            ? _finish
                            : _next,
                        child: _isFinishing
                            ? const SizedBox.square(
                                dimension: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Text(isLastPage ? 'Начать' : 'Далее'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.l,
        vertical: AppSpacing.s,
      ),
      child: Column(
        children: [
          SizedBox(height: 248, child: Center(child: data.illustration)),
          const SizedBox(height: AppSpacing.l),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: textTheme.displaySmall?.copyWith(height: 1.16),
          ),
          const SizedBox(height: AppSpacing.m),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Text(
              data.description,
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.title,
    required this.description,
    required this.illustration,
  });

  final String title;
  final String description;
  final Widget illustration;
}

class _IllustrationFrame extends StatelessWidget {
  const _IllustrationFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 224,
      height: 224,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(64),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.09),
          width: 2,
        ),
      ),
      child: child,
    );
  }
}

class _FamilyLearningIllustration extends StatelessWidget {
  const _FamilyLearningIllustration();

  @override
  Widget build(BuildContext context) {
    return const _IllustrationFrame(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 24,
            right: 28,
            child: GeometricOrnament(size: 38, backgroundOpacity: 0.7),
          ),
          Icon(Icons.menu_book_rounded, size: 104, color: AppColors.primary),
          Positioned(
            left: 37,
            bottom: 35,
            child: Icon(
              Icons.family_restroom_rounded,
              size: 48,
              color: AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardsIllustration extends StatelessWidget {
  const _RewardsIllustration();

  @override
  Widget build(BuildContext context) {
    return _IllustrationFrame(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 116,
            height: 116,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              size: 64,
              color: AppColors.secondary,
            ),
          ),
          const Positioned(
            left: 17,
            top: 40,
            child: GeometricOrnament(size: 46, backgroundOpacity: 0.8),
          ),
          const Positioned(
            right: 17,
            bottom: 37,
            child: GeometricOrnament(size: 52, backgroundOpacity: 0.55),
          ),
          const Positioned(
            right: 44,
            top: 24,
            child: Icon(
              Icons.star_rounded,
              size: 30,
              color: AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _OfflineIllustration extends StatelessWidget {
  const _OfflineIllustration();

  @override
  Widget build(BuildContext context) {
    return const _IllustrationFrame(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.cloud_rounded, size: 130, color: AppColors.primary),
          Icon(Icons.download_done_rounded, size: 58, color: Colors.white),
          Positioned(
            right: 30,
            bottom: 30,
            child: CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.secondary,
              child: Icon(Icons.wifi_off_rounded, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
