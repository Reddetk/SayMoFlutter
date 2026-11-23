# Иконки `lightbulb` и `paper_clip`: путь экспорта найден

Изначально эти два глифа не доставались через CDP: `getNodeByIdAsync`,
`root.findOne` и обход по имени возвращали `null`, хотя снапшот их видит.
Вывод «CDP исчерпан» оказался неверным — не хватало контекста страницы.

## Что сработало

В консоли вкладки Figma (`figma_eval.mjs`) `figma` доступен как плагинный API,
и у узла работает `exportAsync({format: 'SVG'})`. Достаточно было взять узел
по id и экспортировать его, а не искать через async-варианты:

```
const n = figma.getNodeById('310:4298');
const bytes = await n.exportAsync({format: 'SVG'});   // 704 байта
```

Скрипт: `D:\tmp\temp\opencode\pw\export_svg.mjs` (по паре `<nodeId> <файл>`).
Так же выгружены `paper_clip` (`485:6762`, 63×63, stroke 3), `photo`
(`32:215`) и `close_square` (`33:446`).

## Что теперь в репозитории

| Файл | Узел | Использование |
|---|---|---|
| `assets/icons/lightbulb.svg` | `310:4298` | `AppIconKind.lightbulb`, 44×44 на 322/32 |
| `assets/icons/paper_clip.svg` | `485:6762` | `AppIconKind.paperClip`, 63×63 в круге 67×65 на 305/762 |
| `assets/icons/photo.svg` | `32:215` | `AppIconKind.photo`, 44×44 в слотах попапа 264 |
| `assets/icons/close_square.svg` | `33:446` | `AppIconKind.closeSquare`, 44×44 в белом круге 64 |

Цвета приведены к `currentColor`, оба новых файла записаны в
`AppAssets.all` и в манифест `design/figma/derived/components.json`
(как `manual`, с пометкой об экспорте из живого файла).

Подмены Material-глифами больше нет: `LessonHintButton` и
`LessonAttachButton` рисуют собственные SVG файла.
