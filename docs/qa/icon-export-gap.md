# Добавка к parity.md: исчерпанные пути экспорта иконок

Проверено три способа достать `lightbulb` (`310:4298`) и `paper_clip`
(`124:2411`) из живого файла Figma через CDP:

1. `figma.getNodeByIdAsync('310:4298')` → `null`.
2. `figma.root.findOne((n) => n.id === '310:4298')` после `loadAllPagesAsync()`
   → `null`.
3. Обход дерева по имени (`name=lightbulb:lightbulb` в `export_nodes.mjs`,
   тот же приём, что в `dump.mjs`: рекурсивный walk по `figma.root.children`)
   → `node not found`.

При этом свежий `dump.mjs` эти же узлы видит в снапшоте: то есть в файле они
есть, а точечный доступ к ним не работает.

**Вывод:** текущий CDP-путь исчерпан. Остаётся экспорт через плагин
`design/figma/plugin` (выделить `Button/Lightbulb` и `Button/Attach`, нажать
экспорт в плагине) либо временная подмена Material-глифами — это решение
пользователя, а не верстки.
