# План: вынос дизайн-системы в отдельный проект

Статус: в работе
Ветка: `chore/design-package` (в app), `chore/bootstrap` (в новом проекте)
Дата: 2026-11-22

## Цель

Дизайн-система SayMo (токены, атомы, иконки) перестаёт быть каталогом внутри
приложения и становится самостоятельным Flutter-пакетом `saymo_design` в
отдельном проекте `D:\Program\saymo_design` со своим git, тестами и CI-гейтами.
Приложение подключает его зависимостью по пути.

Причина: у пакета и приложения разные жизненные циклы. Токены меняются вместе
со снапшотом Figma, экраны — вместе с продуктом. Сегодня в приложении 553
строки дизайн-системы и 71 строка фич — вынос дешёвый; после десяти экранов
каждая правка `AppButton` пересобирает приложение и тянет за собой экранные
тесты.

## Скилы

| Скил | Взял? | Почему |
|---|---|---|
| `dart-run-static-analysis` | да | критерий готовности: `dart analyze` 0 issues, порядок `dart fix --dry-run` → apply |
| `flutter-add-widget-test` | нет | тесты атомов переезжают без изменений, новых виджетов не появляется |
| `flutter-apply-architecture-best-practices` | нет | описывает слои приложения (UI/Logic/Data); у пакета другая ось — Token → Atom → Molecule, она уже зафиксирована в `AGENTS.md` |

## Границы

Не делаем:

- не выносим пайплайн Figma (`design/figma/tools/*.mjs`): его скрипты считают
  корень репозитория как `../../` от своего каталога и жёстко знают
  `design/figma/{raw,derived}` — переезд требует флагов `--raw/--derived/--assets`
  и отдельной проверки. Следующая задача (вариант C).
- не создаём удалённый репозиторий и не публикуем на pub.dev: нет решения о
  видимости и владельце;
- не верстаем новые экраны и не трогаем `AppIconKind`;
- не меняем значения токенов, поведение атомов, ни одного пикселя;
- не трогаем Figma-файл и снапшот.

## Раскладка нового проекта

```
D:\Program\saymo_design\
  pubspec.yaml            name: saymo_design
  analysis_options.yaml   flutter_lints + strict-casts/inference/raw-types
  lib\saymo_design.dart   barrel: единственная публичная точка входа
  lib\src\theme\          app_colors, app_dimensions, app_shadows, app_typography,
                          app_theme, figma_tokens
  lib\src\icons\          app_icon, app_icon_tokens
  lib\src\buttons\        app_button, app_button_policy
  lib\src\inputs\         app_text_field, app_input_policy
  lib\src\typography\     app_text
  lib\src\branding\       app_logo
  lib\src\foundation\     app_control_state
  assets\icons\           27 SVG
  test\                    атомные тесты + границы пакета
  README.md CHANGELOG.md LICENSE CONTRIBUTING.md
```

Каталог `lib/src/` — чтобы публичный API был ровно один файл. Группы внутри
`src/` сохраняют нынешние имена (`buttons`, `inputs`, `icons`, `typography`,
`branding`, `foundation`), `theme` заменяет `core/theme`.

## Шаги

| # | Шаг | Тест, который падает первым |
|---|---|---|
| 1 | Каркас проекта: `git init`, pubspec, analysis_options, README, CHANGELOG, LICENSE | `test/api_test.dart` — barrel экспортирует `AppButton`, `AppText`, `AppIcon`, `AppTextField`, `AppLogo`, `AppTheme`, `FigmaTokens`: падает, файлов ещё нет |
| 2 | Архитектурный тест в приложении `test/architecture/package_boundary_test.dart` | он сам: приложение зависит от `saymo_design`, каталогов `lib/core/theme` и `lib/design_system` нет, ни один файл не импортирует `package:saymo_flutter/(core/theme\|design_system)`, ни один файл пакета не импортирует `package:saymo_flutter` |
| 3 | Перенос 15 файлов темы и атомов в `lib/src/…`, barrel, внутренние импорты | падает шаг 1 (barrel пуст) |
| 4 | Перенос `assets/icons` (27 файлов), `assets:` в pubspec пакета, `package: 'saymo_design'` в `SvgPicture.asset` у `AppIcon` и `AppLogo`, убрать `assets/icons` из app | `test\asset_bundle_test.dart` в приложении: `rootBundle.load('packages/saymo_design/assets/icons/check.svg')` — до переноса ассет не в бандле |
| 5 | Переписать импорты приложения на `package:saymo_design/…`, path-зависимость в pubspec, удалить старые каталоги | шаг 2 |
| 6 | Разделить `test/design_system_test.dart`: тесты атомов → пакет, тест Launch Screen → `test/launch_screen_test.dart` в приложении; перенести `app_icon_test`, `atom_policy_test`, `app_text_field_test` | падает компиляцией после удаления старых файлов |
| 7 | `design_inventory_test.dart` получает корень ассетов через `SAYMO_DESIGN_ASSETS` (дефолт `../saymo_design/assets/icons`) | тест: манифест ссылается на файлы, которых больше нет в `assets/icons` приложения |
| 8 | Гейты пакета: `dart analyze` 0 issues, `flutter test` зелёный, `dart pub publish --dry-run` без ошибок | — |
| 9 | Документация: README пакета (уровни, как добавить атом, ограничения), `CONTRIBUTING.md` = контракт уровней, `AGENTS.md` приложения и `docs/` обновлены | — |

## Инспекция плана (до кода)

Дыры, найденные при перечитывании:

1. **«Пакет не импортирует приложение» — тавтология?** Нет: это единственное,
   что мешает пакету быть пакетом. Тест сканирует текст файлов, а не резолвит
   импорты, поэтому он ловит и мёртвые `import`, и комментарии-подсказки.

2. **Шаг 7 — единственная связка двух репозиториев.** Манифест
   `design/figma/derived/components.json` остаётся приватным (имена 110
   клиентских компонентов), а ассеты уезжают в пакет. Значит тест приложения
   обязан знать путь к чужому каталогу. Решение: `SAYMO_DESIGN_ASSETS` с
   дефолтом `../saymo_design/assets/icons`; в README приложения записать, что
   CI приложения чекаутит оба репозитория. Альтернатива — переносить тест в
   пакет вместе с фикстурой — отвергнута: тест проверяет реальный манифест,
   фикстура сделает его тавтологией.

3. **Логотип `saymo_launch_logo.svg` — бренд, а не иконка.** В публичном пакете
   ему не место. Так как видимость нового репозитория ещё не решена, логотип
   едет вместе с остальными 26 файлами, но помечен в README как «вынести до
   открытия репозитория». Если открываем — это блокирующее условие, не
   пожелание.

4. **`package:` в `SvgPicture.asset` легко забыть** — и тогда приложение
   покажет пустоту без ошибки. Покрыто шагом 4: тест `rootBundle.load`
   проверяет именно бандл, а не наличие файла на диске.

5. **`dart pub publish --dry-run` может ругаться на `repository`/`homepage`.**
   У нового проекта ещё нет remote. Ставлю `repository:
   https://github.com/Reddetk/saymo_design` как заявленное намерение; если
   dry-run всё равно падает по этой причине — фиксирую в результатах, а гейт
   переношу на `dart analyze` + `flutter test`.

6. **15 info `deprecated_member_use` в приложении.** Если они из
   `design_system`/`theme` — пакет обязан быть чистым, иначе «0 issues» в
   пакете недостижим. Проверяю `dart analyze` в пакете отдельно; если info
   приезжают из перенесённого кода — чиню в пакете (`dart fix --dry-run`), в
   приложении оставляю как есть (существующая проблема репозитория).

7. **Path-зависимость ломает воспроизводимость сборки** для всех, кроме этой
   машины. Приемлемо до публикации: один пользователь, один диск. После
   первого релиза меняется на `git:` + тег — одна строка в pubspec.

## Результаты

Дата: 2026-11-22. Ветки: `chore/bootstrap` → `main` в `D:\Program\saymo_design`,
`chore/design-package` в приложении.

Факты:

- Пакет `saymo_design` создан отдельным git-репозиторием: 15 файлов в
  `lib/src/`, 27 SVG в `assets/icons/`, баррель `lib/saymo_design.dart`.
- Пакет: `dart analyze` — **0 issues**, `flutter test` — **31 тест зелёный**,
  `flutter pub publish --dry-run` — **0 warnings**, архив 23 KB.
- Приложение: `dart analyze` — **0 issues** (было 15 info), `flutter test` —
  **17 тестов зелёный**. `lib/core/theme`, `lib/design_system`, `assets/icons`
  удалены.
- Новые тесты: `saymo_design/test/package_boundary_test.dart` (пакет не знает
  о приложении), `SayMoFlutter/test/architecture/package_boundary_test.dart`
  (приложение не держит второй копии дизайн-системы),
  `SayMoFlutter/test/asset_bundle_test.dart` (ассеты реально в бандле).

Отклонения от плана и почему:

1. **SDK-констрейнт `^3.13.4` → `^3.9.0`.** `dart` в PATH — отдельный SDK
   3.13.3, `dart pub publish` отказался резолвить пакет. Нижняя граница
   Flutter зафиксирована отдельно: `flutter: ">=3.50.0"`.
2. **`deprecated_member_use` не вылечен, а подавлен построчно.** Проверено:
   `D:\dev\flutter\packages` не содержит `material_ui`, замена ещё не
   поставлена с SDK. Игнор на 11 импортах в пакете и 3 в приложении, с
   объяснением в README пакета. Побочный эффект: приложение перестало быть
   должно 15 info — они уехали вместе с кодом.
3. **`design_inventory_test.dart` остался в приложении.** Манифест
   `design/figma/derived/components.json` содержит имена клиентских
   компонентов и в пакет не поедет. Корень ассетов —
   `SAYMO_DESIGN_ASSETS`, по умолчанию `../saymo_design/assets/icons`;
   сравнение идёт по имени файла, потому что в манифесте пути
   дизайн-относительные (`assets/icons/…`).
4. **`design_system_test.dart` разделён**, а не перенесён: тесты атомов →
   пакет (`test/atoms_test.dart`), тест Launch Screen → приложение
   (`test/launch_screen_test.dart`). Экран остаётся в приложении, значит его
   тест не может жить в пакете.
5. **Проверку `SvgPicture.package` сделать не удалось**: у `SvgPicture` нет
   такого геттера. Вместо неё — `rootBundle.load('packages/saymo_design/…')`
   в приложении: это проверяет бандл, а не поле виджета.
6. **Пайплайн Figma не вынесен** — подтверждено чтением исходников:
   `dump.mjs`/`inventory.mjs`/`export_icons.mjs` считают корень как `../../`
   и жёстко знают `design/figma/{raw,derived}`. Переезд = флаги
   `--raw/--derived/--assets` + прогон `inventory.mjs` на реальном снапшоте.
   Следующая задача.
7. **Удалённый репозиторий не создан** и `pub.dev` не тронут: нет решения о
   видимости. Бренд-логотип `saymo_launch_logo.svg` пока лежит в пакете —
   это блокирующее условие перед открытием репозитория.

Не сделано намеренно: новые экраны, `AppIconKind` для 22 иконок, правка
значений токенов.

## Критерии готовности

- `D:\Program\saymo_design`: `dart analyze` — 0 issues, `flutter test` — зелёный,
  `git status` чист, коммит в `main` (bootstrap-ветка слита).
- Приложение: `dart analyze` — без новых замечаний, `flutter test` — зелёный,
  `lib/core/theme` и `lib/design_system` отсутствуют.
- Тест границ пакета и тест бандла ассетов существуют и зелёные.
- План дополнен разделом «Результаты» с фактами и отклонениями.
