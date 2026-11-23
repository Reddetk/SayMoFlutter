# Userflow SayMo — черновик по фреймам и коду

Статус: черновик. Источник последовательности — **имена и вложенность фреймов**
Page 2 и маршруты приложения. Прототипных связей в снапшоте нет: в
`design/figma/raw/*.json` ноль узлов с `reactions`, поэтому переходы ниже
выведены из названий фреймов и из того, что уже собрано в `lib/main.dart`.

## Что нужно для полного userflow

1. **Ссылки прототипа Figma.** Снапшот их не содержит: `dump.mjs` не пишет
   `reactions`. Нужен либо патч дампа (добавить `node.reactions`), либо ручной
   список переходов.
2. **Репозиторий `saymo-documentation`.** Локально его нет (`D:\Program\`:
   `SayMo`, `sayMoDev/identy-service`, `SayMoFlutter`, `saymo_design`), по
   анонимному GitHub API он не читается — нужен доступ.

## Ветка AUTH (собрана, проверена нативом)

```
Launch Screen (227:1922, 310:4644/4697/4826 — 4 варианта, в коде один)
   │ «Вход»
   ▼
Auth / Sign In (227:1974)
   ├─ «Забыли пароль?» → Auth / Forgot Password (227:2064)
   │        └─ «Отправить код» → Auth / Verification Code (229:2677 / 227:2053)
   │                 └─ код принят → Auth / Reset Password (227:2077)
   │                          └─ «Сохранить» → Home
   ├─ «Вход» (ошибка) → Auth / Error (227:2013)
   └─ «Войти через Google» → Home
Auth / Sign Up (229:2624)
   └─ роль (Пациент/Родственник) → Home / New User (660:1549)
```

## Ветка HOME

```
Home / New User (660:1549) — карта занятий, баннер «выберите тариф»
   ├─ баннер → Subscription / Change (604:1740)
   └─ узел занятия → Lesson (701:1122) → Trial / Lesson 01 (531:1205)
                                   └─ Submit Answer (485:6999) → Lesson Completion (485:6878)
                                   └─ Difficulty selection (509:756)
Home (784:2739) / Home / Offline (660:1697) / Home / Subscription Expired (660:1364)
   └─ More (251:3031) → Settings (268:3146)
```

## Ветка SETTINGS

```
Settings (268:3146)
   ├─ Личные данные → Settings / Personal information (509:2937)
   │        └─ «Редактировать» → тот же экран в режиме Edit (509:2973) → «Сохранить»
   ├─ Программа → Settings / Program (509:3052)
   │        └─ «Изменить» → Settings / Program / Difficulty Level (509:3084) → «Подтвердить»
   ├─ Безопасность → Settings / Security (519:3205)
   │        ├─ «Изменить email» → Security / Email (519:3275) → «Подтвердить»
   │        └─ «Изменить пароль» → Security / Password (519:3237) → Verification Code (519:3690)
   └─ Подписка → Settings / Subscription (519:3161)
            ├─ «Сменить тариф» → Subscription / Change (604:1740)
            │        ├─ Upgrade → Upgrade / Updated (604:1938)
            │        └─ Downgrade → (519:3600)
            ├─ «История платежей» → Payment History (604:1849)
            └─ «Отменить подписку» → Subscription / Completed (300:4150)
```

## Ветка TUTORIAL / TRIAL

```
Trial / Difficulty selection (509:756)
Trial / Lesson 01–03 (531:1205, 531:1295, 509:911)
Tutorial / Creative Lesson (509:860)
Tutorial / Submit Answer (485:6999) → Lesson Completion (485:6878)
Tutorial / Restart Tutorial (485:7026)
Overlay: Popup / Tutorial (485:6974), Popup / Default (604:1619)
```

## Состояния вне потока

- `Loading` (645:1163) и `Loading / Payment` (649:3208) — загрузка/оплата.
- `Subscription / Choise` (268:3725), `Регистрация 2` (229:2661) — не сверстаны.

## Что дальше

1. Добавить в `dump.mjs` запись `reactions` и переснять снапшот — тогда
   переходы станут данными, а не выводом из имён.
2. Пока их нет — закрепить порядок тестом-картой: `test/userflow_test.dart`,
   который сверяет маршруты `main.dart` с этим документом тремя правилами:
   каждый шаг имеет маршрут, каждый маршрут упомянут в userflow, переходы идут
   только «вперёд» по ветке.
