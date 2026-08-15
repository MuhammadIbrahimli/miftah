/// Границы редактирования профиля ребёнка (родитель vs «Мой стиль»).
///
/// Источник правды — поля модели [Child] / ChildResource.
abstract final class ChildEditScope {
  /// Поля, которые меняет только родитель (форма на `/profiles`).
  static const identityFields = ['name', 'age'];

  /// Поля стиля — только детский экран «Мой стиль».
  static const styleFields = ['palette_id', 'theme_id', 'avatar_frame_id'];

  /// Общий аватар: можно и родителю, и ребёнку (один `avatar_id`).
  static const sharedAvatarField = 'avatar_id';

  /// Подсказка в родительской форме при редактировании.
  static const parentEditHint =
      'Имя, возраст и аватар. Цвета и темы ребёнок настроит сам в «Мой стиль».';

  /// Подсказка у блока аватара в родительской форме.
  static const parentAvatarHint =
      'Аватар общий: его тоже можно сменить в «Мой стиль».';

  /// Подзаголовок экрана «Мой стиль».
  static const childStyleSubtitle =
      'Цвета, тема и рамка — имя и возраст меняют мама и папа';
}
