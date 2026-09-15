import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/dev/dev_auto_login.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/islamic_decor.dart';
import '../../../theme/kids_ui.dart';
import '../../auth/presentation/providers/auth_state.dart';
import '../../profiles/presentation/providers/active_child_session.dart';
import '../../profiles/presentation/providers/children_list.dart';
import '../data/onboarding_preferences.dart';

// Bounce ~1.1 с + короткая пауза, чтобы бренд успели увидеть.
const _splashDuration = Duration(milliseconds: 2000);
const _devSplashDuration = Duration(milliseconds: 400);
const _storageTimeout = Duration(seconds: 3);

/// Стартовый экран: маскот + soft fade, затем роутинг.
class SplashScreen extends ConsumerStatefulWidget {
  /// Создаёт splash-экран.
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final AnimationController _bounceController;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final Animation<double> _mascotSlide;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _fade = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _scale =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0.82, end: 1.06), weight: 55),
          TweenSequenceItem(tween: Tween(begin: 1.06, end: 1.0), weight: 45),
        ]).animate(
          CurvedAnimation(parent: _bounceController, curve: Curves.easeOut),
        );
    _mascotSlide = Tween<double>(begin: 18, end: 0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeOutCubic),
    );

    _fadeController.forward();
    _bounceController.forward();
    _openNextScreen();
  }

  Future<void> _openNextScreen() async {
    final preferences = ref.read(onboardingPreferencesProvider);
    final hasSeenFuture = _resolve(preferences.hasSeenOnboarding());
    final isLoggedInFuture = _resolve(ref.read(authStateProvider.future));

    // TEMPORARY — remove via skill `remove-dev-auto-login`
    final splashDelay = DevAutoLogin.isActive
        ? _devSplashDuration
        : _splashDuration;
    await Future<void>.delayed(splashDelay);
    final hasSeenOnboarding = await hasSeenFuture;
    final isLoggedIn = await isLoggedInFuture;

    if (!mounted) {
      return;
    }
    if (isLoggedIn) {
      // TEMPORARY — remove via skill `remove-dev-auto-login`
      if (DevAutoLogin.isActive && DevAutoLogin.skipToFirstChild) {
        final opened = await _tryOpenFirstChild();
        if (!mounted) {
          return;
        }
        if (opened) {
          return;
        }
      }
      context.go('/profiles');
    } else if (hasSeenOnboarding) {
      context.go('/auth-choice');
    } else {
      context.go('/onboarding');
    }
  }

  /// Пытается открыть первый детский профиль (dev auto-login).
  Future<bool> _tryOpenFirstChild() async {
    try {
      final children = await ref
          .read(childrenListProvider.future)
          .timeout(_storageTimeout);
      if (children.isEmpty) {
        return false;
      }
      final child = children.first;
      ref.read(activeChildIdProvider.notifier).select(child.id);
      if (!mounted) {
        return false;
      }
      context.go('/child/${child.id}/learn');
      return true;
    } catch (error, stackTrace) {
      debugPrint('DevAutoLogin child skip failed: $error\n$stackTrace');
      return false;
    }
  }

  Future<bool> _resolve(Future<bool> value) {
    return value
        .timeout(_storageTimeout, onTimeout: () => false)
        .onError((_, _) => false);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _bounceController.dispose();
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
              opacity: _fade,
              child: AnimatedBuilder(
                animation: Listenable.merge([_scale, _mascotSlide]),
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _mascotSlide.value),
                    child: Transform.scale(scale: _scale.value, child: child),
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Маскот визуально тяжелее справа (поднятая рука слева) —
                    // лёгкий сдвиг влево выравнивает тело с надписью.
                    Transform.translate(
                      offset: const Offset(-10, 0),
                      child: Image.asset(
                        'assets/images/mascot/mascot_happy.png',
                        width: 148,
                        height: 148,
                        fit: BoxFit.contain,
                        alignment: Alignment.center,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.auto_stories_rounded,
                          size: 96,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Miftah',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Literata',
                        color: AppColors.textPrimary,
                        fontSize: 44,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Исламское обучение для детей',
                      textAlign: TextAlign.center,
                      style: kidsUiTextStyle(
                        color: AppColors.textPrimary.withValues(alpha: 0.82),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
