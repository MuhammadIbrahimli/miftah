import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/module_colors.dart';
import '../../../../shared/widgets/module_icons.dart';
import '../../../../theme/kids_ui.dart';
import 'onboarding_hero_image.dart';
import 'onboarding_quiz_scaffold.dart';

/// Вариант цели обучения в квизе.
typedef GoalOption = ({
  String? moduleId,
  String label,
  IconData icon,
  String? iconAsset,
  Color color,
});

/// Экран выбора первого модуля: выбор с bounce + check, затем переход.
class GoalQuestionScreen extends StatefulWidget {
  /// Создаёт экран выбора цели.
  const GoalQuestionScreen({required this.onSelect, super.key});

  /// Обработчик выбора цели (`moduleId` = `null` для «всё по шагам»).
  final ValueChanged<String?> onSelect;

  static final options = <GoalOption>[
    (
      moduleId: 'alphabet',
      label: 'Арабский алфавит',
      icon: ModuleIcons.fallbackIconFor('alphabet'),
      iconAsset: ModuleIcons.assetFor('alphabet'),
      color: ModuleIcons.accentColorFor('alphabet'),
    ),
    (
      moduleId: 'surahs',
      label: 'Суры',
      icon: ModuleIcons.fallbackIconFor('surahs'),
      iconAsset: ModuleIcons.assetFor('surahs'),
      color: ModuleIcons.accentColorFor('surahs'),
    ),
    (
      moduleId: 'dua',
      label: 'Азкары и адабы',
      icon: ModuleIcons.fallbackIconFor('dua'),
      iconAsset: ModuleIcons.assetFor('dua'),
      color: ModuleIcons.accentColorFor('dua'),
    ),
    (
      moduleId: 'god_names',
      label: 'Имена Аллаха',
      icon: ModuleIcons.fallbackIconFor('god_names'),
      iconAsset: ModuleIcons.assetFor('god_names'),
      color: ModuleIcons.accentColorFor('god_names'),
    ),
    (
      moduleId: null,
      label: 'Всё по шагам',
      icon: Icons.auto_stories_rounded,
      iconAsset: null,
      color: ModuleColors.storiesAccent,
    ),
  ];

  @override
  State<GoalQuestionScreen> createState() => _GoalQuestionScreenState();
}

class _GoalQuestionScreenState extends State<GoalQuestionScreen> {
  int? _selectedIndex;
  bool _locking = false;

  Future<void> _pick(int index) async {
    if (_locking) {
      return;
    }
    setState(() {
      _selectedIndex = index;
      _locking = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 420));
    if (!mounted) {
      return;
    }
    widget.onSelect(GoalQuestionScreen.options[index].moduleId);
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingQuizScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          const OnboardingHeroImage(
            assetPath: 'assets/images/onboarding_goals.png',
            aspectRatio: 16 / 10,
            fallbackIcon: Icons.explore_rounded,
          ),
          const SizedBox(height: 20),
          Text(
            'Что хотите изучить в первую очередь?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Literata',
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 28),
          for (var i = 0; i < GoalQuestionScreen.options.length; i++) ...[
            _GoalCard(
              label: GoalQuestionScreen.options[i].label,
              icon: GoalQuestionScreen.options[i].icon,
              iconAsset: GoalQuestionScreen.options[i].iconAsset,
              color: GoalQuestionScreen.options[i].color,
              selected: _selectedIndex == i,
              onTap: () => _pick(i),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
    this.iconAsset,
  });

  final String label;
  final IconData icon;
  final String? iconAsset;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.04 : 1,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: KidsCard(
        onTap: onTap,
        color: selected ? color.withValues(alpha: 0.10) : AppColors.surface,
        border: Border.all(
          color: selected ? color : AppColors.border,
          width: selected ? 2.5 : 1.5,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withValues(alpha: 0.25)),
              ),
              alignment: Alignment.center,
              child: iconAsset != null
                  ? Image.asset(
                      iconAsset!,
                      width: 26,
                      height: 26,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) =>
                          Icon(icon, color: color, size: 24),
                    )
                  : Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Literata',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            AnimatedOpacity(
              opacity: selected ? 1 : 0,
              duration: const Duration(milliseconds: 180),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
