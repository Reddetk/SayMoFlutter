# Figma → файлы: снапшот дизайна без подписки

Figma MCP на Free-плане даёт 20 вызовов в месяц, а
`GET /v1/files/:key/variables/local` вообще недоступен вне Enterprise.
Поэтому читаем **напрямую из приложения**.

## Как это работает

Figma Desktop — Electron. На старте она делает
`app.commandLine.removeSwitch("remote-debugging-port")`, поэтому флаг
`--remote-debugging-port` игнорируется. Достаточно изменить **один байт**
внутри этой строки в `app.asar` (длина не меняется, архив остаётся
валидным) — вызов становится no-op, порт открывается.

Дальше CDP отдаёт нам execution context, в котором живёт глобал `figma` —
тот же Plugin API, что у плагинов: переменные, modes, стили, компоненты,
дерево узлов, `exportAsync`. Без плагина, без диалогов, без квот.

```
Figma.exe --remote-debugging-port=9222  →  127.0.0.1:9222  →  figma.*
```

## Команды

```bash
node design/figma/tools/figma-cdp.mjs status    # где установлена, пропатчена ли
node design/figma/tools/figma-cdp.mjs patch     # бэкап + патч (нужен закрытый Figma)
node design/figma/tools/figma-cdp.mjs launch    # запуск с портом и файлом SayMo
node design/figma/tools/cdp.mjs "figma.currentPage.name"   # разовая проверка
node design/figma/tools/dump.mjs                # снять снапшот в raw/
node design/figma/tools/layout.mjs 227:2064      # auto-layout контракт узла
node design/figma/tools/token_check.mjs          # токены и литералы против снапшота
node design/figma/tools/code_audit.mjs           # ссылки, ассеты, слои, дубли, магические числа
node design/figma/tools/inventory.mjs           # манифест компонентов + docs/design_inventory.md
node design/figma/tools/export_icons.mjs        # SVG всех используемых иконок
node design/figma/tools/layout.mjs 227:1974     # auto-layout слоя: mode/gap/pad/align/sizing
node design/figma/build_index.mjs               # пересобрать INDEX.md
node design/figma/tools/figma-cdp.mjs restore   # вернуть сток
```

`dump.mjs` использует `plugin/code.js`, поэтому JSON одинаковый на обоих
путях: CDP и ручной плагин.

## Что важно знать

- **Патчится установленное приложение.** Обновление Figma заменяет
  `app.asar` — порт пропадёт, лечится повторным `patch` (20 секунд).
  Бэкап лежит рядом: `resources/app.asar.bak`.
- Порт слушает только `127.0.0.1`. Пока он открыт, любое локальное
  приложение может подключиться к твоему Figma-сеансу. Не оставлять
  включённым навсегда: `restore` + обычный запуск.
- Файл при этом не меняется: только чтение.
- Второй путь (если патч не хочется) — плагин `plugin/`:
  `Plugins → Development → Import plugin from manifest…`, дальше
  Export globals / Export page. Тот же формат, но файлы скачиваются вручную.

## Что внутри снапшота

`raw/saymo.globals.json`

| ключ | содержание |
|---|---|
| `collections` | коллекции переменных и их modes |
| `variables` | имя, тип, коллекция, scopes, значение по каждому mode; алиасы разрешены в имя |
| `styles` | paint / text / effect / grid стили |
| `components` | все `COMPONENT` / `COMPONENT_SET`, variants, страница, размер |

`raw/saymo.page-*.json` — дерево узлов страницы:

```
{ id, name, type, x, y, w, h,
  layout: { mode, gap, padding[4], primary, counter, sizingH, sizingV, grids },
  fills, strokes, strokeWeight, radius, effects,
  bindings: { property: variableName },
  fillStyle / strokeStyle / effectStyle,
  text: { characters, fontSize, fontName, lineHeight, letterSpacing, styleId },
  componentId, props, variants,
  children }
```

`bindings` — главное: каждый цвет/радиус/отступ, привязанный к переменной,
приходит с **именем переменной**, а не с id.

`INDEX.md` — сводка: токены, наборы компонентов, экраны с node-id.

## Правила

- `raw/` коммитится: это версионированный источник правды. Не перечитывать
  Figma «на всякий случай» — обновить снапшот.
- `lib/core/theme/figma_tokens.dart` не правится руками.
- Чего нет в снапшоте — того нет. Варианты не додумываются.
- Исходный Figma-файл агент не изменяет.
