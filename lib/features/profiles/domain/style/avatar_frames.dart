/// Идентификатор рамки аватара.
enum AvatarFrameId {
  /// Простое кольцо (как сейчас).
  plain,

  /// Кольцо со звёздным акцентом.
  star,

  /// Кольцо с орнаментом.
  ornament,
}

/// Расширения для [AvatarFrameId].
extension AvatarFrameIdX on AvatarFrameId {
  /// Строковый id для API (`avatar_frame_id`).
  String get apiId => name;
}

/// Разрешает [AvatarFrameId] из строки API; неизвестное → [AvatarFrameId.plain].
AvatarFrameId resolveAvatarFrameId(String? raw) {
  if (raw == null || raw.isEmpty) {
    return AvatarFrameId.plain;
  }
  for (final value in AvatarFrameId.values) {
    if (value.apiId == raw) {
      return value;
    }
  }
  return AvatarFrameId.plain;
}

/// Описание рамки аватара «Мой стиль».
class AvatarFrame {
  /// Создаёт описание рамки.
  const AvatarFrame({required this.id, required this.label});

  /// Идентификатор рамки.
  final AvatarFrameId id;

  /// Русское имя для UI.
  final String label;

  /// Простая (дефолт).
  static const plain = AvatarFrame(id: AvatarFrameId.plain, label: 'Простая');

  /// Звезда.
  static const star = AvatarFrame(id: AvatarFrameId.star, label: 'Звезда');

  /// Узор.
  static const ornament = AvatarFrame(
    id: AvatarFrameId.ornament,
    label: 'Узор',
  );

  /// Все рамки MVP.
  static const List<AvatarFrame> all = [plain, star, ornament];

  /// Рамка по id; неизвестное → [plain].
  static AvatarFrame resolve(String? raw) {
    final id = resolveAvatarFrameId(raw);
    return all.firstWhere((f) => f.id == id, orElse: () => plain);
  }

  /// Рамка по [AvatarFrameId].
  static AvatarFrame of(AvatarFrameId id) {
    return all.firstWhere((f) => f.id == id, orElse: () => plain);
  }
}
