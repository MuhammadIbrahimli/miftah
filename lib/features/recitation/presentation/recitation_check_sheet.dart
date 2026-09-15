import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/feedback/ui_feedback.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../theme/kids_ui.dart';
import '../data/on_device_whisper_service.dart';
import '../data/recitation_audio_recorder.dart';
import '../data/recitation_providers.dart';
import '../data/recitation_repository.dart';
import '../domain/models/recitation_check_result.dart';
import '../domain/recitation_exceptions.dart';
import 'model_download_sheet.dart';
import 'widgets/recitation_highlighted_text.dart';
import 'widgets/recitation_result_banner.dart';

/// Открывает проверку чтения аята: модель → запись → Whisper → API.
Future<void> showRecitationCheckSheet(
  BuildContext context, {
  required WidgetRef ref,
  required String ayahId,
  required int ayahNumber,
}) async {
  if (kIsWeb) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Проверка чтения работает на телефоне, не в браузере'),
      ),
    );
    return;
  }

  final ready = await ensureQuranModelDownloaded(context, ref);
  if (!ready || !context.mounted) {
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) =>
        RecitationCheckSheet(ayahId: ayahId, ayahNumber: ayahNumber),
  );
}

enum _RecitationPhase { ready, recording, working, result, error }

/// Лист записи аята, локального распознавания и подсвеченного результата.
class RecitationCheckSheet extends ConsumerStatefulWidget {
  /// Создаёт лист проверки чтения для аята [ayahId].
  const RecitationCheckSheet({
    required this.ayahId,
    required this.ayahNumber,
    super.key,
  });

  /// Идентификатор аята (`SUR-001-1`).
  final String ayahId;

  /// Номер аята для заголовка.
  final int ayahNumber;

  @override
  ConsumerState<RecitationCheckSheet> createState() =>
      _RecitationCheckSheetState();
}

class _RecitationCheckSheetState extends ConsumerState<RecitationCheckSheet> {
  _RecitationPhase _phase = _RecitationPhase.ready;
  String? _error;
  RecitationCheckResult? _result;
  bool _started = false;

  RecitationAudioRecorder get _recorder =>
      ref.read(recitationAudioRecorderProvider);

  OnDeviceWhisperService get _whisper =>
      ref.read(onDeviceWhisperServiceProvider);

  RecitationRepository get _repository =>
      ref.read(recitationRepositoryProvider);

  @override
  void dispose() {
    if (_started) {
      _recorder.cancel();
    }
    super.dispose();
  }

  Future<void> _toggleRecord() async {
    ref.read(uiFeedbackProvider).buttonTap();
    if (_phase == _RecitationPhase.recording) {
      await _finishRecording();
      return;
    }
    setState(() {
      _phase = _RecitationPhase.ready;
      _error = null;
      _result = null;
    });
    try {
      await _recorder.start();
      if (!mounted) {
        return;
      }
      setState(() {
        _started = true;
        _phase = _RecitationPhase.recording;
      });
    } on RecitationException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _phase = _RecitationPhase.error;
        _error = error.userMessage;
      });
    }
  }

  Future<void> _finishRecording() async {
    setState(() => _phase = _RecitationPhase.working);
    try {
      final path = await _recorder.stop();
      _started = false;
      if (path == null || path.isEmpty) {
        throw const RecitationException(RecitationFailureKind.emptyTranscript);
      }
      final transcript = await _whisper.transcribeFile(path);
      final result = await _repository.check(
        ayahId: widget.ayahId,
        transcribedText: transcript,
      );
      if (!mounted) {
        return;
      }
      if (result.overallCorrect) {
        unawaited(
          ref.read(uiFeedbackProvider).quizAnswerSelected(isCorrect: true),
        );
      }
      setState(() {
        _result = result;
        _phase = _RecitationPhase.result;
      });
    } on RecitationException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _phase = _RecitationPhase.error;
        _error = error.userMessage;
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _phase = _RecitationPhase.error;
        _error = const RecitationException(
          RecitationFailureKind.api,
        ).userMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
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
            const SizedBox(height: AppSpacing.m),
            Text(
              'Проверка чтения · аят ${widget.ayahNumber}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Literata',
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _hintText(),
              textAlign: TextAlign.center,
              style: kidsUiTextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            if (_phase == _RecitationPhase.working)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_phase == _RecitationPhase.result && _result != null) ...[
              RecitationResultBanner(result: _result!),
              if (_result!.words.isNotEmpty) ...[
                const SizedBox(height: 12),
                RecitationHighlightedText(words: _result!.words),
              ],
              const SizedBox(height: AppSpacing.m),
            ],
            if (_phase == _RecitationPhase.error && _error != null) ...[
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: kidsUiTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.error,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.m),
            ],
            if (_phase != _RecitationPhase.working)
              KidsButton(
                label: _primaryLabel(),
                icon: _phase == _RecitationPhase.recording
                    ? Icons.stop_rounded
                    : Icons.mic_rounded,
                onPressed: _toggleRecord,
                color: _phase == _RecitationPhase.recording
                    ? AppColors.error
                    : null,
              ),
            const SizedBox(height: 10),
            KidsButton.soft(
              label: 'Закрыть',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  String _hintText() {
    switch (_phase) {
      case _RecitationPhase.ready:
        return 'Нажми микрофон и прочитай аят вслух';
      case _RecitationPhase.recording:
        return 'Читай аят. Когда закончишь — нажми «Стоп»';
      case _RecitationPhase.working:
        return 'Слушаем запись и сверяем слова…';
      case _RecitationPhase.result:
        return 'Посмотри, какие слова получились. Можно прочитать ещё раз';
      case _RecitationPhase.error:
        return 'Можно попробовать ещё раз';
    }
  }

  String _primaryLabel() {
    switch (_phase) {
      case _RecitationPhase.recording:
        return 'Стоп';
      case _RecitationPhase.result:
      case _RecitationPhase.error:
        return 'Прочитать ещё раз';
      case _RecitationPhase.ready:
      case _RecitationPhase.working:
        return 'Начать чтение';
    }
  }
}
