# Импорт векторов из Figma (марка wordmark + глаз пароля)

Ветка: `feat/text-box-height`
Дата: 2026-11-23

## Цель

Закрыть два видимых расхождения «точь-в-точь»: марка `Exclude` в wordmark не
рисовалась вообще, а глаз пароля подменялся глифом Material Icons.

## Что сделано

1. **CDP поднят.** Пропатченный экземпляр был в
   `C:\ProgramData\user\Figma\app-126.12.7`, но запущенный Figma — из
   `C:\Users\user\AppData\Local\Figma\app-126.12.7`, а он был **не** пропатчен,
   поэтому порт 9222 не открывался: `launch` поднимал уже работающий процесс без
   флага `--remote-debugging-port`. Проверено: `embark status` с
   `FIGMA_ROOT=Local` → `patched: false, stockString: true`.
2. Патч применён к рабочему экземпляру: `FIGMA_ROOT=Local node
   design/figma/tools/figma-cdp.mjs patch` → `patched: true`,
   бэкап `app.asar.bak` рядом. Затем Figma перезапущена, порт 9222 ответил
   `Chrome/152.0.7977.169`.
3. Новый инструмент [export_nodes.mjs](D:/Program/SayMoFlutter/design/figma/tools/export_nodes.mjs)
   — экспорт произвольных узлов по id в `assets/icons`, без манифеста:
   `node design/figma/tools/export_nodes.mjs 446:5597:wordmark_mark`.
4. Выгружено:
   - `assets/icons/wordmark_mark.svg` — `Exclude`, 58×51, `currentColor`;
   - `assets/icons/visibility_off.svg` — глаз из `Input/Password` (228:2177);
   - `assets/icons/visibility.svg` — глаз в раскрытом состоянии (229:2283),
     он тоже есть в файле, поэтому больше не выдумывается.
5. `AuthIntro`: марка кладётся поверх текста в `Stack` по экспортированным
   координатам +122,+9 внутри бокса 304×67.
6. `PasswordField`: `SvgPicture.asset` вместо `Icon`, цвет — `colorTextSecondary`.
7. `inventory.mjs`: три новых файла внесены в список ассетов с источником
   `node` (не `component`, потому что экспорт шёл по id, а не драйвером
   манифеста); манифест перегенерирован, `design_inventory_test` расширен на
   `source == 'node'`.

## Доказательства

- `dart analyze lib` — 0 issues; `flutter test` — **133 теста** зелёные.
- Тесты до кода: `auth_intro_test` («wordmark carries the exported mark»:
  размер 58×51 и смещение 122/9) и `password_field_test` («toggle paints the
  exported eye, not a Material glyph») сначала падали — `Icon` был найден,
  `SvgPicture` отсутствовал.
- Нативно: [sign-in.png](qa/auth-sign-in/sign-in.png) — марка на месте (между
  `SAY` и `MO.`, с наложением на `M`), глаз — выгруженный SVG.

## Осталось

- Марка на Launch Screen — там другой логотип (`saymo_launch_logo.svg`, 336×288),
  он уже был выгружен раньше и рисуется как есть.
- Патч стоит на рабочем экземпляре Figma; обновление приложения его сбросит,
  повторять `patch` (как и для ProgramData-копии).
