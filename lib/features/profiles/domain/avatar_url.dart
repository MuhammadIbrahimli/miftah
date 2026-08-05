import '../../../core/config/env.dart';

/// Собирает полный URL аватара из [avatarId] каталога (`boy_1`, `girl_2`, …).
///
/// Для `default` и неизвестных id возвращает `null` (буква имени).
String? resolveAvatarUrl(String? avatarId) {
  if (avatarId == null || avatarId.isEmpty || avatarId == 'default') {
    return null;
  }
  // Числовые legacy-id из онбординга (индекс цвета) — не картинки.
  if (int.tryParse(avatarId) != null) {
    return null;
  }
  return '${Env.mediaBaseUrl}/avatars/$avatarId.png';
}

/// Собирает URL из относительного media-path (`avatars/boy_1.png`).
String mediaUrlFromPath(String path) {
  final cleaned = path.startsWith('/') ? path.substring(1) : path;
  final withoutMedia = cleaned.startsWith('media/')
      ? cleaned.substring('media/'.length)
      : cleaned;
  return '${Env.mediaBaseUrl}/$withoutMedia';
}
