import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../profiles/presentation/providers/children_list.dart';
import '../../data/onboarding_preferences.dart';
import '../../domain/onboarding_quiz_state.dart';
import '../providers/onboarding_quiz_notifier.dart';
import 'onboarding_quiz_scaffold.dart';

/// Экран формирования персонального плана с анимацией загрузки.
class LoadingScreen extends ConsumerStatefulWidget {
  /// Создаёт экран загрузки.
  const LoadingScreen({required this.childName, super.key});

  /// Имя ребёнка для подписи.
  final String childName;

  @override
  ConsumerState<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends ConsumerState<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  int _messageIndex = 0;
  bool _isRunning = false;

  static const _messages = [
    'Собираем лучшие уроки...',
    'Настраиваем темп обучения...',
    'Формируем программу...',
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _startMessageRotation();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runIfActive());
  }

  void _startMessageRotation() {
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) {
        return;
      }
      setState(() {
        _messageIndex = (_messageIndex + 1) % _messages.length;
      });
      _startMessageRotation();
    });
  }

  Future<void> _runIfActive() async {
    final quiz = ref.read(onboardingQuizNotifierProvider);
    if (quiz.pageIndex != OnboardingQuizState.loadingPageIndex) {
      _isRunning = false;
      return;
    }
    if (_isRunning) {
      return;
    }
    _isRunning = true;

    final startedAt = DateTime.now();
    final result = await ref
        .read(onboardingQuizNotifierProvider.notifier)
        .createChildProfile();
    final elapsed = DateTime.now().difference(startedAt);
    // Один полный цикл pulse сохраняет анимацию без лишней паузы после API.
    const minDuration = Duration(milliseconds: 1200);
    if (elapsed < minDuration) {
      await Future<void>.delayed(minDuration - elapsed);
    }

    if (!mounted) {
      return;
    }

    final notifier = ref.read(onboardingQuizNotifierProvider.notifier);

    switch (result) {
      case PendingOnboardingResumeAction.completed:
        await ref.read(onboardingPreferencesProvider).markOnboardingSeen();
        notifier.goToPage(OnboardingQuizState.completionPageIndex);
      case PendingOnboardingResumeAction.profileLimitReached:
        ref.invalidate(childrenListProvider);
        notifier.goToPage(OnboardingQuizState.profileLimitPageIndex);
      case PendingOnboardingResumeAction.needsAuth:
        notifier.goToPage(4);
      case PendingOnboardingResumeAction.failed:
        notifier.goToPage(4);
      case PendingOnboardingResumeAction.none:
        _isRunning = false;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quiz = ref.watch(onboardingQuizNotifierProvider);
    final name = widget.childName.trim().isEmpty
        ? 'ребёнка'
        : widget.childName.trim();

    ref.listen(
      onboardingQuizNotifierProvider.select((state) => state.pageIndex),
      (previous, next) {
        if (next == OnboardingQuizState.loadingPageIndex) {
          _isRunning = false;
          WidgetsBinding.instance.addPostFrameCallback((_) => _runIfActive());
        }
      },
    );

    return OnboardingQuizScaffold(
      body: Column(
        children: [
          const SizedBox(height: 48),
          ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.06).animate(
              CurvedAnimation(
                parent: _pulseController,
                curve: Curves.easeInOut,
              ),
            ),
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryLight,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 48,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Формируем программу для $name...',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Literata',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 20),
          const SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          const SizedBox(height: 28),
          SizedBox(
            height: 22,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: Text(
                _messages[_messageIndex],
                key: ValueKey<int>(_messageIndex),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          if (quiz.createError != null) ...[
            const SizedBox(height: 20),
            Text(
              quiz.createError!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 14,
                color: AppColors.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
