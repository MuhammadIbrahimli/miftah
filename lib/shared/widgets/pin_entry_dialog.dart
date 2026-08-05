import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';

/// Ряд из 4 отдельных полей для ввода PIN-кода.
class PinDigitsInput extends StatefulWidget {
  /// Создаёт PIN-инпут из четырёх цифр.
  const PinDigitsInput({
    this.onCompleted,
    this.onChanged,
    this.enabled = true,
    this.autofocus = true,
    this.hasError = false,
    super.key,
  });

  /// Вызывается, когда введены все 4 цифры.
  final ValueChanged<String>? onCompleted;

  /// Вызывается при любом изменении значения.
  final ValueChanged<String>? onChanged;

  /// Можно ли вводить.
  final bool enabled;

  /// Автофокус на первое поле.
  final bool autofocus;

  /// Подсветка ошибки (красная рамка).
  final bool hasError;

  @override
  State<PinDigitsInput> createState() => PinDigitsInputState();
}

/// Состояние [PinDigitsInput] с доступом к значению и очистке.
class PinDigitsInputState extends State<PinDigitsInput> {
  final List<TextEditingController> _controllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  /// Текущий введённый PIN (0–4 цифры).
  String get pin => _controllers.map((c) => c.text).join();

  /// Очищает все поля и возвращает фокус на первое.
  void clear({bool notify = true}) {
    for (final controller in _controllers) {
      controller.clear();
    }
    if (_focusNodes.isNotEmpty) {
      _focusNodes.first.requestFocus();
    }
    if (notify) {
      widget.onChanged?.call('');
    }
  }

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < 4; i++) {
      final index = i;
      _focusNodes[index].onKeyEvent = (node, event) =>
          _onKeyEvent(index, event);
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _onDigitChanged(int index, String value) {
    if (value.length > 1) {
      // Вставка / автозаполнение: разложить по полям.
      final digits = value.replaceAll(RegExp(r'\D'), '');
      for (var i = 0; i < 4; i++) {
        _controllers[i].text = i < digits.length ? digits[i] : '';
      }
      final focusIndex = digits.length.clamp(0, 3);
      _focusNodes[focusIndex].requestFocus();
      final pin = this.pin;
      widget.onChanged?.call(pin);
      if (pin.length == 4) {
        widget.onCompleted?.call(pin);
      }
      return;
    }

    if (value.isNotEmpty && index < 3) {
      _focusNodes[index + 1].requestFocus();
    }

    final pin = this.pin;
    widget.onChanged?.call(pin);
    if (pin.length == 4) {
      widget.onCompleted?.call(pin);
    }
  }

  KeyEventResult _onKeyEvent(int index, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _controllers[index - 1].clear();
      _focusNodes[index - 1].requestFocus();
      widget.onChanged?.call(pin);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.hasError
        ? AppColors.error
        : AppColors.border;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 4; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          SizedBox(
            width: 52,
            height: 60,
            child: TextField(
              controller: _controllers[i],
              focusNode: _focusNodes[i],
              enabled: widget.enabled,
              autofocus: widget.autofocus && i == 0,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              style: GoogleFonts.nunito(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: AppColors.inputFill,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  borderSide: BorderSide(color: borderColor, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  borderSide: BorderSide(color: borderColor, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  borderSide: BorderSide(
                    color: widget.hasError
                        ? AppColors.error
                        : AppColors.primary,
                    width: 2,
                  ),
                ),
              ),
              onChanged: (value) => _onDigitChanged(i, value),
            ),
          ),
        ],
      ],
    );
  }
}

/// Диалог ввода 4-значного PIN-кода.
class PinEntryDialog extends StatefulWidget {
  /// Создаёт диалог с опциональным [title], подтверждением и проверкой.
  const PinEntryDialog({
    this.title = 'Введите PIN-код',
    this.requireConfirmation = false,
    this.onVerify,
    super.key,
  });

  /// Заголовок диалога.
  final String title;

  /// Если `true`, запрашивает повторный ввод PIN для установки.
  final bool requireConfirmation;

  /// Асинхронная проверка PIN. При `false` — shake и повторный ввод.
  final Future<bool> Function(String pin)? onVerify;

  /// Показывает диалог и возвращает введённый PIN или `null` при отмене.
  static Future<String?> show(
    BuildContext context, {
    String title = 'Введите PIN-код',
    bool requireConfirmation = false,
    Future<bool> Function(String pin)? onVerify,
  }) {
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => PinEntryDialog(
        title: title,
        requireConfirmation: requireConfirmation,
        onVerify: onVerify,
      ),
    );
  }

  @override
  State<PinEntryDialog> createState() => _PinEntryDialogState();
}

class _PinEntryDialogState extends State<PinEntryDialog>
    with SingleTickerProviderStateMixin {
  final _pinKey = GlobalKey<PinDigitsInputState>();
  final _confirmKey = GlobalKey<PinDigitsInputState>();
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  String _pin = '';
  String _confirmPin = '';
  String? _errorText;
  bool _isVerifying = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: -8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8, end: 8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8, end: -4), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -4, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _shakeAndReset() async {
    setState(() => _hasError = true);
    await _shakeController.forward(from: 0);
    _pinKey.currentState?.clear(notify: false);
    _confirmKey.currentState?.clear(notify: false);
    setState(() {
      _pin = '';
      _confirmPin = '';
      _hasError = false;
    });
  }

  Future<void> _submit() async {
    if (_isVerifying) {
      return;
    }

    final pin = _pinKey.currentState?.pin ?? _pin;
    final confirmPin = _confirmKey.currentState?.pin ?? _confirmPin;

    final pinError = validateParentPin(pin);
    if (pinError != null) {
      setState(() => _errorText = pinError);
      await _shakeAndReset();
      return;
    }

    if (widget.requireConfirmation) {
      if (confirmPin != pin) {
        setState(() => _errorText = 'PIN-коды не совпадают');
        await _shakeAndReset();
        return;
      }
    }

    final verify = widget.onVerify;
    if (verify != null) {
      setState(() {
        _isVerifying = true;
        _errorText = null;
      });
      try {
        final ok = await verify(pin);
        if (!mounted) {
          return;
        }
        if (!ok) {
          setState(() {
            _errorText = 'Неверный PIN-код';
            _isVerifying = false;
          });
          await _shakeAndReset();
          return;
        }
      } catch (_) {
        if (!mounted) {
          return;
        }
        setState(() {
          _errorText = 'Не удалось проверить PIN';
          _isVerifying = false;
        });
        await _shakeAndReset();
        return;
      }
    }

    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(pin);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryLight,
              ),
              child: const Icon(
                Icons.lock_rounded,
                color: AppColors.primary,
                size: 26,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: GoogleFonts.literata(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.requireConfirmation
                  ? 'Придумайте код для кабинета родителей'
                  : 'Только для взрослых',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            AnimatedBuilder(
              animation: _shakeAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(_shakeAnimation.value, 0),
                  child: child,
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.requireConfirmation ? 'Новый PIN-код' : 'PIN-код',
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s),
                  PinDigitsInput(
                    key: _pinKey,
                    enabled: !_isVerifying,
                    hasError: _hasError,
                    onChanged: (value) {
                      setState(() {
                        _pin = value;
                        _errorText = null;
                      });
                    },
                    onCompleted: (_) {
                      if (!widget.requireConfirmation) {
                        _submit();
                      }
                    },
                  ),
                  if (widget.requireConfirmation) ...[
                    const SizedBox(height: AppSpacing.m),
                    Text(
                      'Повторите PIN-код',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s),
                    PinDigitsInput(
                      key: _confirmKey,
                      enabled: !_isVerifying,
                      autofocus: false,
                      hasError: _hasError,
                      onChanged: (value) {
                        setState(() {
                          _confirmPin = value;
                          _errorText = null;
                        });
                      },
                      onCompleted: (_) => _submit(),
                    ),
                  ],
                  if (_errorText != null) ...[
                    const SizedBox(height: AppSpacing.s),
                    Text(
                      _errorText!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),
            _PinDialogButton(
              label: widget.requireConfirmation ? 'Сохранить' : 'Продолжить',
              onPressed: _isVerifying ? null : _submit,
              isLoading: _isVerifying,
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: _isVerifying
                  ? null
                  : () => Navigator.of(context).pop(),
              child: Text(
                'Отмена',
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinDialogButton extends StatelessWidget {
  const _PinDialogButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.button),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: onPressed == null && !isLoading
              ? AppColors.primary.withValues(alpha: 0.45)
              : AppColors.primary,
          borderRadius: BorderRadius.circular(AppRadius.button),
          child: InkWell(
            onTap: isLoading ? null : onPressed,
            borderRadius: BorderRadius.circular(AppRadius.button),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.surface,
                      ),
                    )
                  : Text(
                      label,
                      style: GoogleFonts.nunito(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.surface,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Проверяет, что строка — ровно 4 цифры (для форм регистрации).
String? validateParentPin(String? value) {
  if (value == null || value.length != 4) {
    return 'Введите 4 цифры';
  }
  if (!RegExp(r'^\d{4}$').hasMatch(value)) {
    return 'Только цифры';
  }
  return null;
}
