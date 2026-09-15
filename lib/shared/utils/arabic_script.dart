/// Есть ли в [text] арабское письмо (аяты, азкары, названия букв).
bool containsArabicScript(String text) {
  for (final code in text.runes) {
    if (_isArabicCodePoint(code)) {
      return true;
    }
  }
  return false;
}

/// Можно ли отдать [text] русскому TTS: непустой и без арабского письма.
///
/// Аяты и азкары через TTS не озвучиваем.
bool isSafeForRussianTts(String text) {
  return text.trim().isNotEmpty && !containsArabicScript(text);
}

bool _isArabicCodePoint(int code) {
  return (code >= 0x0600 && code <= 0x06FF) ||
      (code >= 0x0750 && code <= 0x077F) ||
      (code >= 0x08A0 && code <= 0x08FF) ||
      (code >= 0xFB50 && code <= 0xFDFF) ||
      (code >= 0xFE70 && code <= 0xFEFF);
}
