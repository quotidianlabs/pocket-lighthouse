# Pocket Lighthouse RuStore alpha

Use the [signed 0.1.0-beta.5 prerelease](https://github.com/quotidianlabs/pocket-lighthouse/releases/tag/0.1.0-beta.5).
The Android version is `0.1.0`, the version code is `2`, and the package is
`io.github.quotidianlabs.pocketlighthouse`. Upload
`pocket-lighthouse-0.1.0-beta.5.apk`. Keep the same package and signing
certificate for updates. Increase the version code for each new build.

## Listing

| Field | Value |
| --- | --- |
| Name | Pocket Lighthouse |
| Type and category | Игра → Головоломки |
| Price | Бесплатно |
| Interface language | English |
| Minimum Android version | Android 7.0 (API 24), read from APK |
| Suggested age rating | 0+ |
| In-game content labels | No listed content labels apply |
| Support email | `me@shiriev.ru` (also used for Habbits and Nooka) |
| Icon | [icon.png](../assets/rustore/icon.png), 512 × 512 |
| Phone screenshots | [First Light](../assets/rustore/01-first-light.png), [Levels](../assets/rustore/02-levels.png), [Crossing Lights](../assets/rustore/03-crossing-lights.png) |

The game saves the selected level, lighthouse directions, and completed levels
in app preferences. It has no account, ads, analytics, purchases, or developer
server. Declare that the game does not collect or share personal data. The
APK requests only the app-scoped, signature-level receiver permission.
[App requirements](https://www.rustore.ru/help/developers/publishing-and-verifying-apps/requirement-apps)
· [Data safety](https://www.rustore.ru/help/en/developers/publishing-and-verifying-apps/app-publication/new-version-app/declare-app-permissions/how-to-declare-permissions)

### Краткое описание

Поворачивайте маяки и направляйте лучи к буям в 12 логических задачах.

### Подробное описание

В Pocket Lighthouse вы поворачиваете маяки, чтобы каждый буй получил ровно
столько лучей, сколько ему нужно. Скалы преграждают путь свету. Буй с нулём
должен остаться в темноте, а буй с двойкой нужно осветить двумя лучами сразу.

Выберите одну из 12 задач, от первого знакомства с правилами до сложных полей.
Ход можно отменить, а уровень начать заново. Игра запоминает, где вы
остановились и какие задачи уже решили.

Игра работает без интернета, рекламы и покупок. Интерфейс на английском языке.

### Что нового

Первая альфа-версия. Доступны 12 головоломок, выбор уровня, отмена хода и
сохранение прогресса на устройстве.

## Start the closed alpha

1. In [RuStore Console](https://console.rustore.ru/), the account owner adds
   Pocket Lighthouse to the same developer account as Habbits and Nooka.
2. Open **Тестирование → Альфа-тестирование → Альфа-версии** and upload the
   signed APK. Fill in the listing and disclosures, then submit this version
   for moderation from the alpha tab.
3. Add testers under **Тестировщики** by VK ID. After moderation, share the
   alpha link. Testers open it in the RuStore Android app while signed in with
   the VK ID you added.

[Alpha testing instructions](https://www.rustore.ru/help/en/developers/publishing-and-verifying-apps/app-publication/testing/alpha-testing)
· [Listing and APK requirements](https://www.rustore.ru/help/en/developers/publishing-and-verifying-apps/app-publication)

## Refresh the screenshots

Run on a dedicated Android emulator configured for a 1080 × 1920 portrait
display at 420 dpi. The capture uses the real Flutter app with fresh progress.

```sh
flutter drive --driver=test_driver/rustore_screenshots.dart \
  --target=integration_test/rustore_screenshots_test.dart
```

Review the PNGs in `build/rustore-screenshots` before copying them to
`assets/rustore`. The listing and Android launcher icon share the artwork in
[`assets/icon/icon.svg`](../assets/icon/icon.svg).
