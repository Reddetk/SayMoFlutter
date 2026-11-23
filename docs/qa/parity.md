# Нативная сверка всех маршрутов (Playwright, 390x844)

Один проход по всем маршрутам `lib/main.dart`: 34 экрана, viewport 390x844,
deviceScaleFactor 1. Для каждого маршрута — интерактивные узлы Flutter из
дерева семантики, координаты в CSS-пикселях (та же система, что у фреймов).

| Маршрут | Узлов | Ключевые узлы (label x, y, w×h) |
|---|---|---|
| /sign-in | 7 | button 34,32,42,44 · Показать пароль 286,421,24,24 · button 286,421,24,24 · button 190,480,150,31 |
| /sign-up | 3 | button 34,32,42,44 · button 105,625,180,56 · button 105,705,180,56 |
| /verification-code | 4 | button 34,32,42,44 · button 102,438,187,56 · button 81,514,228,31 · button 81,514,228,31 |
| /forgot-password | 2 | button 34,32,42,44 · button 95,442,201,56 |
| /reset-password | 6 | button 34,32,42,44 · Показать пароль 286,366,24,24 · button 286,366,24,24 · Показать пароль 286,452,24,24 |
| /auth-error | 6 | button 34,32,42,44 · Показать пароль 286,421,24,24 · button 286,421,24,24 · button 190,512,150,31 |
| /home | 19 | Меню 314,30,64,64 · button 314,30,64,64 · button 18,110,139,56 · button 18,110,139,56 |
| /settings | 9 | button 12,30,64,64 · button 53,162,285,82 · button 53,162,285,82 · button 53,308,285,82 |
| /settings/personal | 2 | button 12,30,64,64 · button 93,723,204,56 |
| /settings/personal/edit | 2 | button 12,30,64,64 · button 114,723,163,56 |
| /settings/program | 2 | button 12,30,64,64 · button 118,730,154,56 |
| /settings/difficulty | 5 | button 12,30,64,64 · button 61,406,268,54 · button 61,484,268,54 · button 61,562,268,54 |
| /settings/subscription | 4 | button 12,30,64,64 · button 60,585,270,54 · button 60,663,270,54 · button 60,741,270,54 |
| /settings/subscription/change | 3 | button 20,114,350,330 · button 20,468,350,330 · button 20,822,350,22 |
| /settings/subscription/upgrade | 2 | button 12,30,64,64 · button 102,490,187,56 |
| /settings/subscription/downgrade | 2 | button 12,30,64,64 · button 102,491,187,56 |
| /settings/subscription/completed | 3 | button 21,114,350,330 · button 21,468,350,330 · button 21,822,350,22 |
| /settings/subscription/payments | 1 | button 12,30,64,64 |
| /settings/security | 5 | button 12,30,64,64 · button 71,298,249,76 · button 71,298,249,76 · button 71,438,249,76 |
| /settings/security/password | 8 | button 12,30,64,64 · Показать пароль 286,353,24,24 · button 286,353,24,24 · Показать пароль 286,439,24,24 |
| /settings/security/email | 4 | button 12,30,64,64 · Показать пароль 286,453,24,24 · button 286,453,24,24 · button 102,730,187,56 |
| /settings/security/verification | 4 | button 12,30,64,64 · button 102,436,187,56 · button 85,512,220,31 · button 85,512,220,31 |
| /tutorial/creative | 1 | button 24,32,42,44 |
| /trial/difficulty | 4 | button 34,32,42,44 · button 63,381,264,56 · button 63,461,264,56 · button 63,541,264,56 |
| /trial/lesson-01 | 1 | button 24,32,42,44 |
| /trial/lesson-02 | 1 | button 24,32,42,44 |
| /trial/lesson-03 | 2 | button 24,32,42,44 · button 72,767,246,56 |
| /trial/submit-answer | 3 | button 24,32,42,44 · button 26,653,42,44 · button 321,653,42,44 |
| /tutorial/lesson-completion | 3 | button 24,32,42,44 · button 56,412,42,44 · button 293,400,42,44 |
| /tutorial/restart | 3 | button 25,32,42,44 · button 27,212,42,44 · button 322,212,42,44 |
| /tutorial/popup | 2 | button 26,158,42,44 · button 321,158,42,44 |
| /popup/default | 0 | — |
| /loading | 0 | — |
| /loading/payment | 0 | — |

Всего интерактивных узлов: 123.

## Известные расхождения

1. **Лампочка `310:4298` и скрепка `124:2411` не отрисованы** на Trial-экранах.
   Узлы есть в снапшоте, но не резолвятся в живом файле Figma:
   `getNodeByIdAsync` и `root.findOne` возвращают node not found даже после
   `loadAllPagesAsync`. Места: `lib/features/tutorial/trial_lesson_screen.dart`,
   `tutorial_creative_screen.dart`, `submit_answer_screen.dart`.
   Статус: **открытое решение** — экспорт через плагин либо временная подмена
   Material-глифами.
2. **Состояние выбора тарифа** отсутствует и в самом файле: у
   `Card/Subscription01..03` нет варианта selected, поэтому в коде его нет
   (`lib/design_system/molecules/plan_card.dart`). Это задача дизайна, а не
   верстки.

## Исправлено и подтверждено нативом

| Расхождение | Было | Стало |
|---|---|---|
| Статус строки платежа (604:1849) | фиксированный x=180 | 192/176/231/176/176 по строкам |
| Ширина фич карточки тарифа (604:1740) | одна колонка 190 | 63/185/112/120 по пунктам |
| Дрейф текстовых боксов | +5/+7/−34 px | 0 (боксы из фреймов) |
| Тень/плотность на web | кнопки 48 px | 56 px (`VisualDensity.standard`) |
| Марка wordmark, глаз пароля | отсутствовали/материал | экспортированы из Figma |

| TextLink «Забыли пароль?» | без подчёркивания везде | подчёркнута там, где фрейм её рисует (227:1974, 227:2064, 519:3690; 229:2677 — нет) |
| Плашка цены на /settings/subscription | текст без плашки | 167×40 r14 (616:1337), цены 18/16 |
| Полоса поверх даты списания | зелёная 104×10 | убрана: у 519:3203 пустой fills |
| Подписи под узлами /home | постоянные блоки, наезжали на карту | убраны: рендер 660:1549 их не показывает, тап даёт сообщение |
| Баннер /home | одна строка, текст обрезан | две строки 250×48, как во фрейме |
| Путь карты /home | растянут 591×443 | 390×372 без масштаба (координаты уже в SVG) |

| Значение в поле входа/регистрации | чёрное | 	ext/secondary #1A4C3A (229:2269 Filled) |
| Фокусная рамка поля | strokeAlignCenter | strokeAlignInside (227:2149, 465:6106) |
| Input/Default (регистрация) | 18/24 Semi Bold ls .2 | 18/25.2 Bold ls 0 (602:1104) |
| Input/Settings (программа/личные) | свой TextField, 272x54 r16 | два вида атома: 272x51 r16 слева (личные) и 268x52 r0 по центру (программа), 16/22.4 |
| Карточка уровня | r4 | r20 (509:3079) |
| Подзаголовок Program | Onest 32/40 чёрный, обрезан | Inter 24/32 зелёный (509:3083), две строки целиком |
| Подзаголовок Difficulty | 18/24 Semi Bold, обрезан | 16/24 Regular (509:3111) |
| Launch | зазоры 63.54/61.4 из рендера текста | блоки 98/450/601, текст в боксе 87 |
| Wordmark на /sign-up | зажат 296 | 304 через OverflowBox |
| Шеврон «назад» в auth | 3 px | 2 px (227:1974), settings/tutorial остались 3 |
| /auth-error | шеврон поверх wordmark | шеврона нет, как во фрейме 227:2013 |

| Шапка настроек | блок скопирован в 10 экранов | организм SettingsHeader; change/completed получили шапку |
| Loading / Payment | без заголовка, спиннер из 4 полос и 4 квадратов | заголовок 649:3208 и 8 лучей компонента 645:1302 |
| История платежей | статусы чёрные, карточки r16 | статусные цвета (green/red), квадратные карточки 604:1849 |
| Смена/завершение подписки | без кнопки «назад» | шапка с back по фреймам 604:1740, 300:4150 |

| Trial / Submit Answer | без скрепки, хотя коуч-марк просит её нажать | скрепка 67x65 на 305/762 (485:7008) |
| Creative lesson | фиксированный 844 в скролле, 4-й скриншот недостижим | высота 866, страница скроллится на 22 px |
