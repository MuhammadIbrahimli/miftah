import '../models/child.dart';
import 'avatar_frames.dart';
import 'child_palettes.dart';
import 'child_themes.dart';

/// Активные предпочтения стиля профиля ребёнка.
class ChildStylePrefs {
  /// Создаёт снимок предпочтений.
  const ChildStylePrefs({
    required this.paletteId,
    required this.themeId,
    required this.avatarFrameId,
  });

  /// Дефолт = текущий вид приложения.
  static const defaults = ChildStylePrefs(
    paletteId: ChildPaletteId.olive,
    themeId: ChildThemeId.book,
    avatarFrameId: AvatarFrameId.plain,
  );

  /// Выбранная палитра.
  final ChildPaletteId paletteId;

  /// Выбранная тема оформления.
  final ChildThemeId themeId;

  /// Выбранная рамка аватара.
  final AvatarFrameId avatarFrameId;

  /// Палитра с токенами цветов.
  ChildPalette get palette => ChildPalette.of(paletteId);

  /// Описание темы.
  ChildThemeStyle get theme => ChildThemeStyle.of(themeId);

  /// Описание рамки.
  AvatarFrame get avatarFrame => AvatarFrame.of(avatarFrameId);

  /// Собирает предпочтения из модели [Child] с fallback на дефолты.
  factory ChildStylePrefs.fromChild(Child child) {
    return ChildStylePrefs(
      paletteId: resolveChildPaletteId(child.paletteId),
      themeId: resolveChildThemeId(child.themeId),
      avatarFrameId: resolveAvatarFrameId(child.avatarFrameId),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ChildStylePrefs &&
        other.paletteId == paletteId &&
        other.themeId == themeId &&
        other.avatarFrameId == avatarFrameId;
  }

  @override
  int get hashCode => Object.hash(paletteId, themeId, avatarFrameId);
}
