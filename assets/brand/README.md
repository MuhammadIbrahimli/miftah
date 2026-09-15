# Фирменные ассеты Miftah

Исходники логотипа и иконки приложения. Гайдлайны: `miftah-docs/Design System/Logo.md`.

## Актуальные файлы

| Файл | Назначение |
|------|------------|
| `new-icon.png` | **Исходник app icon** — 3D-персонаж с ключом на тёмно-зелёном `#104124` |
| `miftah_logo_icon.png` | Soft Storybook знак на кремовом фоне — UI-логотип в приложении |
| `miftah_logo_icon_beige.png` | То же, что icon (кремовый фон + контур) |
| `miftah_logo_wordmark.png` | Горизонтальный lockup: знак + «Miftah» |
| `miftah_logo_full.png` | Полная композиция для store / маркетинга |

## Архив

| Файл | Примечание |
|------|------------|
| `archive/miftah_logo_icon_olive.png` | Предыдущая app icon на оливковом `#2F4F3E` |
| `archive/miftah_logo_concept_v1_sun_star.png` | Первая версия; **не использовать** (солнце и звёзды) |

## Платформенные иконки (генерируются)

После изменения `new-icon.png` пересобрать:

```bash
python tool/generate_app_icons.py
```

Или (если Flutter в PATH):

```bash
dart run flutter_launcher_icons
```

Результат:

- Android — `android/app/src/main/res/mipmap-*/`
- iOS — `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

## В коде

Виджет `MiftahLogo` — `lib/shared/widgets/miftah_logo.dart`  
Пути — `MiftahLogoAssets` в том же файле.
