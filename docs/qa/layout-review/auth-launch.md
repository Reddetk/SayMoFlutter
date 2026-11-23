# Layout review: auth, launch, loading

Аудит вёрстки по группам `lib/features/auth`, `lib/features/launch`,
`lib/features/loading`. Только чтение: ни один файл приложения не менялся.

Оракул — `design/figma/raw/saymo.page-page-2.json` (кадры 227:1974, 229:2624,
227:2013, 227:2064, 227:2077, 227:2053, 227:1922, 645:1163, 649:3208) через
`node design/figma/tools/layout.mjs <id>`; сверка с `docs/qa/parity.md`,
`docs/qa/autolayout-verification.md`, `docs/qa/ux-audit.md`.

Проверялось: абсолютные блоки, дублирование композиции, целостность
(наложения/обрезка/выход за 390×844/нерастущий текст/фиксированные высоты),
анимации, предлагаемое auto-layout.

## Сводка по группе

| Экран | Абсолютные блоки | Вердикт |
|---|---|---|
| Sign In | контент — Column; шеврон — `Positioned`-оверлей | структура верная, дублируется 6× |
| Sign Up | то же | структура верная, wordmark выходит за колонку на 4 px |
| Auth Error | контент — Column; абсолютных оверлеев нет | нет шеврона (по фрейму), тупик без возврата |
| Forgot Password | контент — Column; шеврон — оверлей | структура верная |
| Reset Password | контент — Column (left-anchored); шеврон — оверлей | не центрируется при ширине > 390 |
| Verification Code | контент — Column (left-anchored); шеврон — оверлей | не центрируется; высота заголовка не зафиксирована |
| Launch | **всё три блока — `Positioned`**, контент | контент должен стать Column |
| Loading | спиннер — `Positioned` по фрейму | на ширине > 390 уезжает влево; нет подписи payment |

В штатном рендере 390×844 ни один блок не выходит за кадр (проверено по
координатам снапшота и по `docs/qa/parity.md:9-14`).

---

## Sign In — `lib/features/auth/sign_in_screen.dart`

| Критерий | Находка | Файл:строка |
|---|---|---|
| 1. Абсолютные блоки | Контент уже `Column` (`AuthIntro` + `xxxl` + `SignInForm`), не `Positioned`. Абсолютен только шеврон (плавающий оверлей — может остаться `Positioned`, но должен жить в общем auth-каркасе) | `sign_in_screen.dart:38-46`, шеврон `:50` |
| 1. Верх контента | Верх задан `Padding(top: 94)`, а не отступом внутри каркаса: при переносе в организм число переедет | `sign_in_screen.dart:16,35` |
| 2. Дублирование | Градиент с зашитым стопом `0.471` — 1 из 6 копий (см. таблицу дублей) | `sign_in_screen.dart:24-29` |
| 2. Дублирование | `Positioned(left: 34, top: 32)` шеврона + `AppIconKind.chevronLeftThin` — 1 из 5 копий | `sign_in_screen.dart:17-18,50` |
| 3. Целостность | Шеврон — второй ребёнок `Stack` поверх `SingleChildScrollView`: при открытой клавиатуре контент уезжает под шеврон без подложки | `sign_in_screen.dart:31-51` |
| 3. Целостность | Заголовок `maxLines: 1, softWrap: false` в боксе 31 при строке h2 = 40: буквы рисуются за боксом, при системном увеличении шрифта наезжают на wordmark/форму | `auth_intro.dart:72-74`, `app_text.dart:56-65`, `sign_in_screen.dart:39` |
| 3. Целостность | Нет `SafeArea`: шеврон на y=32 окажется под статус-баром на устройстве с вырезом | `sign_in_screen.dart:21-31`, `ux-audit.md:104` |
| 3. Целостность | Лейбл кнопки Google — одна строка с `overflow: visible` в 318-й колонке (258 px текста в 254 px боксе): запас 4 px, при дрейфе метрик выйдет из колонки | `sign_in_form.dart:77-82`, `app_button.dart:27-31` |
| 4. Анимация | Нет своей анимации; переход — дефолтный `MaterialPageRoute` (тема без `pageTransitionsTheme`) | `main.dart:241-247`, `app_theme.dart:13-24` |
| 4. Анимация | Есть только 150 ms смена цвета кнопки; ripple выключен, нажатие не масштабируется | `app_button.dart:47,56`, `app_button_policy.dart:11` |

## Sign Up — `lib/features/auth/sign_up_screen.dart`

| Критерий | Находка | Файл:строка |
|---|---|---|
| 1. Абсолютные блоки | Контент — `Column` (`AuthIntro` без `titleBoxHeight` + `xxxl` + `SignUpForm`); абсолютен только шеврон | `sign_up_screen.dart:41-49`, `:53` |
| 2. Дублирование | Тот же каркас, что у Sign In (градиент/скролл/Align/Stack), отличаются только ширина, верх и форма | `sign_up_screen.dart:24-56` |
| 3. Целостность | Wordmark 304 px в колонке 296 px: `OverflowBox` намеренно выпускает по 4 px с каждой стороны. В кадре это безопасно (47→43), но любой будущий `ClipRect`/`RepaintBoundary`-клип обрежет марку | `auth_intro.dart:37-49`, `sign_up_screen.dart:18` |
| 3. Целостность | `_formWidth = 290` для инпутов и `_roleWidth = 180` для ролей — два зашитых числа вместо токена ширины формы (в остальных формах 289) | `sign_up_form.dart:77-79` |
| 3. Целостность | Заголовок без `boxHeight`: высота title = 40 (натуральная строка). Ряды держатся на 319/625/705 только пока метрики Onest совпадают с экспортом | `sign_up_screen.dart:42`, `docs/qa/autolayout-verification.md:56` |
| 3. Целостность | Нет `SafeArea`, шеврон на y=32 | `sign_up_screen.dart:24-34` |
| 4. Анимация | Нет; выбор роли — мгновенный callback без состояния выбора | `sign_up_form.dart:61-72` |

## Auth Error — `lib/features/auth/auth_error_screen.dart`

| Критерий | Находка | Файл:строка |
|---|---|---|
| 1. Абсолютные блоки | Абсолютных блоков нет вообще; контент — `Column` (`AuthIntro(titleBoxHeight: 31)` + `xxxl` + `SignInForm` с ошибками) | `auth_error_screen.dart:48-60` |
| 1. Верх контента | `_contentTop = 61.5` — единственное дробное значение в группе; при унификации каркаса верх обязан остаться параметром, а не общей константой | `auth_error_screen.dart:29,45` |
| 2. Дублирование | Каркас скопирован с Sign In минус шеврон; форма переиспользована (`SignInForm` с `emailError/passwordError`) — это правильно | `auth_error_screen.dart:51-59` |
| 3. Целостность | Шеврона нет по фрейму, но экран — тупик: назад можно только отправив форму | `parity.md:87`, `main.dart:93,282-288` |
| 3. Целостность | Текст ошибки расширяет поле на `errorGap + line` (8 + 24) без анимации: остальная колонка прыгает вниз на 32 px | `app_text_field.dart:131-139`, `app_input_policy.dart:93` |
| 4. Анимация | Кандидат на `AnimatedSize`/`AnimatedSwitcher` для появления ошибки и на «встряхивание» формы при повторной ошибке — статика не меняется | `app_text_field.dart:131-139` |

## Forgot Password — `lib/features/auth/forgot_password_screen.dart`

| Критерий | Находка | Файл:строка |
|---|---|---|
| 1. Абсолютные блоки | Контент — `Column`; абсолютен только шеврон | `forgot_password_screen.dart:40-48`, `:52` |
| 2. Дублирование | Заголовок собран вручную (`AppText` h2 с `boxHeight: 74`) вместо `AuthIntro`/title-варианта — 1 из 3 ручных сборок | `forgot_password_screen.dart:41-42` |
| 2. Дублирование | Поле email с иконкой `message_alt_fill` — копия из `SignInForm` (иконка, 24 px, `colorFilter`, hint) | `forgot_password_form.dart:28-41` vs `sign_in_form.dart:42-56` |
| 3. Целостность | Бокс заголовка 74 при строке 40 = 34 px мёртвой высоты; при переносе на 2 строки (80) текст выйдет за бокс, но 128-й гэп это поглощает | `forgot_password_screen.dart:42-43` |
| 3. Целостность | Поле 289 внутри колонки 320 (`Align.topCenter`) — центрируется корректно (35+15.5), но число 289 не токен | `forgot_password_form.dart:48`, `forgot_password_screen.dart:18` |
| 4. Анимация | Нет; переходы — дефолтные | `main.dart:84-87` |

## Reset Password — `lib/features/auth/reset_password_screen.dart`

| Критерий | Находка | Файл:строка |
|---|---|---|
| 1. Абсолютные блоки | Контент — `Column`, но прижат `Align(topLeft)` + `Padding(left: 38)`; шеврон — оверлей | `reset_password_screen.dart:39-54`, `:56` |
| 3. Целостность | `Align.topLeft` вместо `topCenter`: при ширине > 390 (планшет/веб, `FigmaViewport` выше 390 ничего не масштабирует) колонка остаётся на x=38, а не по центру | `reset_password_screen.dart:39-40`, `figma_viewport.dart:26` |
| 3. Целостность | `_titleBox = 150` при 3 строках × 40 = 120: 30 px мёртвой высоты; 4-я строка (160) уже не влезет и наедет на 96-й гэп | `reset_password_screen.dart:22,44-46` |
| 2. Дублирование | Ручная сборка заголовка (`AppText` + `boxHeight`) — 2 из 3 | `reset_password_screen.dart:44-45` |
| 2. Дублирование | Два одинаковых `PasswordField` (hint «Новый пароль» в обоих) — форма уже вынесена, но `_formWidth = 289` снова зашита | `reset_password_form.dart:27-44` |
| 4. Анимация | Нет; после «Сохранить» экран ведёт на `/sign-in` без перехода-подтверждения | `main.dart:88-92` |

## Verification Code — `lib/features/auth/verification_code_screen.dart`

| Критерий | Находка | Файл:строка |
|---|---|---|
| 1. Абсолютные блоки | Контент — `Column`, прижат `Align(topLeft)` + `Padding(left: 19)`; шеврон — оверлей | `verification_code_screen.dart:38-53`, `:55` |
| 3. Целостность | Та же left-anchor проблема при ширине > 390 | `verification_code_screen.dart:38-39` |
| 3. Целостность | Заголовок **без** `boxHeight` и без `maxLines`: 3 строки × 40 = 120 держатся только метриками шрифта. 4 строки сдвинут форму на +40 (обрезать нечему, но ряды уедут) | `verification_code_screen.dart:43-45`, `autolayout-verification.md:61-63` |
| 3. Целостность | Жёсткий перенос `'Введите код, \n...'` (с пробелом перед `\n`, как в экспорте) — перевод строки 1 не подлежит вёрстке при смене копирайта/локали | `verification_code_screen.dart:17` |
| 2. Дублирование | Ручная сборка заголовка — 3 из 3; ссылка «Отправить код повторно» — `TextLink` с `ml` (20) вместо общего блока действий | `verification_code_form.dart:44-49` |
| 4. Анимация | Нет; «Отправить код повторно» даёт снекбар без состояния таймера/дизейбла | `main.dart:82` |

## Launch — `lib/features/launch/launch_screen.dart`

| Критерий | Находка | Файл:строка |
|---|---|---|
| 1. Абсолютные блоки | **Все три блока контента абсолютны**: логотип `Positioned(27, 98)`, описание `Positioned(65, 450)` в боксе 259×87, действия `Positioned(51, 601)` в 287. Это не оверлеи — это контент, он должен быть `Column` | `launch_screen.dart:55-69` |
| 1. Кадр | Жёсткий `SizedBox(390 × 844)` внутри `Align(topCenter)`; выше 390 кадр не растягивается, ниже — масштабируется `FigmaViewport` | `launch_screen.dart:50-51`, `figma_viewport.dart:26-45` |
| 3. Целостность | Описание обрезано: бокс 87 при 4 строках × 22.4 = 89.6 + `ClipRect` → нижняя строка («после инсульта и травм головы») режется на 2.6 px; при других метриках Inter обрежется больше | `launch_screen.dart:52-63`, `app_typography.dart:9,35-38` |
| 3. Целостность | Текст «не растёт»: фикс. высота + `ClipRect` + жёсткие `\n` (включая пробел в начале 4-й строки из экспорта). Локализация невозможна | `launch_screen.dart:13-16,59-60` |
| 3. Целостность | Текст и цвета взяты напрямую (`AppTypography.labelMedium`, `AppColors.*`, голый `Text`) в обход `AppText`/`FigmaTokens` — расхождение с контрактом `AGENTS.md` | `launch_screen.dart:43,61-62` |
| 2. Дублирование | `_pending` снекбар внутри экрана дублирует `_pending` из `main.dart`; при штатном маршруте (`home:`) колбэки всегда переданы, ветка мертва | `launch_screen.dart:33-37,66-67` vs `main.dart:43-45,249-254` |
| 2. Дублирование | `LaunchActions` — одна из трёх копий «стопки из двух `AppButton`» | `launch_screen.dart:78-88` |
| 4. Анимация | Нет. Кандидат: fade-in логотипа/описания при старте и press-фидбек кнопок (статика не меняется) | `launch_screen.dart:38-75` |

## Loading — `lib/features/loading/loading_screen.dart`

| Критерий | Находка | Файл:строка |
|---|---|---|
| 1. Абсолютные блоки | Спиннер задан `Positioned(143, 370)` внутри `Stack`. По фрейму он **центрирован** (143+52 = 195 = 390/2, 370+52 = 422 = 844/2) → это контент, ему место в `Center`, а не в `Positioned` | `loading_screen.dart:16-18` |
| 3. Целостность | `SizedBox(390 × 844)` в теле `Scaffold` не работает как кадр: тело даёт жёсткие констрейнты, бокс растягивается, а `Positioned(143, 370)` считается от левого верхнего угла. На 768 ширины спиннер стоит на x=143 вместо 332 | `loading_screen.dart:16-17` |
| 3. Целостность | Флаг `payment` объявлен и **не используется**: подпись кадра 649:3219 «Платеж обрабатывается» (293×32 @49/245, 24/32) не рендерится | `loading_screen.dart:9-10,14-19`; снапшот `649:3219` |
| 3. Целостность | Тест закрепляет неполный кадр: «both loading frames share the layout» проверяет только позицию спиннера и фон | `test/loading_screen_test.dart:34-40` |
| 2. Дублирование | Нет (единственная реализация), но экран не использует общий каркас — и не должен: у него нет ни градиента, ни шеврона | `loading_screen.dart:14-19` |
| 4. Анимация | **Существующая**: 8-сегментный контроллер, 120 ms на сегмент, `active` обходит кольцо. Статичный кадр соответствует экспорту | `app_spinner.dart:22-67` |
| 4. Анимация | Кандидаты: fade-in спиннера и fade-переход на `/loading/payment` (маршрут живёт 2.5 s и уходит `pushReplacement`) | `main.dart:322-350` |

---

## Дублирование композиции

| Что дублируется | Копии | Куда выносить |
|---|---|---|
| Auth-каркас: градиент → `LayoutBuilder` → `SingleChildScrollView` → `ConstrainedBox(minHeight)` → `Align` → `Padding(top)` → `Stack` + шеврон | `sign_in_screen.dart:21-53`, `sign_up_screen.dart:24-56`, `auth_error_screen.dart:32-66`, `forgot_password_screen.dart:24-55`, `reset_password_screen.dart:27-59`, `verification_code_screen.dart:26-58` | `AuthScaffold(width, top, back, child)` — 6 из 8 экранов группы |
| Градиент со зашитым стопом `0.471` | `sign_in:24-29`, `sign_up:27-32`, `auth_error:35-39`, `forgot:27-31`, `reset:30-34`, `verification:29-33` | `AppGradients.auth` (стоп не токен, но должен быть в теме один раз) |
| Шеврон + `Positioned(34, 32)` | `sign_in:50`, `sign_up:53`, `forgot:52`, `reset:56`, `verification:55` | внутри `AuthScaffold` |
| Шапка «wordmark + 64 + заголовок» | `AuthIntro` 3× (`sign_in:39`, `sign_up:42`, `auth_error:49`), ручная сборка 3× (`forgot:41-42`, `reset:44-45`, `verification:43-44`) | `AuthIntro.titleOnly` / параметр `showWordmark` |
| «Стопка из двух кнопок» | `launch_screen.dart:82-87` (гэп `lg`), `sign_in_form.dart:74-83` (гэп `xl`), `sign_up_form.dart:58-73` (гэп `lg`) | `ButtonStack(gap, children)` — 3 копии |
| Email-поле с иконкой `message_alt_fill` | `sign_in_form.dart:42-56`, `forgot_password_form.dart:28-41` | `EmailField` |
| «Форма = фикс. ширина + столбец гэпов 32» с шириной 290/289 | `sign_in_form.dart:39,88`, `sign_up_form.dart:30,78`, `forgot_password_form.dart:28,48`, `reset_password_form.dart:27,44`, `verification_code_form.dart:30,54` | одна константа ширины формы |
| `_pending` снекбар | `launch_screen.dart:33-37`, `main.dart:43-45` | оставить только в `main.dart` |

## Анимации, не меняющие статичный дизайн

1. **Переходы маршрутов.** Сейчас дефолтный `MaterialPageRoute`
   (`main.dart:241-247`), `AppTheme.build` не задаёт `pageTransitionsTheme`
   (`app_theme.dart:13-24`). Одна тема — и вся auth-цепочка получает
   fade-through (`FadeForwardsPageTransitionsBuilder`) вместо платформенного
   сдвига. Пиксели экранов не меняются.
2. **Нажатие кнопки.** Ripple отключён (`app_button.dart:47`), остаётся только
   смена цвета 150 ms (`app_button_policy.dart:11`). `AnimatedScale(0.98)` на
   `WidgetState.pressed` добавляет отклик, дефолтное состояние не трогает.
3. **Появление ошибки.** Текст ошибки расширяет поле на 32 px мгновенно
   (`app_text_field.dart:131-139`) — `AnimatedSize` убирает прыжок макета на
   `/auth-error`.
4. **Фокус поля.** `ListenableBuilder` перекрашивает рамку без анимации
   (`app_text_field.dart:80-122`) — 120 ms `AnimatedContainer` без смены цвета.
5. **Loading.** Спиннер уже анимирован (`app_spinner.dart:24-45`); не хватает
   только fade-in самого спиннера и fade-перехода на `/loading/payment`
   (`main.dart:322-350`).
6. **Launch → Sign In.** `Hero` между логотипом (336×288, `launch_screen.dart:56`)
   и wordmark (304×67, `auth_intro.dart:47`) — разные формы, морф будет
   некрасивым. Лучше общий fade, а не Hero.

---

## Предлагаемая auto-layout структура

### Auth (6 экранов)

```
AuthScaffold(                        // новый организм
  contentWidth: 318,                  // было _contentWidth
  contentTop: AppSpacing.s96 - … ,    // параметр, 94 / 61.5 / 154 / 105 / 104 / 84
  back: true,
  child: Column(mainAxisSize: MainAxisSize.min, children: [
    AuthIntro(title: '…', titleBoxHeight: 31),
    SizedBox(height: AppSpacing.xxxl),          // 64
    SignInForm(…),
  ]),
)
```

Гэпы (из снапшота, в именах токенов):

| Экран | Заголовок → форма | Внутри формы |
|---|---|---|
| Sign In / Auth Error | `AppSpacing.xxxl` (64) | `xl` 32 между полями, `ml` 20 до ссылки, `s96` 96 до кнопок, `xl` 32 между кнопками |
| Sign Up | `AppSpacing.xxxl` (64) | `xl` 32 между полями, `s96` 96 до подписи, `xl` 32 до ролей, `lg` 24 между ролями |
| Forgot Password | `AppSpacing.s128` (128) | `xl` 32 поле → кнопка |
| Reset Password | `AppSpacing.s96` (96) | `xl` 32 между полями, `xl` 32 до кнопки |
| Verification Code | `AppSpacing.s128` (128) | `xl` 32 поле → кнопка, `ml` 20 до ссылки |

`Spacer` не нужен ни на одном auth-экране: контент прижат к верху, нижнее поле
(93 / 83 / 61 / 346 / 265 / 299 px) — часть кадра, а не заполнитель.
`Align` должен быть `topCenter` на всех шести (сейчас `topLeft` на reset и
verification).

### Launch

```
SafeArea → LayoutBuilder → SingleChildScrollView →
  ConstrainedBox(minHeight: viewport.maxHeight) → Align(topCenter) →
    Padding(top: 98) → Column(mainAxisSize: min, children: [
      AppLogo(width: 336.4),
      SizedBox(height: AppSpacing.xxxl),                  // 64 (в кадре 63.54; сдвиг 0.46 px)
      SizedBox(width: 259, child: Text(description)),      // без height и без ClipRect
      SizedBox(height: AppSpacing.xxxl),                   // 64
      SizedBox(width: 287, child: LaunchActions()),
    ])
```

Все три блока центрированы по x=195 (27+168.2, 65+129.5, 51+143.5), поэтому
`crossAxisAlignment.center` воспроизводит левые координаты 27/65/51 с
точностью ≤ 0.5 px. `Spacer` — только если нужно прибить CTA к низу на высоких
экранах: один `Spacer` между описанием и кнопками при 844 равен ровно 64, то
есть статика не меняется, а на 932 кнопки уезжают вниз вместо пустоты снизу.
`ClipRect` и фикс. высоту 87 убрать — они существуют только чтобы повторить
обрезку экспорта.

### Loading

```
Scaffold(backgroundColor: accent,
  body: Stack(children: [
    Center(child: AppSpinner()),                   // 195,422 = центр кадра
    if (payment) Align(alignment: Alignment.topCenter,
      child: Padding(top: 245, child: AppText('Платеж обрабатывается',
        variant: AppTextVariant.h3, textAlign: TextAlign.center))),
  ]))
```

`SizedBox(390 × 844)` убрать (тело и так даёт размер вьюпорта). Подпись payment
не центрируется вместе со спиннером: в кадре она на y=245, спиннер на 370,
группа не центрирована — поэтому подпись остаётся оверлеем сверху, а спиннер
уходит в `Center`.

---

## Приоритеты

**P0 — видимый дефект относительно фрейма**

1. `/loading/payment` не рисует подпись «Платеж обрабатывается» (кадр 649:3219):
   флаг `payment` не используется — `loading_screen.dart:9-17`.
2. Loading на ширине > 390 не центрирует спиннер (`Positioned(143, 370)` от
   левого края тела) — `loading_screen.dart:16-17`.

**P1 — композиция и целостность**

3. Launch: три блока контента абсолютны вместо `Column` — `launch_screen.dart:55-69`.
4. Launch: описание обрезано `ClipRect` на 2.6 px, не растёт, жёсткие `\n` и
   ведущий пробел — `launch_screen.dart:13-16,59-63`.
5. Auth-каркас скопирован 6 раз вместе с градиентом и шевроном —
   `sign_in_screen.dart:21-53` и далее по списку дублей.
6. Reset и Verification не центрируются при ширине > 390 (`Align.topLeft`) —
   `reset_password_screen.dart:39-40`, `verification_code_screen.dart:38-39`.
7. Нет `SafeArea` на 8 экранах: шеврон на y=32 под статус-баром —
   `sign_in_screen.dart:21-31`, `ux-audit.md:104`.

**P2 — хрупкость и повтор**

8. Фикс. боксы заголовков (31/74/150) и `maxLines: 1` не переживают Dynamic
   Type — `auth_intro.dart:72-74`, `reset_password_screen.dart:22`,
   `ux-audit.md:105`.
9. Verification: заголовок без `boxHeight` — форма уезжает на ±40 при дрейфе
   метрик шрифта — `verification_code_screen.dart:43-45`.
10. Дубли: email-поле, стопка кнопок, ширина формы 290/289, `_pending` —
    таблица выше.
11. Анимации: переходы маршрутов, press-фидбек, `AnimatedSize` ошибки —
    `app_theme.dart:13-24`, `app_button.dart:47`, `app_text_field.dart:131-139`.

**P3 — документально зафиксированные ограничения**

12. `/auth-error` без шеврона: по фрейму, но экран-тупик —
    `parity.md:87`, `main.dart:93`.
13. Wordmark на `/sign-up` выходит за колонку на 4 px (по фрейму) —
    `auth_intro.dart:37-49`.
14. Launch использует `AppColors`/голый `Text` вместо `AppText` —
    `launch_screen.dart:61-62`.
