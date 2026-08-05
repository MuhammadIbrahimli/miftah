import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_theme.dart';

/// Стиль полей ввода для экранов входа и регистрации.
InputDecoration authFieldDecoration({
  required String hint,
  required IconData icon,
  Widget? suffix,
}) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.card),
    borderSide: const BorderSide(color: AppColors.border, width: 1.5),
  );

  return InputDecoration(
    hintText: hint,
    prefixIcon: Icon(icon, size: 18, color: AppColors.textSecondary),
    suffixIcon: suffix,
    filled: true,
    fillColor: AppColors.inputFill,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    border: border,
    enabledBorder: border,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      borderSide: const BorderSide(color: AppColors.error, width: 1.5),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      borderSide: const BorderSide(color: AppColors.error, width: 1.5),
    ),
  );
}

/// Переключатель «Войти / Регистрация» в стиле Figma.
class AuthTabs extends StatelessWidget {
  /// Создаёт вкладки аутентификации.
  const AuthTabs({
    required this.isLogin,
    required this.onLogin,
    required this.onRegister,
    super.key,
  });

  /// Выбрана ли вкладка «Войти».
  final bool isLogin;

  /// Переход на экран входа.
  final VoidCallback? onLogin;

  /// Переход на экран регистрации.
  final VoidCallback? onRegister;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            Expanded(
              child: _TabChip(
                label: 'Войти',
                selected: isLogin,
                onTap: onLogin,
              ),
            ),
            Expanded(
              child: _TabChip(
                label: 'Регистрация',
                selected: !isLogin,
                onTap: onRegister,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.surface : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Плавная смена содержимого внутри [AuthFormCard].
///
/// Кросс-фейд выравнивается по верхнему краю, чтобы поля не смещались
/// при разной высоте форм.
class AuthContentSwitcher extends StatelessWidget {
  /// Создаёт переключатель содержимого с [child].
  const AuthContentSwitcher({required this.child, this.slideFrom, super.key});

  /// Текущее содержимое.
  final Widget child;

  /// Начальное смещение нового содержимого.
  ///
  /// Если не задано, используется только кросс-фейд.
  final Offset? slideFrom;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 240),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final fadedChild = FadeTransition(opacity: animation, child: child);
        final offset = slideFrom;
        if (offset == null) {
          return fadedChild;
        }
        return SlideTransition(
          position: Tween<Offset>(
            begin: offset,
            end: Offset.zero,
          ).animate(animation),
          child: fadedChild,
        );
      },
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: Alignment.topCenter,
          children: [...previousChildren, ?currentChild],
        );
      },
      child: child,
    );
  }
}

/// Основная кнопка аутентификации с тенью в стиле Figma.
class PrimaryAuthButton extends StatelessWidget {
  /// Создаёт кнопку с [label].
  const PrimaryAuthButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    super.key,
  });

  /// Текст кнопки.
  final String label;

  /// Обработчик нажатия.
  final VoidCallback? onPressed;

  /// Показывать индикатор загрузки.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.button),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.surface,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.4),
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          textStyle: GoogleFonts.nunito(
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.surface,
                ),
              )
            : Text(label),
      ),
    );
  }
}

/// Карточка формы на экранах входа/регистрации.
class AuthFormCard extends StatelessWidget {
  /// Создаёт белую карточку с тенью вокруг [child].
  const AuthFormCard({required this.child, super.key});

  /// Содержимое карточки.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        child: child,
      ),
    );
  }
}
