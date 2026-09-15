import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import '../config/env.dart';

/// Подкаталог в [getApplicationCacheDirectory]:
/// `{cacheDir}/lesson_audio/`.
const String kLessonAudioCacheFolder = 'lesson_audio';

/// Потолок числа файлов. При превышении вытесняется LRU (по lastAccess).
const int kLessonAudioMaxFiles = 80;

/// Потолок объёма кэша: 64 МиБ. Вместе с [kLessonAudioMaxFiles] не даёт
/// копить аудио бесконечно.
const int kLessonAudioMaxBytes = 64 * 1024 * 1024;

/// Скачивает удалённый файл на [destination].
typedef LessonAudioDownload = Future<void> Function(Uri url, File destination);

/// Кэш аудио уроков на диск.
///
/// При cache miss отдаёт сетевой [AudioSource.uri] и качает файл в фоне.
/// При следующем запуске, если файл на месте, играет локально без сети.
/// UI-звуки из assets не проходят через этот кэш.
class LessonAudioCache {
  /// Создаёт кэш.
  ///
  /// [downloader] и [resolveDirectory] нужны тестам; в приложении
  /// используются Dio и [getApplicationCacheDirectory].
  LessonAudioCache({
    LessonAudioDownload? downloader,
    Future<Directory> Function()? resolveDirectory,
    this.maxFiles = kLessonAudioMaxFiles,
    this.maxBytes = kLessonAudioMaxBytes,
  }) : _downloader = downloader ?? _createDefaultDownloader(),
       _resolveDirectory = resolveDirectory ?? _defaultResolveDirectory;

  final LessonAudioDownload _downloader;
  final Future<Directory> Function() _resolveDirectory;

  /// Максимум файлов в кэше (LRU).
  final int maxFiles;

  /// Максимум байт в кэше (LRU).
  final int maxBytes;

  Directory? _dir;
  _CacheIndex? _index;
  final Map<String, Future<void>> _inFlight = {};

  /// Собирает абсолютный URL медиа из относительного пути API.
  ///
  /// Уже абсолютный `http(s)://` возвращается как есть.
  static String resolveUrl(String audioFile) {
    if (audioFile.startsWith('http://') || audioFile.startsWith('https://')) {
      return audioFile;
    }
    final path = audioFile.startsWith('/') ? audioFile.substring(1) : audioFile;
    return '${Env.mediaBaseUrl}/$path';
  }

  /// Источник для [AudioPlayer]: локальный файл при cache hit, иначе URL.
  ///
  /// Клип [startMs]..[endMs] оборачивается в [ClippingAudioSource]
  /// (аяты суры). Скачивание на miss не блокирует воспроизведение.
  Future<AudioSource> sourceFor(
    String audioFile, {
    int startMs = 0,
    int endMs = 0,
  }) async {
    final child = await uriSourceFor(audioFile);
    if (endMs > startMs) {
      return ClippingAudioSource(
        start: Duration(milliseconds: startMs),
        end: Duration(milliseconds: endMs),
        child: child,
      );
    }
    return child;
  }

  /// URI-источник без клипа. На miss запускает фоновое скачивание.
  Future<UriAudioSource> uriSourceFor(String audioFile) async {
    final url = resolveUrl(audioFile);
    final uri = Uri.parse(url);
    final cached = await cachedFile(url);
    if (cached != null) {
      return AudioSource.file(cached.path);
    }
    unawaited(ensureCached(audioFile));
    return AudioSource.uri(uri);
  }

  /// Локальный файл, если он уже в кэше; иначе `null`. Сеть не трогает.
  Future<File?> cachedFile(String url) async {
    if (kIsWeb) {
      return null;
    }
    try {
      final dir = await _directory();
      final index = await _loadIndex(dir);
      final entry = index.byUrl[url];
      if (entry == null) {
        return null;
      }
      final file = File('${dir.path}/${entry.name}');
      if (!await file.exists()) {
        index.byUrl.remove(url);
        await _saveIndex(dir, index);
        return null;
      }
      entry.accessed = DateTime.now().millisecondsSinceEpoch;
      await _saveIndex(dir, index);
      return file;
    } on Object {
      return null;
    }
  }

  /// Скачивает файл, если его ещё нет. Повторный вызов при cache hit
  /// не ходит в сеть.
  Future<void> ensureCached(String audioFile) async {
    if (kIsWeb || audioFile.isEmpty) {
      return;
    }
    final url = resolveUrl(audioFile);
    final existing = await cachedFile(url);
    if (existing != null) {
      return;
    }
    final pending = _inFlight[url];
    if (pending != null) {
      return pending;
    }
    final future = _downloadAndStore(url);
    _inFlight[url] = future;
    try {
      await future;
    } finally {
      _inFlight.remove(url);
    }
  }

  Future<void> _downloadAndStore(String url) async {
    final dir = await _directory();
    final name = _fileNameFor(url);
    final dest = File('${dir.path}/$name');
    final tmp = File('${dest.path}.part');
    try {
      if (await tmp.exists()) {
        await tmp.delete();
      }
      await _downloader(Uri.parse(url), tmp);
      if (!await tmp.exists()) {
        return;
      }
      final bytes = await tmp.length();
      if (bytes <= 0) {
        await tmp.delete();
        return;
      }
      if (await dest.exists()) {
        await dest.delete();
      }
      await tmp.rename(dest.path);
      final index = await _loadIndex(dir);
      index.byUrl[url] = _CacheEntry(
        name: name,
        bytes: bytes,
        accessed: DateTime.now().millisecondsSinceEpoch,
      );
      await _evictIfNeeded(dir, index);
      await _saveIndex(dir, index);
    } on Object {
      if (await tmp.exists()) {
        await tmp.delete();
      }
    }
  }

  Future<void> _evictIfNeeded(Directory dir, _CacheIndex index) async {
    while (index.byUrl.length > maxFiles || index.totalBytes > maxBytes) {
      if (index.byUrl.isEmpty) {
        return;
      }
      MapEntry<String, _CacheEntry>? oldest;
      for (final entry in index.byUrl.entries) {
        if (oldest == null || entry.value.accessed < oldest.value.accessed) {
          oldest = entry;
        }
      }
      if (oldest == null) {
        return;
      }
      index.byUrl.remove(oldest.key);
      final file = File('${dir.path}/${oldest.value.name}');
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  Future<Directory> _directory() async {
    final cached = _dir;
    if (cached != null) {
      return cached;
    }
    final dir = await _resolveDirectory();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _dir = dir;
    return dir;
  }

  Future<_CacheIndex> _loadIndex(Directory dir) async {
    final cached = _index;
    if (cached != null) {
      return cached;
    }
    final file = File('${dir.path}/index.json');
    if (!await file.exists()) {
      return _index = _CacheIndex();
    }
    try {
      final json =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      return _index = _CacheIndex.fromJson(json);
    } on Object {
      return _index = _CacheIndex();
    }
  }

  Future<void> _saveIndex(Directory dir, _CacheIndex index) async {
    _index = index;
    final file = File('${dir.path}/index.json');
    await file.writeAsString(jsonEncode(index.toJson()));
  }

  static Future<Directory> _defaultResolveDirectory() async {
    final root = await getApplicationCacheDirectory();
    return Directory('${root.path}/$kLessonAudioCacheFolder');
  }

  static LessonAudioDownload _createDefaultDownloader() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(minutes: 2),
        headers: const {'Accept': '*/*'},
      ),
    );
    return (url, dest) => dio.download(url.toString(), dest.path);
  }

  static String _fileNameFor(String url) {
    final hash = _fnv1a32(url).toRadixString(16).padLeft(8, '0');
    return '$hash${_extensionOf(url)}';
  }

  static String _extensionOf(String url) {
    final path = Uri.tryParse(url)?.path ?? url;
    final dot = path.lastIndexOf('.');
    if (dot < 0 || dot == path.length - 1) {
      return '.bin';
    }
    final ext = path.substring(dot).toLowerCase();
    if (RegExp(r'^\.[a-z0-9]{2,5}$').hasMatch(ext)) {
      return ext;
    }
    return '.bin';
  }

  static int _fnv1a32(String input) {
    var hash = 0x811c9dc5;
    for (final unit in utf8.encode(input)) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash;
  }
}

class _CacheEntry {
  _CacheEntry({
    required this.name,
    required this.bytes,
    required this.accessed,
  });

  final String name;
  final int bytes;
  int accessed;
}

class _CacheIndex {
  _CacheIndex({Map<String, _CacheEntry>? byUrl})
    : byUrl = byUrl ?? <String, _CacheEntry>{};

  final Map<String, _CacheEntry> byUrl;

  int get totalBytes =>
      byUrl.values.fold<int>(0, (sum, entry) => sum + entry.bytes);

  factory _CacheIndex.fromJson(Map<String, dynamic> json) {
    final raw = json['entries'];
    if (raw is! Map) {
      return _CacheIndex();
    }
    final byUrl = <String, _CacheEntry>{};
    for (final entry in raw.entries) {
      final value = entry.value;
      if (value is! Map) {
        continue;
      }
      final name = value['name'] as String?;
      final bytes = value['bytes'] as int?;
      final accessed = value['accessed'] as int?;
      if (name == null || bytes == null || accessed == null) {
        continue;
      }
      byUrl['${entry.key}'] = _CacheEntry(
        name: name,
        bytes: bytes,
        accessed: accessed,
      );
    }
    return _CacheIndex(byUrl: byUrl);
  }

  Map<String, dynamic> toJson() {
    return {
      'v': 1,
      'entries': {
        for (final entry in byUrl.entries)
          entry.key: {
            'name': entry.value.name,
            'bytes': entry.value.bytes,
            'accessed': entry.value.accessed,
          },
      },
    };
  }
}

/// Кэш аудио уроков (keep-alive на сессию приложения).
final lessonAudioCacheProvider = Provider<LessonAudioCache>((ref) {
  return LessonAudioCache();
});
