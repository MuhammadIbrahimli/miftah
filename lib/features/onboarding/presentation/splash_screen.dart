import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/islamic_decor.dart';
import '../../../shared/widgets/miftah_logo.dart';
import '../../auth/presentation/providers/auth_state.dart';
import '../data/onboarding_preferences.dart';

const _splashDuration = Duration(milliseconds: 1800);
const _storageTimeout = Duration(seconds: 3);

/// Стартовый экран приложения Soft Storybook.
class SplashScreen extends ConsumerStatefulWidget {
  /// Создаёт splash-экран.
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _animationController.forward();
    _openNextScreen();
  }

  Future<void> _openNextScreen() async {
    final preferences = ref.read(onboardingPreferencesProvider);
    final hasSeenFuture = _resolve(preferences.hasSeenOnboarding());
    final isLoggedInFuture = _resolve(ref.read(authStateProvider.future));

    await Future<void>.delayed(_splashDuration);
    final hasSeenOnboarding = await hasSeenFuture;
    final isLoggedIn = await isLoggedInFuture;

    if (!mounted) return;
    if (isLoggedIn) {
      context.go('/profiles');
    } else if (hasSeenOnboarding) {
      context.go('/auth-choice');
    } else {
      context.go('/onboarding');
    }
  }

  /// Не даёт splash зависнуть, если хранилище не отвечает: при ошибке или
  /// долгом чтении считаем, что пользователь новый. Роутер поправит переход,
  /// когда состояние аутентификации всё же загрузится.
  Future<bool> _resolve(Future<bool> value) {
    return value
        .timeout(_storageTimeout, onTimeout: () => false)
        .onError((_, _) => false);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const TopArchDecor(opacity: 0.1),
          const BottomArchDecor(opacity: 0.08),
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const MiftahLogo(size: 120),
                  const SizedBox(height: 24),
                  Text(
                    'Miftah',
                    style: GoogleFonts.literata(
                      color: AppColors.primary,
                      fontSize: 44,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Исламское обучение для детей',
                    style: GoogleFonts.nunito(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
