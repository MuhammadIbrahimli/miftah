import 'package:flutter/material.dart';

import '../../features/profiles/domain/child_presentation_mode.dart';

/// Плотность и поведение chrome для [ChildPresentationMode].
///
/// Не задаёт цвета — только размеры, bounce и то, что показывать.
class PresentationDensity {
  const PresentationDensity._({
    required this.buttonDepth,
    required this.islandPressScale,
    required this.quizOptionFontSize,
    required this.quizOptionVerticalPadding,
    required this.quizQuestionFontSize,
    required this.quizCorrectBounce,
    required this.showQuizAuxiliaryText,
    required this.autoSpeakQuestion,
  });

  /// Junior: крупнее контролы, заметный bounce, audio-first в квизе.
  static const junior = PresentationDensity._(
    buttonDepth: 5,
    islandPressScale: 0.94,
    quizOptionFontSize: 20,
    quizOptionVerticalPadding: 22,
    quizQuestionFontSize: 26,
    quizCorrectBounce: 1.06,
    showQuizAuxiliaryText: false,
    autoSpeakQuestion: true,
  );

  /// Older: спокойнее нажатия, чуть меньше варианты, больше подписей.
  static const older = PresentationDensity._(
    buttonDepth: 3,
    islandPressScale: 0.98,
    quizOptionFontSize: 17,
    quizOptionVerticalPadding: 18,
    quizQuestionFontSize: 22,
    quizCorrectBounce: 1.02,
    showQuizAuxiliaryText: true,
    autoSpeakQuestion: false,
  );

  /// Плотность для [mode].
  static PresentationDensity of(ChildPresentationMode mode) {
    return mode.isJunior ? junior : older;
  }

  /// Глубина 3D-подошвы [KidsButton].
  final double buttonDepth;

  /// Конечный scale острова при нажатии (меньше — сильнее bounce).
  final double islandPressScale;

  /// Размер шрифта варианта ответа в квизе.
  final double quizOptionFontSize;

  /// Вертикальный padding карточки варианта.
  final double quizOptionVerticalPadding;

  /// Размер шрифта текста вопроса.
  final double quizQuestionFontSize;

  /// Пик scale при верном ответе.
  final double quizCorrectBounce;

  /// Показывать чип «Вопрос N» и длинные подписи квиза.
  final bool showQuizAuxiliaryText;

  /// Автоозвучка вопроса при открытии (junior).
  final bool autoSpeakQuestion;
}

/// Проброс режима подачи вниз по дереву (карта, кнопки, квиз).
class PresentationScope extends InheritedWidget {
  /// Оборачивает детский chrome режимом [mode].
  const PresentationScope({
    required this.mode,
    required super.child,
    super.key,
  });

  /// Текущий режим профиля.
  final ChildPresentationMode mode;

  /// Плотность, выведенная из [mode].
  PresentationDensity get density => PresentationDensity.of(mode);

  /// Ближайший scope или `null` вне детской сессии.
  static PresentationScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<PresentationScope>();
  }

  /// Режим из scope или [ChildPresentationMode.junior] (аудитория 6–9).
  static ChildPresentationMode modeOf(BuildContext context) {
    return maybeOf(context)?.mode ?? ChildPresentationMode.junior;
  }

  /// Плотность из scope или junior-дефолт.
  static PresentationDensity densityOf(BuildContext context) {
    return maybeOf(context)?.density ?? PresentationDensity.junior;
  }

  @override
  bool updateShouldNotify(PresentationScope oldWidget) =>
      mode != oldWidget.mode;
}
