# Повторная проверка: литералы, ссылки, цвета, типографика, SOLID, атомарный дизайн

Проверено: `HEAD 05ca5b2` + рабочее дерево ветки `fix/ux-states-adaptivity`
(2026-11-23). Кодовая база выросла до 75 Dart-файлов в `lib/` (было 23 при
первой проверке), поэтому цифры несравнимы с прошлым отчётом напрямую.

## Чем прогнано

```bash
node design/figma/tools/token_check.mjs      # переменные, цвета, шрифты, литералы
node design/figma/tools/code_audit.mjs       # ссылки, ассеты, слои, дубли, цифры
flutter test test/token_parity_test.dart     # 77 переменных + 6 стилей
flutter test test/token_usage_test.dart      # литералы в atoms/molecules/screens
flutter test test/architecture_test.dart     # направление импортов (новый гейт)
```

| Проверка | Результат |
|---|---|
| 77 переменных Figma ↔ `figma_tokens.dart` | 77/77 |
| 6 текстовых стилей ↔ `AppTypography` | 6/6 |
| Сырые `Color(0x…)` / `Colors.*` в atoms, molecules, screens | 0 |
| Сырые `fontSize` / `fontWeight` / `letterSpacing` / чужой `fontFamily` | 0 |
| `EdgeInsets`/радиусы, равные токену | 0 |
| Направление импортов (theme → atom → molecule → screen) | 215 импортов, 0 нарушений |
| URL в коде | 0 |
| Литералы маршрутов вне `main.dart` | 0 |
| Gейты ловят регресс | да: `spacing1=5` → `expected 4.0, got 5.0`; `EdgeInsets.all(16)` → ошибка; импорт atom→molecule → ошибка |

Зелёное целиком: `dart analyze lib test` — 0, но гейты по литералам намеренно
мягче, чем реальность: они не считают `SizedBox(height: 32)` и `Positioned`.

## Магические цифры

`code_audit.mjs`: 34 литеральных отступа, из них **19 равны токену** (то есть
должны были быть `AppSpacing`), и **320** геометрических литералов
(`Positioned/left/top/width/height`). Файлов без ссылки на фрейм — 8, и все
инфраструктурные (`app_button_policy`, `app_control_state`, `app_icon`,
`app_icon_tokens`, `back_chevron`, `password_field`,
`password_visibility_toggle`, `main.dart`), то есть каждое экранное число
прослеживается до узла.

19 нарушений с токенами:

| Файл | Строки | Значение |
|---|---|---|
| `lesson_node.dart` | 57, 84 | 8 = `AppSpacing.xs` |
| `home_screen.dart` | 70 | 16 = `AppSpacing.md` |
| `home_screen.dart` | 65–66 | `spacing: 64`, `runSpacing: 16` в `Wrap` |
| `difficulty_screen.dart` | 73, 77 | 64, 32 |
| `email_screen.dart` | 67 | 32 |
| `password_screen.dart` | 65 | 32 |
| `payment_history_screen.dart` | 64, 67, 69 | 32, 32, 8 |
| `personal_info_screen.dart` | 76 | 24 |
| `program_screen.dart` | 75, 80 | 64, 64 |
| `security_screen.dart` | 58, 61, 64 | 32, 128, 64 |
| `subscription_change_screen.dart` | 37 | 24 |
| `subscription_completed_screen.dart` | 41 | 24 |
| `subscription_screen.dart` | 76 | 32 |

**MAG-01.** `SizedBox(height: 32)` вместо `AppSpacing.xl` — это ровно то, что
AGENTS.md запрещает, но гейт `token_usage_test` такие значения не проверяет
(он смотрит только `EdgeInsets` и радиусы). Правка механическая, значения не
меняются.

**MAG-02. Абсолютная вёрстка вместо auto-layout фрейма.** 92 `Positioned`
в 18 файлах. Показательно: `Settings / Subscription` (519:3161) в Figma —
`FRAME 366x765 col gap=64` с вложенными `gap=20` и `gap=32`, а
`subscription_screen.dart` ставит карточки абсолютно:
`_cardTop = 234`, `_card2Top = 395 = 234+141+20`, `_optionTop = 585 = 395+158+32`.
Числа верные, но 20 и 32 — это `spacing/5` и `spacing/7`; в абсолютной записи
они потеряли имя и выживают только потому, что экран не перестраивается.
Тот же приём — в `tutorial_creative_screen.dart` (8 `Positioned`),
`security_code_screen.dart` (7), `password_screen.dart` (6).

## Ссылки и ассеты

URL, `mailto:`, `tel:` — нет. Маршруты — только в `main.dart` (35 записей).

**LNK-01. Нет реестра ассетов: 31 литерал пути в 22 файлах, 18 уникальных.**
Повторы: `assets/icons/logo_saymo_type.svg` — **11 раз**, `message_alt_fill.svg`
— 3, `https.svg` — 2. `AppIconTokens.asset()` покрывает только три иконки,
остальные рисуются напрямую `SvgPicture.asset('...')`. Переименование файла —
31 правка в 22 файлах; опечатка в пути ловится только в рантайме.

**LNK-02. `SettingsRow.icon` — строка пути** (`settings_row.dart:15`), а не
иконка/enum: экран обязан знать имена файлов (`settings_screen.dart:38-47`).
Тот же паттерн в `TutorialCreativeScreen._image('tutorial_1')` —
`Image.asset('assets/icons/$name.png')` (`tutorial_creative_screen.dart:63`):
путь собирается из аргумента, проверить его статически нельзя.

## Типографика

Гейт по литералам (`fontSize: 24` и т.п.) чист, но роль `AppText`/`AppTypography`
обходится вручную:

**TYP-01. `lesson_node.dart` — 5 собственных `TextStyle` (строки 40, 53, 65, 80, 92)
и 3 сырых `Text(style:)`.** Числа внутри — токены, но:
- номер активного урока (40) — это ровно роль `display` (Inter 128/128, bold,
  ls −0.5): можно `AppText(number, variant: display, tone: inverse)`;
- подписи (65, 92) — ровно `body` (16/24 = 1.5): можно `AppText(..., variant: body)`;
- номера completed/locked (53, 80) — Inter Bold 32 с `height: 1`; такой роли нет
  (`h2` — Onest 32/40). Нужна либо новая роль в `AppTypography`, либо запись в
  документации, что это локальное исключение. Сейчас `height: 1` и `1.5` — не
  переменные, а магические множители.

**TYP-02. `settings_input_card.dart` — второй `TextField` (строка 47) со своим
`TextStyle` (51).** Figma `Input/Settings` (602:992) действительно отличается:
300×139, Inter Medium 16 без line-height. Но реализован он мимо атома
`AppTextField`, у которого два `AppInputKind`. Отсюда: другая обработка фокуса,
другая ошибка, другой хинт; и в Figma три input-компонента против двух видов в
коде.

**TYP-03. `screen_switcher.dart:85`** — `Theme.of(context).textTheme.labelLarge!`
с `copyWith` и сырой `Text` вместо `AppText`: `!` упадёт, если тема не `AppTheme`.

**TYP-04. `text_link.dart:29-30` — мёртвая обёртка.**
`DefaultTextStyle.merge(style: const TextStyle())` не меняет ничего:
подчёркивание уже делает `AppText.underline` (`app_text.dart:53`). Пустой `TextStyle` без причины —
либо остаток, либо место, где однажды переопределят шрифт в обход роли.

## Атом → молекула → организм

Направление импортов не нарушено ни разу (гейт `architecture_test.dart`
добавлен и проверен на подставном файле atom→molecule). Но уровень «организм»
существует только в коде экранов:

**ATOM-01. Шапка настроек скопирована в 10 экранов.** Один и тот же блок —
белый круг 64×64 с chevron, логотип 174×40 на `left: 192, top: 12`,
отступ 128 — в `difficulty`, `email`, `password`, `payment_history`,
`personal_info`, `plan_change_notice`, `program`, `security_code`, `security`,
`subscription`. Это организм по смыслу (`SettingsHeader`), но его нет:
10 копий, 10 шансов разъехаться. Показательно: `BackChevron` уже вынесен и
используется в 11 экранах — шапку не вынесли.

**ATOM-02.** `InfoBanner`/`PaymentRow`/`PlanCard`/`LessonMap` собраны из атомов
корректно (молекулы), `lesson_map` + `glass_bar` + `stat_chip` в `home_screen` —
это уже organism-слой, но живёт в экране. Разделения «молекула/организм» в
контракте проекта нет — либо его добавить в AGENTS.md, либо не называть
`HomeScreen` атомарным.

**ATOM-03.** `SettingsRow`, `InfoBanner`, `PaymentRow` принимают размеры
параметрами с дефолтами из фрейма (`width = 339`, `height = 80`) — это
нормально, но API «строка пути» у `SettingsRow` — нет (см. LNK-02).

## SOLID

**SOLID-01 (SRP). `main.dart` — 35 маршрутов, `SayMoApp`, хелпер `_pending`.**
Роутер, продуктовая заглушка и корневой виджет в одном файле. Плюс два
`TextEditingController`, создаваемых в билдере маршрута
(`main.dart:79-80`: `/auth-error`) — контроллер пересоздаётся при каждой
перестройке маршрута и не диспозится.

**SOLID-02 (SRP). Данные внутри экрана.** `PaymentHistoryScreen` хранит фикстуры
(`rows` — 5 платежей) и layout-данные (`statusLefts = [192, 176, 231, 176, 176]`,
строки 19-27). Экран = представление + данные + координаты статусов.

**SOLID-03 (OCP).** Третий input из Figma реализован не расширением
`AppInputKind`, а отдельной молекулой с дублированием (TYP-02). Добавление
четвёртого компонента снова потребует нового класса, а не значения enum.

**SOLID-04 (ISP).** `AppText` принимает `boxHeight`, `boxAlignment`,
`maxLines`, `softWrap`, `overflow`, `semanticsLabel`, `textAlign`, `tone`,
`variant` — 11 параметров; часть комбинаций бессмысленна (например,
`boxHeight` вместе с `maxLines`). Не блокер, но атом знает слишком много.

**SOLID-05 (DIP).** Экраны и молекулы берут `FigmaTokens`/`AppTypography` статикой
и `Theme.of(context).textTheme` вразнобой (5 мест). Для одной темы это
нормально; при появлении второй (тёмной) все 5 мест придётся искать вручную.

**LSP** — наследования в DS нет, проверять нечего. Это зафиксировано, а не
пропущено.

## Статус багов из первого отчёта

Обновлено после правок ветки `fix/token-compliance-bugs` (2026-11-23):
подробности и нативные снимки — в разделе «После правок» ниже.

| ID | Статус | Что видно сейчас |
|---|---|---|
| BUG-01 обводка фокуса | **закрыт** | `BorderSide.strokeAlignInside` в `AppInputPolicy.decoration` (тест `app_text_field_frame_test`); на снимке рамка внутри бокса |
| BUG-02 цвет значения | **закрыт** | значение — `colorTextSecondary` (узел 229:2269), ошибка — `colorTextError`; видно на `value-before-after.png` |
| BUG-03 Input/Default | **закрыт** | `AppInputPolicy.typography(standard)` = 18/25.2/700/ls 0 (602:1104); тест на числа |
| BUG-04 стрелка 3 px | **закрыт, уточнён** | два ассета: `chevronLeft` 3 px (settings/tutorial) и `chevronLeftThin` 2 px (auth); на снимке тоньше |
| BUG-05 Launch 61.4 | **закрыт** | блоки на 98/450/601, текст в экспортном боксе 87, зазоры не выводятся из шрифта |
| BUG-06 wordmark 4 px | **закрыт** | `OverflowBox` 304 внутри колонки 296, центр сохранён |
| BUG-07 мёртвые токены | **закрыт** | удалены `xxl`, `card`, `lessonPath`, `disabledDark`, `scrim`, `AppStroke.lessonPath` |

## После правок (ветка `fix/token-compliance-bugs`)

Что проверено нативно (Chrome 390×844, 2x) и чем:

| Находка | Первопричина | Правка | Доказательство |
|---|---|---|---|
| BUG-01 | `strokeAlignCenter` при Figma `INSIDE` | `strokeAlignInside` | `evidence/focus-before-after.png`, тест |
| BUG-02 | атом красил значение primary | `valueColor(kind, error:)`; Filled = secondary | `evidence/value-before-after.png` |
| BUG-03 | типографика одна на все варианты | `AppInputPolicy.typography(kind)` | `evidence/signup-before-after.png` |
| BUG-04 | один SVG на два компонента | `chevronLeftThin` (2 px) | `evidence/chevron-before-after.png` |
| BUG-05 | зазоры выводились из рендера текста | координаты фрейма 98/450/601 | `evidence/launch-before-after.png` |
| BUG-06 | `SizedBox(304)` зажималась 296 | `OverflowBox` 304 | `evidence/signup-before-after.png` |
| BUG-07 | значения без использования | удалены | `dart analyze` |
| MAG-01 | гейт не смотрел `SizedBox`/`gap` | 28 литералов → `AppSpacing`; новый тест | гейт ловит `SizedBox(height: 32)` в подставном файле |
| TYP-02 | нет третьего `AppInputKind` | `AppInputKind.settings`, карточка собирает атом | `evidence/program-before-after.png` |
| TYP-03 | сырой `Text` + `!` | `AppText` с ролью | тесты |
| TYP-04 | мёртвая обёртка | удалена | тесты |
| TYP-01 | стили уроков вручную | `AppText(display)` + роль `lessonNumber` | тесты, `/home` без изменений |
| SOLID-01 | контроллеры в билдере маршрута | stateful `_AuthErrorRoute` с `dispose` | тесты |

Дополнительно найдено и исправлено (в отчёте этого не было, вскрылось при
проверке подзаголовков):

- **Program, подзаголовок был обрезан не из-за макета, а из-за роли**: код
  ставил Onest 32/40 (`h2`) в бокс 262×64. В файле это Inter Bold 24/32 и цвет
  `text/secondary` (509:3083) — роль `h3`. Теперь две строки помещаются,
  предложение не режется.
- **Difficulty, подзаголовок**: `label` (18/24 Semi Bold) вместо `body`
  (16/24 Regular, 509:3111) — тоже обрезался. Исправлено.
- **Input/Settings**: в файле два варианта карточки. Личные данные (602:1002) —
  поле 272×51 радиуса 16, значение слева с отступом 32; программа (509:3081) —
  поле 268×52 с квадратными углами, значение по центру. Раньше обе рисовал один
  класс: 272×54 и радиус 16. Теперь два вида атома (`settings`,
  `settingsCentered`), карточка выбирает вариант.
- **Auth / Error**: шеврон «назад» наезжал на wordmark; во фрейме 227:2013 его
  нет — убран вместе с параметром `onBack`.

Осталось открытым (осознанно, не «закрыто»):

| ID | Почему |
|---|---|
| MAG-02 (остаток) | шапка вынесена из 10 экранов (минус 20 `Positioned`), но часть экранов (security_code, email, password, plan_change_notice, change/completed) всё ещё ставит контент абсолютно. План по экранам — `docs/qa/layout-review/settings.md`; верстать с нативным сравнением, по одному экрану. |

Закрыто в этой же ветке:

| ID | Что сделано |
|---|---|
| ATOM-01 | `SettingsHeader` (Row: круг 64 + логотип 174x40 справа) в 10 экранах, плюс он же на change/completed, где шапки не было вовсе |
| LNK-01 | `AppAssets` — единственный реестр путей, литералов вне его нет |
| LNK-02 | `SettingsRow.icon` — enum `SettingsIcon`; скриншоты творческого урока — `AppAssets.tutorial1..4` вместо склейки строки |
| SOLID-02 | фикстуры платежей и их статусные x — `payment_history_data.dart` |
| SOLID-03 | OCP для input закрыт вариантами `AppInputKind` |
| SOLID-05 | `Theme.textTheme` вне theme/типографики — 0 (code_audit) |
| (анимации) | `PageTransitionsTheme`, спиннер из 8 лучей компонента, заголовок платежа; `docs/design/motion.md` |


## Приоритеты

Состояние после ветки `fix/token-compliance-bugs`: P1 закрыт целиком
(BUG-01, BUG-02, MAG-01, TYP-02/ATOM-03), из P2 закрыты TYP-01, TYP-03,
TYP-04, SOLID-01; MAG-02, ATOM-01, LNK-01/02 остаются с планом.

## Что теперь автоматизировано

- `test/architecture_test.dart` — запрет импортов вверх по слоям и импорта
  `main.dart`; проверен на подставном нарушении.
- `design/figma/tools/code_audit.mjs` — ссылки, ассеты, обходы типографики,
  слои, магические числа и дубли; `--json` для машинной обработки.
- `test/token_usage_test.dart` — теперь ловит и `SizedBox`/`gap`/`spacing`,
  равные spacing-токену; проверен на подставном файле (`SizedBox(height: 32)`).
- `test/assets_exist_test.dart` — каждый `assets/...` литерал обязан
  существовать: опечатка в пути падает в `flutter test`, а не в рантайме.
- `dart analyze lib test` — 0 (тесты больше не копят warning'и: убраны
  дубли импортов, мёртвые импорты, `!` у non-nullable).
