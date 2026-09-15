import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/islamic_decor.dart';
import '../../../theme/kids_ui.dart';

/// Точка входа: bounce-маскот + две 3D-кнопки.
class AuthChoiceScreen extends StatefulWidget {
  /// Создаёт экран выбора способа входа.
  const AuthChoiceScreen({super.key});

  @override
  State<AuthChoiceScreen> createState() => _AuthChoiceScreenState();
}

class _AuthChoiceScreenState extends State<AuthChoiceScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.86, end: 1.08), weight: 55),
      TweenSequenceItem(tween: Tween(begin: 1.08, end: 1.0), weight: 45),
    ]).animate(CurvedAnimation(parent: _bounce, curve: Curves.easeOut));
    _bounce.forward();
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const TopArchDecor(opacity: 0.08),
          const BottomArchDecor(opacity: 0.07),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.l),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ScaleTransition(
                        scale: _scale,
                        child: Image.asset(
                          'assets/images/mascot/mascot_happy.png',
                          width: 132,
                          height: 132,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.auto_stories_rounded,
                            size: 88,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Miftah',
                        style: TextStyle(
                          fontFamily: 'Literata',
                          color: AppColors.textPrimary,
                          fontSize: 42,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Откройте мир знаний вместе',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Literata',
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Создайте семейное пространство для добрых открытий '
                        'и первых уверенных шагов в обучении.',
                        textAlign: TextAlign.center,
                        style: kidsUiTextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary.withValues(alpha: 0.82),
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 36),
                      KidsButton(
                        label: 'Создать аккаунт',
                        onPressed: () => context.go('/register'),
                        height: 54,
                        fontSize: 16,
                      ),
                      const SizedBox(height: 12),
                      KidsButton.outline(
                        label: 'Войти',
                        onPressed: () => context.go('/login'),
                        height: 54,
                        fontSize: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
