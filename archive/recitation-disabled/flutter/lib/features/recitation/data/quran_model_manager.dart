import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/connectivity.dart';
import '../../../core/network/error_message_mapper.dart';
import '../domain/models/speech_model_download.dart';
import '../domain/recitation_exceptions.dart';

/// Скачивает файл модели по URL с прогрессом.
typedef QuranModelFileDownloader =
    Future<void> Function({
      required String url,
      required String savePath,
      required void Function(int received, int total) onProgress,
      CancelToken? cancelToken,
    });

/// Менеджер локального файла `areaz/whisper-small-for-quran`.
///
/// Хранит ggml/bin (или onnx) во [getApplicationDocumentsDirectory]
/// и качает его по `GET /models/quran-whisper/download-url`.
class QuranModelManager {
  /// Создаёт менеджер.
  ///
  /// [documentsDirectory], [downloader] и [minModelBytes] нужны тестам.
  QuranModelManager({
    required this.apiClient,
    this.connectivity,
    Future<Directory> Function()? documentsDirectory,
    QuranModelFileDownloader? downloader,
    this.minModelBytes = 1024 * 1024,
  }) : _documentsDirectory =
           documentsDirectory ?? getApplicationDocumentsDirectory,
       _downloader = downloader ?? _defaultDownloader();

  /// Идентификатор модели на Hugging Face / в config бэкенда.
  static const String modelId = 'areaz/whisper-small-for-quran';

  /// Каталог внутри documents: `{docs}/models/quran-whisper/`.
  static const String storageFolder = 'models/quran-whisper';

  static const String _metaFileName = 'model.json';
  static const String _downloadUrlPath = '/models/quran-whisper/download-url';

  /// HTTP-клиент для получения signed URL.
  final ApiClient apiClient;

  /// Проверка сети перед скачиванием (`null` — не проверяем заранее).
  final ConnectivityService? connectivity;

  /// Минимальный размер готового файла (отсекает оборванные закачки).
  final int minModelBytes;

  final Future<Directory> Function() _documentsDirectory;
  final QuranModelFileDownloader _downloader;
  final ValueNotifier<int> _progress = ValueNotifier<int>(0);

  Future<void>? _inFlight;
  CancelToken? _activeToken;

  /// Идёт фоновая загрузка (лист можно закрыть и открыть снова).
  bool get isDownloading => _inFlight != null;

  /// Прогресс текущей или последней загрузки, 0–100.
  int get downloadPercent => _progress.value;

  /// Списокener прогресса для UI, переживает закрытие bottom sheet.
  ValueListenable<int> get downloadProgress => _progress;

  /// Останавливает текущую загрузку (кнопка «Отменить»).
  void cancelDownload() {
    _activeToken?.cancel('user');
  }

  /// `true`, если файл модели лежит локально и не пустой.
  Future<bool> isModelDownloaded() async {
    if (kIsWeb) {
      return false;
    }
    try {
      final file = await _resolvedModelFile();
      if (file == null || !await file.exists()) {
        return false;
      }
      return await file.length() >= minModelBytes;
    } on Object {
      return false;
    }
  }

  /// Абсолютный путь к скачанному файлу.
  ///
  /// Бросает [RecitationException.notDownloaded], если файла нет.
  Future<String> localModelPath() async {
    final file = await _resolvedModelFile();
    if (file == null || !await file.exists()) {
      throw const RecitationException(RecitationFailureKind.notDownloaded);
    }
    if (await file.length() < minModelBytes) {
      throw const RecitationException(RecitationFailureKind.notDownloaded);
    }
    return file.path;
  }

  /// Скачивает модель с прогрессом 0–100% и сохраняет локально.
  ///
  /// Повторный вызов во время загрузки присоединяется к уже идущей,
  /// а не стартует вторую.
  Future<void> downloadModel({
    void Function(int percent)? onProgress,
    CancelToken? cancelToken,
  }) async {
    if (kIsWeb) {
      throw const RecitationException(
        RecitationFailureKind.inference,
        'Проверка чтения недоступна в браузере',
      );
    }

    if (_inFlight != null) {
      await _awaitInFlight(onProgress);
      return;
    }

    if (connectivity != null && !await connectivity!.isOnline) {
      throw const RecitationException(RecitationFailureKind.network);
    }

    if (_inFlight != null) {
      await _awaitInFlight(onProgress);
      return;
    }

    final token = cancelToken ?? CancelToken();
    _activeToken = token;
    _setProgress(0);
    onProgress?.call(0);

    final future = _runDownload(token);
    _inFlight = future;
    try {
      await _awaitInFlight(onProgress);
    } finally {
      if (identical(_inFlight, future)) {
        _inFlight = null;
        _activeToken = null;
      }
    }
  }

  Future<void> _awaitInFlight(void Function(int percent)? onProgress) async {
    final inFlight = _inFlight;
    if (inFlight == null) {
      return;
    }
    void listener() => onProgress?.call(_progress.value);
    if (onProgress != null) {
      _progress.addListener(listener);
      onProgress(_progress.value);
    }
    try {
      await inFlight;
    } finally {
      if (onProgress != null) {
        _progress.removeListener(listener);
      }
    }
  }

  void _setProgress(int percent) {
    if (_progress.value != percent) {
      _progress.value = percent;
    }
  }

  Future<void> _runDownload(CancelToken cancelToken) async {
    final meta = await _fetchDownloadMeta();
    final dir = await _modelDirectory();
    await dir.create(recursive: true);

    final filename = _safeFilename(meta.filename);
    final target = File('${dir.path}/$filename');
    final part = File('${target.path}.part');

    if (await part.exists()) {
      await part.delete();
    }

    try {
      await _downloader(
        url: meta.url,
        savePath: part.path,
        cancelToken: cancelToken,
        onProgress: (received, total) {
          if (cancelToken.isCancelled) {
            return;
          }
          if (total > 0) {
            _setProgress(((received / total) * 100).floor().clamp(0, 99));
          }
        },
      );
    } on Object catch (error) {
      await _deleteQuietly(part);
      throw _mapDownloadError(error);
    }

    if (cancelToken.isCancelled) {
      await _deleteQuietly(part);
      throw const RecitationException(RecitationFailureKind.cancelled);
    }

    if (!await part.exists() || await part.length() < minModelBytes) {
      await _deleteQuietly(part);
      throw const RecitationException(
        RecitationFailureKind.network,
        'Файл модели скачан не полностью',
      );
    }

    if (meta.sha256 != null) {
      final digest = await sha256.bind(part.openRead()).first;
      if (digest.toString().toLowerCase() != meta.sha256!.toLowerCase()) {
        await _deleteQuietly(part);
        throw const RecitationException(
          RecitationFailureKind.network,
          'Контрольная сумма модели не совпала',
        );
      }
    }

    if (await target.exists()) {
      await target.delete();
    }
    await part.rename(target.path);
    await _writeMeta(
      dir,
      filename: filename,
      version: meta.version,
      sha256: meta.sha256,
    );
    _setProgress(100);
  }

  Future<SpeechModelDownload> _fetchDownloadMeta() async {
    try {
      final response = await apiClient.get<Map<String, dynamic>>(
        _downloadUrlPath,
      );
      final root = _asJsonMap(response.data);
      return SpeechModelDownload.fromJson(_asJsonMap(root['data']));
    } on RecitationException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDownloadError(error);
    } on Object catch (error) {
      throw _mapDownloadError(error);
    }
  }

  Future<Directory> _modelDirectory() async {
    final docs = await _documentsDirectory();
    return Directory('${docs.path}/$storageFolder');
  }

  Future<File?> _resolvedModelFile() async {
    final dir = await _modelDirectory();
    if (!await dir.exists()) {
      return null;
    }

    final meta = await _readMeta(dir);
    if (meta != null) {
      final named = File('${dir.path}/${meta.filename}');
      if (await named.exists()) {
        return named;
      }
    }

    await for (final entity in dir.list()) {
      if (entity is! File) {
        continue;
      }
      final name = entity.uri.pathSegments.last.toLowerCase();
      if (name.endsWith('.part') || name == _metaFileName) {
        continue;
      }
      if (name.endsWith('.bin') ||
          name.endsWith('.ggml') ||
          name.endsWith('.onnx')) {
        return entity;
      }
    }
    return null;
  }

  Future<_StoredMeta?> _readMeta(Directory dir) async {
    final file = File('${dir.path}/$_metaFileName');
    if (!await file.exists()) {
      return null;
    }
    try {
      final json = jsonDecode(await file.readAsString());
      if (json is! Map) {
        return null;
      }
      final filename = json['filename'] as String?;
      if (filename == null || filename.isEmpty) {
        return null;
      }
      return _StoredMeta(
        filename: filename,
        version: json['version'] as String? ?? modelId,
        sha256: json['sha256'] as String?,
      );
    } on Object {
      return null;
    }
  }

  Future<void> _writeMeta(
    Directory dir, {
    required String filename,
    required String version,
    String? sha256,
  }) async {
    final file = File('${dir.path}/$_metaFileName');
    await file.writeAsString(
      jsonEncode({
        'filename': filename,
        'version': version,
        'sha256': sha256,
        'model_id': modelId,
      }),
    );
  }

  RecitationException _mapDownloadError(Object error) {
    if (RecitationException.isCancelled(error)) {
      return const RecitationException(RecitationFailureKind.cancelled);
    }
    if (RecitationException.isDiskFull(error)) {
      return const RecitationException(RecitationFailureKind.diskFull);
    }
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.connectionError:
          return const RecitationException(RecitationFailureKind.network);
        case DioExceptionType.cancel:
          return const RecitationException(RecitationFailureKind.cancelled);
        case DioExceptionType.badResponse:
          if (error.response?.statusCode == 403) {
            return const RecitationException(
              RecitationFailureKind.api,
              'Проверка чтения доступна с подпиской',
            );
          }
          return RecitationException(
            RecitationFailureKind.api,
            ErrorMessageMapper.map(error),
          );
        case DioExceptionType.badCertificate:
        case DioExceptionType.transformTimeout:
        case DioExceptionType.unknown:
          if (error.response == null) {
            return const RecitationException(RecitationFailureKind.network);
          }
          return RecitationException(
            RecitationFailureKind.api,
            ErrorMessageMapper.map(error),
          );
      }
    }
    if (error is SocketException) {
      return const RecitationException(RecitationFailureKind.network);
    }
    return RecitationException(
      RecitationFailureKind.api,
      ErrorMessageMapper.map(error),
    );
  }

  static String _safeFilename(String raw) {
    final name = raw.split(RegExp(r'[\\/]')).last.trim();
    if (name.isEmpty || name == '.' || name == '..') {
      return 'whisper-small-for-quran.bin';
    }
    return name;
  }

  static Future<void> _deleteQuietly(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } on Object {
      // Игнорируем сбой уборки временного файла.
    }
  }

  static Map<String, dynamic> _asJsonMap(Object? data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw const RecitationException(RecitationFailureKind.api);
  }

  static QuranModelFileDownloader _defaultDownloader() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(minutes: 30),
        followRedirects: true,
        headers: const {'Accept': '*/*'},
      ),
    );
    return ({
      required String url,
      required String savePath,
      required void Function(int received, int total) onProgress,
      CancelToken? cancelToken,
    }) {
      return dio.download(
        url,
        savePath,
        cancelToken: cancelToken,
        onReceiveProgress: onProgress,
        options: Options(
          responseType: ResponseType.bytes,
          followRedirects: true,
          receiveTimeout: const Duration(minutes: 30),
        ),
      );
    };
  }
}

class _StoredMeta {
  const _StoredMeta({
    required this.filename,
    required this.version,
    this.sha256,
  });

  final String filename;
  final String version;
  final String? sha256;
}
