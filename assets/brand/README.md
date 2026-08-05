# Фирменные ассеты Miftah

Исходники логотипа и иконки приложения. Гайдлайны: `miftah-docs/Design System/Logo.md`.

## Актуальные файлы

| Файл | Назначение |
|------|------------|
| `miftah_logo_icon.png` | Soft Storybook знак на оливковом фоне — UI и **исходник app icon** |
| `miftah_logo_wordmark.png` | Горизонтальный lockup: знак + «Miftah» |
| `miftah_logo_full.png` | Полная композиция для store / маркетинга |

Иконка должна быть **сгенерированной иллюстрацией** (акварель Soft Storybook), не плоским вектором и не CustomPainter.
Знак занимает ~55–60% кадра; фон — единый `#2F4F3E` без белых краёв.

## Архив

| Файл | Примечание |
|------|------------|
| `archive/miftah_logo_concept_v1_sun_star.png` | Первая версия; **не использовать** (солнце и звёзды) |

## Платформенные иконки (генерируются)

После изменения `miftah_logo_icon.png` пересобрать:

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
