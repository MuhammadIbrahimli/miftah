import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/module_icons.dart';
import '../../../../theme/kids_ui.dart';
import '../../domain/models/module_summary.dart';
import '../providers/daily_goal.dart';

/// Нижний лист выбора модуля как «цели на день».
class DailyGoalPickerSheet extends ConsumerWidget {
  /// Создаёт лист выбора цели.
  const DailyGoalPickerSheet({
    required this.childId,
    required this.modules,
    required this.selectedModuleId,
    super.key,
  });

  /// Профиль ребёнка.
  final String childId;

  /// Доступные модули.
  final List<ModuleSummary> modules;

  /// Текущая цель (может быть `null` — «любой раздел»).
  final String? selectedModuleId;

  /// Показывает лист выбора цели.
  static Future<void> show(
    BuildContext context, {
    required String childId,
    required List<ModuleSummary> modules,
    required String? selectedModuleId,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DailyGoalPickerSheet(
        childId: childId,
        modules: modules,
        selectedModuleId: selectedModuleId,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Цель на сегодня',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Literata',
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Выбери раздел — в greeting покажем, что открыть сегодня',
              textAlign: TextAlign.center,
              style: kidsUiTextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 18),
            _GoalChoiceTile(
              label: 'Любой раздел — 1 урок',
              icon: Icons.auto_stories_rounded,
              selected: selectedModuleId == null,
              onTap: () => _pick(context, ref, null),
            ),
            const SizedBox(height: 10),
            for (final module in modules) ...[
              _GoalChoiceTile(
                label: module.title,
                icon: ModuleIcons.fallbackIconFor(module.id),
                iconAsset: ModuleIcons.assetFor(module.id),
                moduleId: module.id,
                selected: selectedModuleId == module.id,
                onTap: () => _pick(context, ref, module.id),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    String? moduleId,
  ) async {
    await setDailyGoalModule(ref, childId: childId, moduleId: moduleId);
    if (!context.mounted) {
      return;
    }
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            moduleId == null
                ? 'Цель: пройти любой урок сегодня'
                : 'Цель на сегодня обновлена',
            style: kidsUiTextStyle(fontSize: 14, color: AppColors.surface),
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1200),
        ),
      );
  }
}

class _GoalChoiceTile extends StatelessWidget {
  const _GoalChoiceTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.iconAsset,
    this.moduleId,
  });

  final String label;
  final IconData icon;
  final String? iconAsset;
  final String? moduleId;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconTileBg = moduleId != null
        ? (ModuleIcons.iconTileBackgroundFor(moduleId!) ?? AppColors.inputFill)
        : AppColors.inputFill;

    return Material(
      color: selected
          ? AppColors.primaryLight.withValues(alpha: 0.65)
          : AppColors.inputFill,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              if (iconAsset != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 28,
                    height: 28,
                    color: iconTileBg,
                    alignment: Alignment.center,
                    child: Image.asset(
                      iconAsset!,
                      width: 28,
                      height: 28,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          Icon(icon, color: AppColors.primary),
                    ),
                  ),
                )
              else
                Icon(icon, color: AppColors.primary, size: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: kidsUiTextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
