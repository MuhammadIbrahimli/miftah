/// Метаданные временной ссылки на файл модели Whisper.
class SpeechModelDownload {
  /// Создаёт описание ссылки на модель.
  const SpeechModelDownload({
    required this.url,
    required this.expiresAt,
    required this.version,
    required this.filename,
    this.sha256,
  });

  /// Временно подписанный URL файла.
  final String url;

  /// Срок действия ссылки (ISO-8601 с сервера).
  final String expiresAt;

  /// Версия модели, например `areaz/whisper-small-for-quran`.
  final String version;

  /// Имя файла (`whisper-small-for-quran.bin`).
  final String filename;

  /// Опциональный SHA-256 содержимого.
  final String? sha256;

  /// Разбор объекта `data` из `GET /models/quran-whisper/download-url`.
  factory SpeechModelDownload.fromJson(Map<String, dynamic> json) {
    final sha = json['sha256']?.toString().trim();
    return SpeechModelDownload(
      url: json['url'] as String,
      expiresAt: json['expires_at'] as String? ?? '',
      version: json['version'] as String? ?? 'areaz/whisper-small-for-quran',
      filename: json['filename'] as String? ?? 'whisper-small-for-quran.bin',
      sha256: sha == null || sha.isEmpty ? null : sha,
    );
  }
}
