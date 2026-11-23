# Layout review: home, launch, loading

Аудит вёрстки группы `lib/features/home` (+ молекулы `home_header`,
`screen_switcher`, `info_banner`, `stat_chip`, `lesson_map`, `lesson_node`,
`help_button`, `glass_bar`), `lib/features/launch`, `lib/features/loading`.
Только чтение: ни один файл приложения не менялся, добавлен этот отчёт.

Оракул — `design/figma/raw/saymo.page-page-2.json` (кадры `660:1549` Home /
New User, `227:1922` Launch Screen, `645:1163` Loading, `649:3208`
Loading / Payment, плюс соседние состояния главной `127:2796`, `167:1795`,
`167:2761`, `165:1456`) через `node design/figma/tools/layout.mjs <id>`.
Сверка с `docs/qa/parity.md`, `docs/qa/ux-audit.md`,
`docs/qa/autolayout-verification.md`, `docs/plans/home-new-user.md` и
нативными снимками `docs/qa/ux/evidence/{home-320,home-390,home-768}.png`,
`docs/qa/compare/home.png`.

Приложение не запускалось. Числа геометрии взяты из снапшота, поведение — из
кода и уже снятых снимков; где вывод сделан из чтения кода, а не из прогона,
это сказано явно.

Launch и Loading уже разбирались в `docs/qa/layout-review/auth-launch.md`.
Здесь они перепроверены по числам снапшота и дополнены тем, чего там не было:
поведение на 768, привязка к артборду, анимации.

---

## Сводка по группе

| Экран | Абсолютные блоки | Вердикт |
|---|---|---|
| Home / New User | Column + 2 оверлея (`LessonMap`, `GlassBar`) | каркас повторяет фрейм до 0.5 px; арт-слой привязан сверху и наезжает на счётчики при 2× тексте; на 768 видны два обрезающих края |
| Launch | **все три блока — `Positioned`** | должно стать Column с гэпами 63.5/64; кнопки не привязаны к низу |
| Loading | спиннер и подпись — `Positioned` в жёстком `SizedBox(390×844)` | должно стать центрированием от фактического бокса; на любом вьюпорте ≠ 844 спиннер уезжает от центра |

Проверено по снапшоту: **ни один блок не выходит за 390×844** в штатном
рендере. За кадром по замыслу лежат только арт-элементы карты (путь
`-129..462`, круг урока 1 в `-8.5`, круг 5 в `330..398`) и подписи компонента
урока (`y=830..902`), которые кадр обрезает, а код не рисует.

---

## Дублирование композиции (общая таблица)

| Блок | Копий | Где |
|---|---|---|
| Градиент `0.471 → 1` | **21** | `home_screen.dart:40-44`, `security_screen.dart:28-32`, `subscription_screen.dart:49`, `personal_info_screen.dart:44`, `payment_history_screen.dart:26`, `email_screen.dart:44`, `password_screen.dart:40`, `security_code_screen.dart:32`, `program_screen.dart:42`, `difficulty_screen.dart:37`, `subscription_change_screen.dart:33`, `subscription_completed_screen.dart:37`, `plan_change_notice_screen.dart:29` + все auth-экраны |
| Шапка: wordmark 174×40 + круг 64 с иконкой 44 в строке 366×64 | **2 молекулы** | `home_header.dart:15-51` ↔ `settings_header.dart:23-58` — различается только иконка (бургер / шеврон) и сторона |
| Ряд счётчиков (137/103, гэп 64) | **4 состояния главной** | `home_screen.dart:65-69`; фреймы `660:1626` (137×68 @43/442), `127:2801` (103×64 @239/430), `167:1798` (103×64 @239/430), `167:1822` (137×64 @36/431) |
| Переключатель сегментов | **2 геометрии** | `screen_switcher.dart:21-29` = `660:1568` (379×64, pad 4/12, gap 8, 139/208) ↔ `127:2804` / `167:2767` (363×65, pad 5/10, gap 6, 134/203) |
| CTA «Помощь» (195×57) | 1 | `help_button.dart:21-43`; роут `/settings/subscription/payments` объявляет `onHelp` (`main.dart:197`), но кнопки не рисует — переиспользовать нечего |
| Артборд `SizedBox(390×844)` | 2 | `launch_screen.dart:50-51`, `loading_screen.dart:20` — оба мимо `FigmaViewport.designWidth/designHeight` (`figma_viewport.dart:19-20`) |
| LaunchActions (2 кнопки, гэп 24) | 1 | `launch_screen.dart:78-87`; рядом лежит неиспользуемый `AppButton.inverseLaunch` (`app_button.dart:16-18`) под ту же пару |

Вывод: главная — это 4 разных состояния одного организма, и пока в коде
зашит только New User. Счётчики, переключатель и шапку надо делать
параметризуемыми **до** реализации `127:2796`/`167:1795`/`167:2761`, иначе
появятся четыре копии `home_screen.dart`.

---

## 1. Home / New User — `660:1549` (`lib/features/home/home_screen.dart`)

### Как устроен фрейм (снапшот)

```
660:1549 390x844
└ 660:1550 Frame 283 390x816 @0,30  col gap=64
  ├ 660:1551 379x140 @5.5,30
  │  ├ 660:1552 row 366x64 @12,30   (logo 174x40 + круг 64x64 @314,30)
  │  └ 660:1568 row 379x64 @5.5,106 pad 4/12 gap 8  (139x56 + 208x56)
  └ 660:1569 390x612 @0,234 col gap=128
     ├ 604:1310 339x80 @25.5,234
     └ 660:1625 390x404 @0,442 col gap=16
        ├ 660:1626 row 304x68 @43,442 gap 64 (137x68 + 103x68)
        └ 660:1631 VECTOR 390x320 @0,526   (белая плашка)
// поверх колонки, как отдельные дети кадра, а не колонки:
660:1632 VECTOR 591x442.5 @-129,474.5   (путь)
660:1633 TEXT 145x74 @22,549            (заголовок «Занятия»)
660:1634 RECTANGLE 355x35 @18,305       (стеклянная полоса)
660:1635 INSTANCE 193x193 @171,546      (урок 4)
660:1636 INSTANCE 195x57 @174,765       (Помощь)
660:1637..1640 INSTANCE 137x148 / 213x148  (уроки 1-3, 5)
```

Код повторяет это точно: `64+12+64+64+80+128+68+16+320 = 816`, колонка
центрируется по `12`/`5.5`/`25.5` теми же ширинами (`home_screen.dart:57-73`).

### 1. Абсолютные блоки: что арт, что структура

| Элемент | Сейчас | Тип | Рекомендация |
|---|---|---|---|
| Шапка, переключатель, баннер, счётчики, белая плашка | `Column` | структура | оставить, заменить литералы на токены |
| `LessonMap` (`home_screen.dart:75-76`) | `Positioned(top: 445, left: 0)` | структура + арт | привязать **к низу** (`Positioned(bottom: 0)`): сейчас `top = 475 - _contentTop` — двойная привязка к `_contentTop` и к абсолютной высоте контента |
| Путь `660:1632` (`lesson_map.dart:43-47`) | `Positioned(0,0)` в 390×372 | **арт** | оставить абсолютным, это выгруженный вектор |
| Круги уроков (`lesson_map.dart:28-34`, `51-69`) | `Positioned` по экспортированным offsets | **арт** | оставить: они лежат на дуге пути, в Column их не поставить |
| Заголовок «Занятия» (`lesson_map.dart:48-50`) | `Positioned(22, 74)` | структура внутри арта | оставить в арт-слое (у paid-состояний он в `-55`, `167:1800`), но это текст, а не рисунок |
| `GlassBar` (`home_screen.dart:78`) | `Positioned(left: 18, top: 275)` | структура | вынести в баннерный блок: `275 = 305 - _contentTop`, полоса — «блик» под баннером (перекрывает его нижние 9 px, `305..314`) |

Итог по критерию: **декоративная графика — путь и круги** (остаются
абсолютными внутри `LessonMap` с `ClipRect`, `lesson_map.dart:39`); **всё
остальное — структура** и должно быть колонкой/рядом. Белая плашка
`Container(height: 320)` (`home_screen.dart:72`) — структурный фон карты, но
не токен и не привязан к ширине арта.

### 2. Дублирование

| Находка | Файл:строка |
|---|---|
| Градиент `0.471` — 1 из 21 | `home_screen.dart:40-44` |
| Строка шапки 366×64, круг 64, иконка 44 — копия `SettingsHeader` | `home_header.dart:23-51` ↔ `settings_header.dart:30-58` |
| Ряд счётчиков собран в экране (`Wrap` + два `StatChip`) — при трёх других состояниях главной станет 4 копии | `home_screen.dart:65-69` |
| Данные счётчиков зашиты в разметку (`'6/16 занятий выполнено'`, `'Уровень: средний'`) — экран `StatelessWidget` без модели | `home_screen.dart:67-68` |
| Текст баннера с ручным `\n` в константе экрана | `home_screen.dart:28` |
| `StatChip.width` дублирует `StatChip.captionWidth = 137`, а второй чип 103 ≠ этой константе | `stat_chip.dart:14-20`, `home_screen.dart:67-68` |
| Три способа задать отступ: `AppSpacing`, литерал `12.0`, литерал `275` | `home_screen.dart:32-34,78` |

### 3. Целостность композиции

| Находка | Файл:строка |
|---|---|
| **При 2× тексте карта наезжает на счётчики.** Чипы в потоке, карта — `Positioned(top: 445)`. Сейчас чипы `412..480` (локально), карта начинается с `445`: боксы уже пересекаются на 35 px, а при росте чипов текст окажется под артом. Тест 2× проверяет только отсутствие исключения | `home_screen.dart:65-76`, `test/home_screen_test.dart:75-79` |
| **На 768 белая плашка — «плавающий» белый прямоугольник 390 шириной**, а `ClipRect` карты режет круг 5 и путь ровно по его краю посреди экрана | `home_screen.dart:72,75-76`, `lesson_map.dart:38-39`, `docs/qa/ux/evidence/home-768.png` |
| На 768 ниже `846` фон снова градиент: колонка `minHeight: 816` прижата к верху, плашка не растягивается | `home_screen.dart:48-55`, `figma_viewport.dart:13-14` |
| Стеклянная полоса рисуется **над** картой; во фрейме `660:1634` идёт до узлов (`660:1635+`), т.е. узлы поверх полосы | `home_screen.dart:56-78` |
| Перекрытие полосы и баннера на 9 px — так во фрейме (`305..314`), но нигде не описано как намеренное | `home_screen.dart:78` |
| Баннер: фикс 80 + `maxLines: 2` + `ellipsis` + ручной `\n`. При 2× тексте вторая строка теряется без альтернативы | `info_banner.dart:32,41-43`, `home_screen.dart:28` |
| `StatChip`: фикс ширина 137/103, `AppText` без `maxLines` и с `overflow: clip` → при 2× подпись режется по слову без многоточия, высота чипа растёт (68 → ~150) | `stat_chip.dart:24-31` |
| Нет `SafeArea`: шапка на `y=30` уходит под статус-бар на вырезе. В Launch `SafeArea` есть — поведение в группе разное | `home_screen.dart:37-56` ↔ `launch_screen.dart:45` |
| Магические числа структуры: `_contentTop = 30`, `minHeight: 816`, плашка `320`, полоса `18/275`, `12.0` (есть `AppSpacing.sm`) | `home_screen.dart:30-34,55,72,78` |
| `_maxWidth = 390` дублирует `FigmaViewport.designWidth` | `home_screen.dart:31` ↔ `figma_viewport.dart:19` |
| Подписи компонента урока есть в снапшоте (`660:1637;653:3070` и др. в `y=751..823`, `586..658`), в коде их нет. Расхождение зафиксировано как решение (инстансы скрывают), но оракул этого не показывает — нужен голден | `parity.md:73`, `ux-audit.md:83-89`, `lesson_map.dart:51-69` |
| Кривая пути в `docs/qa/compare/home.png` (правая половина) в средней части не совпадает с фреймом (левая): дуга между 3 и кругом 4 идёт ниже. Проверить выгрузку `660:1632` | `lesson_map.dart:43-47`, `assets/icons/home_map_path.svg:1` |
| Цвет активного круга взят из `colorStateLockedHover` (токен чужого состояния) | `lesson_node.dart:37` |
| Два способа нарисовать цифру: `AppText(display)` и сырой `Text` с `AppTypography.lessonNumber` | `lesson_node.dart:40-41` ↔ `48-50` |
| 320: масштаб 0.82 (`FigmaViewport`) — вёрстка не ломается, но текст становится 13.1/14.8 px; ветка `fits == false` переключателя в приложении недостижима | `figma_viewport.dart:26-28`, `screen_switcher.dart:34,49-55`, `test/ux_adaptivity_test.dart:124-131` |
| `parity.md:15` перечисляет 4 узла на `/home` (два таба с одинаковым x=18) и не содержит баннера/счётчиков — таблица не годится как доказательство по этой группе | `parity.md:15` |

### 4. Анимации

| Что | Сейчас | Возможность (статика не меняется) |
|---|---|---|
| Переключение таба | мгновенная смена заливки, контент не меняется (`screen_switcher.dart:75-88`) | `AnimatedContainer`/`AnimatedAlign` с интерполяцией ширины 139↔208; `AnimatedSwitcher` для будущего контента вкладки |
| Появление экрана | нет | каскад 60/90/120 ms: шапка → баннер → счётчики; `FadeTransition`+`SlideTransition` |
| Нажатие на узел урока | `GestureDetector` без обратной связи (`lesson_node.dart:33,44,52`) | `AnimatedScale(0.96, 90 ms)` по `onTapDown` |
| Нажатие на баннер / «Помощь» | нет (`info_banner.dart:28-37`, `help_button.dart:24`) | подсветка 150 ms по образцу `AppButtonPolicy.transitionDuration` (`app_button_policy.dart:11`) |
| Карта | нет | вступительный проход узлов 1→5 (по 40 ms), затухание пути |
| Стеклянная полоса | нет | статична, ничего не нужно |
| Существующее в группе | route-переходы по платформе (`app_theme.dart:41-48`), 150 ms цвет кнопки (`app_button.dart:56`), спиннер (`app_spinner.dart:27-31`) | — |

### 5. Целевой auto-layout

```dart
Scaffold(body: DecoratedBox(/* градиент в AppBackground */)
  child: SingleChildScrollView(child: ConstrainedBox(
    constraints: BoxConstraints(minHeight: viewport.maxHeight),
    child: Align(alignment: Alignment.topCenter, child: Padding(
      padding: const EdgeInsets.only(top: _contentTop),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: FigmaViewport.designWidth),
        child: Stack(children: [
          Column(key: Key('home-content'), mainAxisSize: MainAxisSize.min, children: [
            HomeHeader(onMenu: onMenu),                  // 366x64
            SizedBox(height: AppSpacing.sm),             // 12
            ScreenSwitcher(selected: tab, onChanged: onTabChanged), // 379x64
            SizedBox(height: AppSpacing.xxxl),           // 64
            BannerWithGlass(text: bannerText, onTap: onBannerTap),  // 339x80 + полоса 355x35 @18/71
            SizedBox(height: AppSpacing.s128),           // 128
            StatRow(items: stats),                       // Row gap 64, 137+103 = 304, центр
            SizedBox(height: AppSpacing.md),             // 16
            SizedBox(height: bandHeight, width: double.infinity,
              child: ColoredBox(color: FigmaTokens.colorWhite0)),    // 320
          ]),
          Positioned(bottom: 0, left: 0,               // ! привязка к низу, а не 475-_contentTop
            child: LessonMap(onLesson: onLesson, onHelp: onHelp)),
        ])))))));
```

Что это меняет: карта перестаёт наезжать на счётчики при росте текста,
полоса переезжает в баннер (z-order как во фрейме), литералы уходят в
`AppSpacing`/константы. Что не меняется: координаты в 390×844 — те же до 0.5 px.

---

## 2. Launch — `227:1922` (`lib/features/launch/launch_screen.dart`)

### Фрейм

```
227:1922 390x844
├ 649:1370 GROUP 336.405x288.463 @27,98      (лого)
├ 649:1400 TEXT  259x87 @65,450              (16/14, 4 строки)
└ 649:1317 FRAME 287x136 @51,601 col gap=24  (2 кнопки 287x56 @601 и @681)
```

Гэпы: `450 - (98+288.463) = 63.537`, `601 - (450+87) = 64`.

### 1. Абсолютные блоки

Все три блока — `Positioned` в `SizedBox(390×844)` (`launch_screen.dart:55-68`).
Декоративного арта на экране нет: лого — контент, описание — контент, кнопки —
структура. Значит абсолютными не должно быть **ничего**: это
`Column(crossAxisAlignment: center)` с гэпами 63.5 и 64 (`AppSpacing.xxxl`).
Прежняя причина абсолютов (компенсация высоты текста 63.54/61.4) снята: новый
гэп 63.537 — это разница боксов лого и описания, а не компенсация шрифта
(`launch_screen.dart:18-20`).

### 2. Дублирование

| Находка | Файл:строка |
|---|---|
| Артборд `SizedBox(390×844)` — 1 из 2, мимо `FigmaViewport.designWidth/Height` | `launch_screen.dart:50-51` |
| Каркас `SafeArea → SingleChildScrollView → ConstrainedBox(minHeight) → Align(topCenter)` повторён в auth-экранах и на главной | `launch_screen.dart:45-54` |
| Кнопки собраны через `AppButton(variant: inverse, showShadow: false)` вместо пресета `AppButton.inverseLaunch` | `launch_screen.dart:85-86` ↔ `app_button.dart:16-18` |
| `_frameWidth/_frameHeight` — второй источник истины для 390×844 | `launch_screen.dart:31-32` |

### 3. Целостность

| Находка | Файл:строка |
|---|---|
| Описание: 4 строки × 22.4 = 89.6 в боксе 87 → последняя строка обрезана `ClipRect` на 2.6 px. Повторяет фрейм, но это потеря текста, а не геометрия | `launch_screen.dart:52-63` |
| Переносы заданы вручную `\n` (`'Цифровой помощник \nдля…'`): смена шрифта/локали ломает 4 строки внутри фиксированного бокса | `launch_screen.dart:13-16` |
| `SafeArea` + артборд 844: на устройстве с вырезами контент сдвигается вниз и появляется прокрутка 47 px — 1:1 теряется уже на реальном телефоне (в Home `SafeArea` нет вовсе) | `launch_screen.dart:45-52` |
| Выше 844 контент прижат к верху: кнопки оказываются не в 107 px от низа кадра, а в 287 px от низа экрана | `launch_screen.dart:48-52` |
| Ширина лого — сырой float `336.40484619140625` в константе | `launch_screen.dart:23` |
| 320: масштаб 0.82 → текст 13.1 px, кнопки 46 px (hit target 44 сохранён) | `figma_viewport.dart:26-28`, `test/ux_adaptivity_test.dart:124-131` |

### 4. Анимации

Нет ни одной. Возможности: `FadeTransition`+`ScaleTransition` лого 300 ms,
затем описание 80 ms, затем кнопки 80 ms; нажатие — 150 ms цвет, как у
остальных кнопок (`app_button_policy.dart:11`). Статический кадр не меняется.

### 5. Целевой auto-layout

```dart
Scaffold(body: DecoratedBox(/* AppBackground.launch */)
  child: SafeArea(child: SingleChildScrollView(child: ConstrainedBox(
    constraints: BoxConstraints(minHeight: viewport.maxHeight),
    child: Align(alignment: Alignment.topCenter, child:
      ConstrainedBox(constraints: const BoxConstraints(maxWidth: FigmaViewport.designWidth),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(height: 98),                    // нет токена: 98 ≠ s96
          AppLogo(width: 336.4048),
          SizedBox(height: 63.5),                  // лого 288.463 → описание 450
          SizedBox(width: 259, height: 87, child: ClipRect(...description...)),
          SizedBox(height: AppSpacing.xxxl),       // 64
          SizedBox(width: 287, child: LaunchActions(onSignIn: onSignIn, onTryFree: onTryFree)),
        ]))))));
```

---

## 3. Loading / Payment — `645:1163`, `649:3208` (`lib/features/loading/loading_screen.dart`)

### Фрейм

```
645:1163 390x844 → 645:1302 INSTANCE 104x104 @143,370
649:3208 390x844 → 649:3219 TEXT 293x32 @49,245 + тот же спиннер @143,370
```

`143 + 52 = 195 = 390/2`, `370 + 52 = 422 = 844/2` — спиннер стоит ровно в
центре кадра. То есть это не «арт в точке», а центрирование, записанное
координатами.

### 1. Абсолютные блоки

| Элемент | Тип | Рекомендация |
|---|---|---|
| Спиннер | структура (центр кадра) | `Center`, координаты вывести из бокса: `left = (w-104)/2, top = (h-104)/2` |
| Подпись payment | структура | `top = (h-104)/2 - 125` (245 при 844), `left = (w-293)/2` (48.5 ≈ 49) |
| `SizedBox(390×844)` + `Center` | лишний слой | убрать: бокс и так даёт родитель |

Декоративного арта нет.

### 2. Дублирование

| Находка | Файл:строка |
|---|---|
| Артборд `390×844` — второй из двух | `loading_screen.dart:20` |
| Фон задан `Scaffold(backgroundColor: accent)`, тогда как вся группа — `DecoratedBox(gradient)`; два способа задать фон экрана | `loading_screen.dart:19` |
| `AppSpinner` — единственная правильная общая молекула в группе (используется двумя кадрами) | `app_spinner.dart:13-19` |

### 3. Целостность

| Находка | Файл:строка |
|---|---|
| На 768 `Center` ставит бокс 390×844 в центр экрана → спиннер на 52 px **выше** центра экрана; на 390×800 — на 30 px ниже. Позиция верна только при кадре ровно 390×844 | `loading_screen.dart:20-25` |
| Как виджет вне `FigmaViewport` (тест, встраивание) на 320 спиннер уходит на 35 px вправо от центра: `Positioned(left: 143)` при боксе 320 | `loading_screen.dart:20-24`, `test/loading_screen_test.dart:20-32` (проверяет только 390×844) |
| `Stack` без `clipBehavior` в боксе меньше 844: содержимое рисуется за границами без ошибки overflow — визуальный дрейф не поймать тестом | `loading_screen.dart:20` |
| Ширины 293/390 и `top: 245` — литералы кадра, не выведены из бокса | `loading_screen.dart:21-24` |
| `SafeArea` нет (на сплошном фоне не критично) | `loading_screen.dart:18-25` |
| 320: масштаб 0.82 работает, потому что экран внутри `FigmaViewport`; собственной адаптивности у виджета нет | `figma_viewport.dart:26-28` |

### 4. Анимации

| Что | Сейчас | Возможность (статика не меняется) |
|---|---|---|
| Спиннер | 8 шагов по 120 ms, жёсткая смена луча (`app_spinner.dart:27-31,59-61`) | сглаживание: непрозрачность каждого луча как функция фазы, чтобы луч «догорал» — рисунок кадра тот же |
| Подпись payment | появляется мгновенно при `payment: true` | `AnimatedOpacity`/`AnimatedSwitcher` 200 ms |
| Вход на экран | нет | проявление фона из Launch, 250 ms |
| Существующее | `AppSpinner` (`AnimationController`, `repeat`) — единственная анимация группы после route-переходов | — |

### 5. Целевой auto-layout

```dart
Scaffold(backgroundColor: FigmaTokens.colorBackgroundAccent,
  body: LayoutBuilder(builder: (context, box) {
    final cx = box.maxWidth / 2, cy = box.maxHeight / 2;
    return Stack(children: [
      Positioned(left: cx - 52, top: cy - 52, child: AppSpinner(animate: animate)),
      if (payment) Positioned(left: cx - 146.5, top: cy - 52 - 125,
        child: SizedBox(width: 293, child: AppText(paymentLabel, variant: h3,
          textAlign: center, boxHeight: 32))),
    ]);
  }));
```

При 390×844 даёт ровно `143/370` и `49/245`; на любом другом вьюпорте
композиция остаётся центрированной.

---

## Приоритеты

| # | Приоритет | Находка | Действие | Файл:строка |
|---|---|---|---|---|
| 1 | **P1** | При 2× тексте карта наезжает на счётчики: чипы в потоке, арт зафиксирован на 445 | `Positioned(bottom: 0)` + регрессионный тест «низ чипов < верх карты» при `TextScaler.linear(2)` | `home_screen.dart:65-75`, `test/home_screen_test.dart:75-79` |
| 2 | **P1** | Вкладка «Дополнительно» ничего не переключает: меняется только заливка пилюли | дать `HomeScreen` контент вкладки или `AnimatedSwitcher` между двумя состояниями кадра | `home_screen.dart:61`, `main.dart:305-308` |
| 3 | **P1** | На 768 белая плашка — белый прямоугольник 390 в центре экрана, `ClipRect` карты режет круг 5 и путь посреди экрана | растянуть плашку на ширину вьюпорта и снять клип карты выше 390 (либо масштабировать артборд целиком) | `home_screen.dart:72,75-76`, `lesson_map.dart:38-39`, `docs/qa/ux/evidence/home-768.png` |
| 4 | **P1** | Loading/Launch привязаны к 390×844 координатами: на 390×800 спиннер на 30 px ниже центра, на 768 — на 52 px выше | центрирование от фактического бокса (`LayoutBuilder`), убрать `SizedBox(390×844)` | `loading_screen.dart:20-25` |
| 5 | P2 | Баннер: `\n` + `maxLines 2` + `ellipsis` + фикс 80 → при 2× вторая строка теряется | переносить по ширине (без `\n`), высоту оставить 80 только для 1× или перейти на `minHeight` | `home_screen.dart:28`, `info_banner.dart:32,41-43` |
| 6 | P2 | `StatChip` при 2× режет подпись без многоточия и растёт по высоте | `overflow: ellipsis` + `maxLines`, высота чипа из контента (68 при 1×) | `stat_chip.dart:24-31` |
| 7 | P2 | Стеклянная полоса выше карты по z-order и висит на `_contentTop` | перенести в баннерный блок, полоса под баннером (как `660:1634` до узлов) | `home_screen.dart:56-78` |
| 8 | P2 | Шапка главной — копия `SettingsHeader`; градиент — 21 копия | один `AppHeader(leading|trailing)`; `AppBackground.gradient` | `home_header.dart:23-51`, `settings_header.dart:30-58` |
| 9 | P2 | Launch: описание режется на 2.6 px и переносится вручную | согласовать с дизайном бокс 89.6 или сократить текст; переносы — по ширине | `launch_screen.dart:13-16,52-63` |
| 10 | P2 | Home без `SafeArea`, Launch с ним — разное поведение верха | решить одно правило для всех полноэкранных экранов | `home_screen.dart:37-56`, `launch_screen.dart:45` |
| 11 | P2 | Средняя часть дуги пути в `compare/home.png` не совпадает с фреймом | перепроверить выгрузку `660:1632` (591×442.5) и dash-геометрию SVG | `lesson_map.dart:43-47`, `assets/icons/home_map_path.svg:1` |
| 12 | P3 | Литералы вместо токенов: `12.0` → `AppSpacing.sm`, `390` → `FigmaViewport.designWidth`, `816/320/275/18/293` → именованные константы | заменить, добавить `AppSpacing.s320` либо `homeBandHeight` | `home_screen.dart:30-34,55,72,78`, `loading_screen.dart:21-24` |
| 13 | P3 | Переключатель и счётчики зашиты под `660:1568`/`660:1626`; у трёх других состояний главной другая геометрия (363×65, pad 5/10, gap 6; чипы 64 высотой) | параметризовать до реализации `127:2796`, `167:1795`, `167:2761` | `screen_switcher.dart:21-29`, `127:2804`, `167:1798` |
| 14 | P3 | Ветка `fits == false` переключателя недостижима в приложении (ниже 390 всё масштабирует `FigmaViewport`) | оставить как защиту или удалить и опереться на `FigmaViewport` | `screen_switcher.dart:34,49-55` |
| 15 | P3 | Launch: кнопки не привязаны к низу — выше 844 висят в середине | `Column` + `Spacer` перед `LaunchActions` внутри кадра | `launch_screen.dart:46-68` |
| 16 | P3 | Нет обратной связи нажатия у узлов урока, баннера и «Помощь» | `AnimatedScale` 0.96 / подсветка 150 ms | `lesson_node.dart:33,44,52`, `info_banner.dart:28-37` |
| 17 | P3 | `LessonNode`: два способа нарисовать цифру; цвет активного круга — из токена `lockedHover` | один `AppText` и отдельный токен `colorLessonActive` | `lesson_node.dart:37,40-41,48-50` |
| 18 | P3 | Документы расходятся с кодом: `docs/qa/home-new-user/screen.png` показывает убранные подписи; `plans/home-new-user.md` меряет «пройденный 65/646 137×148» (это рамка инстанса, а не круг 68×68 в `100/646`) и пишет «не проверено 320», хотя `ux-audit` уже покрыл 320 | обновить снимок и числа, чтобы доказательства не противоречили `lesson_map_test.dart:51-55` | `docs/qa/home-new-user/screen.png`, `docs/plans/home-new-user.md:77-79,85` |

### Что осталось непроверенным

- Нативный прогон не делался: пункты 1, 5, 6 (поведение при 2× тексте)
  выведены из кода и чисел снапшота, а не измерены.
- Совпадение дуги пути (п. 11) оценено по `docs/qa/compare/home.png`; нужен
  пиксельный диф с рендером фрейма.
- 320 и 768 подтверждены только существующими снимками
  `docs/qa/ux/evidence/`; собственных замеров нет.
