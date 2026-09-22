import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:whisper_cpp_flutter_plus/whisper_cpp_flutter_plus.dart';

import 'whisper_audio_context.dart';

const _kLoad = 'load';
const _kTranscribe = 'transcribe';
const _kShutdown = 'shutdown';

/// Долгоживущий изолят с одним [WhisperEngine]: модель грузится один раз.
class WhisperIsolateHost {
  WhisperIsolateHost._();

  /// Единственный хост на процесс: не пересоздаётся при уходе с экрана записи.
  static final WhisperIsolateHost instance = WhisperIsolateHost._();

  Isolate? _isolate;
  SendPort? _commands;
  ReceivePort? _responses;
  StreamSubscription<dynamic>? _subscription;
  Future<void>? _starting;
  int _nextId = 0;
  final Map<int, Completer<Map<String, Object?>>> _pending =
      <int, Completer<Map<String, Object?>>>{};

  /// Грузит модель заранее, если её ещё нет в памяти изолята.
  Future<void> ensureLoaded(String modelPath) async {
    final reply = await _send(<String, Object?>{
      'cmd': _kLoad,
      'modelPath': modelPath,
    });
    _logLoadMs(reply['loadMs'] as int? ?? 0, fromWarmup: true);
  }

  /// Распознаёт WAV на фоновом изоляте, не перезагружая модель.
  Future<String> transcribe({
    required String audioPath,
    required String modelPath,
  }) async {
    final reply = await _send(<String, Object?>{
      'cmd': _kTranscribe,
      'audioPath': audioPath,
      'modelPath': modelPath,
    });
    _logLoadMs(reply['loadMs'] as int? ?? 0, fromWarmup: false);
    final transcribeMs = reply['transcribeMs'] as int? ?? 0;
    final audioContext = reply['audioContext'] as int? ?? 0;
    final durationMs = reply['durationMs'] as int? ?? 0;
    debugPrint(
      'Whisper: (b) transcribe = $transcribeMs ms '
      '(audioContext=$audioContext, wav=${durationMs}ms)',
    );
    return reply['text'] as String? ?? '';
  }

  /// Выгружает модель и останавливает изолят. Не вызывать при уходе с экрана.
  Future<void> shutdown() async {
    final commands = _commands;
    if (commands == null) {
      _reset();
      return;
    }
    try {
      await _send(const <String, Object?>{
        'cmd': _kShutdown,
      }).timeout(const Duration(seconds: 3));
    } on Object {
      _isolate?.kill(priority: Isolate.immediate);
    }
    _reset();
  }

  Future<Map<String, Object?>> _send(Map<String, Object?> payload) async {
    await _ensureStarted();
    final commands = _commands;
    if (commands == null) {
      throw StateError('Whisper isolate is not running');
    }
    final id = ++_nextId;
    final completer = Completer<Map<String, Object?>>();
    _pending[id] = completer;
    commands.send(<String, Object?>{...payload, 'id': id});
    return completer.future;
  }

  Future<void> _ensureStarted() async {
    if (_commands != null) {
      return;
    }
    if (_starting != null) {
      await _starting;
      return;
    }
    final starting = _start();
    _starting = starting;
    try {
      await starting;
    } finally {
      if (identical(_starting, starting)) {
        _starting = null;
      }
    }
  }

  Future<void> _start() async {
    final responses = ReceivePort();
    _responses = responses;
    final ready = Completer<SendPort>();
    _subscription = responses.listen((Object? message) {
      if (message is SendPort) {
        if (!ready.isCompleted) {
          ready.complete(message);
        }
        return;
      }
      if (message is List) {
        _failAll(StateError(message.join('\n')));
        _reset();
        return;
      }
      if (message is Map) {
        final id = message['id'] as int?;
        if (id == null) {
          return;
        }
        final completer = _pending.remove(id);
        if (completer == null || completer.isCompleted) {
          return;
        }
        if (message['ok'] == true) {
          completer.complete(Map<String, Object?>.from(message));
        } else {
          completer.completeError(
            StateError(message['error'] as String? ?? 'Whisper isolate error'),
          );
        }
      }
    });
    try {
      _isolate = await Isolate.spawn(
        whisperIsolateEntry,
        responses.sendPort,
        debugName: 'whisper-cpp',
        errorsAreFatal: false,
        onError: responses.sendPort,
      );
      _commands = await ready.future;
    } on Object {
      _reset();
      rethrow;
    }
  }

  void _failAll(Object error) {
    final pending = List<Completer<Map<String, Object?>>>.from(_pending.values);
    _pending.clear();
    for (final completer in pending) {
      if (!completer.isCompleted) {
        completer.completeError(error);
      }
    }
  }

  void _reset() {
    _failAll(StateError('Whisper isolate stopped'));
    _subscription?.cancel();
    _subscription = null;
    _responses?.close();
    _responses = null;
    _commands = null;
    _isolate = null;
  }

  void _logLoadMs(int loadMs, {required bool fromWarmup}) {
    if (loadMs > 0) {
      debugPrint(
        'Whisper: (a) model load = $loadMs ms'
        '${fromWarmup ? ' (warmup)' : ''}',
      );
      return;
    }
    if (!fromWarmup) {
      debugPrint('Whisper: (a) model load = already loaded (0 ms this call)');
    }
  }
}

/// Точка входа фонового изолята. Не вызывать с UI-изолята.
@pragma('vm:entry-point')
void whisperIsolateEntry(SendPort mainSendPort) {
  final commands = ReceivePort();
  mainSendPort.send(commands.sendPort);

  final state = _WhisperIsolateState();
  var chain = Future<void>.value();

  commands.listen((Object? raw) {
    chain = chain.then((_) async {
      if (raw is! Map) {
        return;
      }
      final message = Map<String, Object?>.from(raw);
      final id = message['id'] as int? ?? 0;
      final cmd = message['cmd'] as String? ?? '';
      try {
        switch (cmd) {
          case _kLoad:
            final loadMs = await state.ensureLoaded(
              message['modelPath'] as String,
            );
            mainSendPort.send(<String, Object?>{
              'id': id,
              'ok': true,
              'loadMs': loadMs,
            });
          case _kTranscribe:
            final result = await state.transcribe(
              modelPath: message['modelPath'] as String,
              audioPath: message['audioPath'] as String,
            );
            mainSendPort.send(<String, Object?>{
              'id': id,
              'ok': true,
              ...result,
            });
          case _kShutdown:
            state.disposeEngine();
            mainSendPort.send(<String, Object?>{'id': id, 'ok': true});
            commands.close();
            Isolate.exit();
          default:
            throw StateError('Unknown whisper command: $cmd');
        }
      } on Object catch (error, stackTrace) {
        mainSendPort.send(<String, Object?>{
          'id': id,
          'ok': false,
          'error': '$error\n$stackTrace',
        });
      }
    });
  });
}

class _WhisperIsolateState {
  WhisperEngine? engine;
  String? loadedModelPath;

  Future<int> ensureLoaded(String modelPath) async {
    if (engine != null && loadedModelPath == modelPath) {
      return 0;
    }
    engine?.dispose();
    engine = null;
    loadedModelPath = null;
    final loadWatch = Stopwatch()..start();
    engine = await WhisperEngine.load(modelPath);
    loadWatch.stop();
    loadedModelPath = modelPath;
    return loadWatch.elapsedMilliseconds;
  }

  Future<Map<String, Object?>> transcribe({
    required String modelPath,
    required String audioPath,
  }) async {
    final loadMs = await ensureLoaded(modelPath);
    final current = engine;
    if (current == null) {
      throw StateError('Whisper engine was not loaded');
    }

    final samples = await WhisperAudio.readWav(File(audioPath));
    final audioContext = whisperAudioContextForPcm16k(samples.length);
    final durationMs = samples.length * 1000 ~/ kWhisperSampleRate;

    final transcribeWatch = Stopwatch()..start();
    final task = current.transcribe(
      samples,
      options: TranscribeOptions(
        language: 'ar',
        strategy: WhisperSamplingStrategy.greedy,
        greedyBestOf: 1,
        beamSize: 1,
        threads: 4,
        noContext: true,
        singleSegment: true,
        tokenTimestamps: false,
        noTimestamps: true,
        suppressBlank: true,
        suppressNonSpeechTokens: true,
        audioContext: audioContext,
        maxTokensPerSegment: kWhisperMaxTokensPerSegment,
      ),
    );
    final result = await task.result;
    transcribeWatch.stop();

    return <String, Object?>{
      'text': result.text,
      'loadMs': loadMs,
      'transcribeMs': transcribeWatch.elapsedMilliseconds,
      'audioContext': audioContext,
      'durationMs': durationMs,
    };
  }

  void disposeEngine() {
    engine?.dispose();
    engine = null;
    loadedModelPath = null;
  }
}
