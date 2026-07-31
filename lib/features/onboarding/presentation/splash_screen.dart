import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/geometric_ornament.dart';
import '../../../shared/widgets/islamic_decor.dart';
import '../../auth/presentation/providers/auth_state.dart';
import '../data/onboarding_preferences.dart';

const _splashDuration = Duration(milliseconds: 1800);
const _storageTimeout = Duration(seconds: 3);

/// Стартовый экран приложения.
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
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          const TopArchDecor(color: Colors.white, opacity: 0.13),
          const BottomArchDecor(color: Colors.white, opacity: 0.11),
          const Positioned(
            top: 136,
            left: 32,
            child: GeometricOrnament(
              size: 48,
              strokeColor: Colors.white,
              backgroundOpacity: 0.2,
              animated: true,
            ),
          ),
          const Positioned(
            right: 32,
            bottom: 136,
            child: GeometricOrnament(
              size: 56,
              strokeColor: Colors.white,
              backgroundOpacity: 0.16,
              animated: true,
            ),
          ),
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CrescentLogo(size: 112, color: Colors.white),
                  const SizedBox(height: 20),
                  Text(
                    'Miftah',
                    style: GoogleFonts.amiri(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Исламское обучение для детей',
                    style: GoogleFonts.nunito(
                      color: Colors.white.withValues(alpha: 0.82),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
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
