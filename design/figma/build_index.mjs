// Builds design/figma/INDEX.md from the raw snapshot.
// Run: node design/figma/build_index.mjs
import { readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const raw = join(here, 'raw');
const files = readdirSync(raw);

const globals = JSON.parse(readFileSync(join(raw, 'saymo.globals.json'), 'utf8'));
const readValue = (v) => {
  const first = v.values[Object.keys(v.values)[0]];
  if (!first) return '?';
  if (first.color) return first.color;
  if (first.alias) return '→ ' + first.alias;
  return String(first.value);
};

const collections = new Map();
for (const v of globals.variables) {
  if (!collections.has(v.collection)) collections.set(v.collection, []);
  collections.get(v.collection).push(v);
}

const pages = files
  .filter((f) => f.startsWith('saymo.page-'))
  .map((f) => JSON.parse(readFileSync(join(raw, f), 'utf8')));

const PRIMARY_PAGE = 'Page 2';
const screens = [];
const archived = [];
const sets = [];
const loose = [];
for (const page of pages) {
  for (const n of page.nodes) {
    if (n.type === 'FRAME' && n.w === 390 && n.h === 844) {
      (page.meta.pageName === PRIMARY_PAGE ? screens : archived).push({ page: page.meta.pageName, ...n });
    } else if (n.type === 'COMPONENT_SET') {
      sets.push({ page: page.meta.pageName, ...n });
    } else if (n.type === 'COMPONENT') {
      loose.push({ page: page.meta.pageName, ...n });
    }
  }
}

const implemented = new Set(
  readdirSync(join(here, '..', '..', 'lib', 'features'), { withFileTypes: true })
    .filter((d) => d.isDirectory())
    .map((d) => d.name),
);

const lines = [];
lines.push('# Дизайн SayMo — индекс снапшота');
lines.push('');
lines.push(`Файл: \`${globals.meta.fileName}\` · key \`${globals.meta.fileKey}\` · снято ${globals.meta.exportedAt}`);
lines.push(`Версия формата: ${globals.meta.version}. Источник: CDP → Plugin API (см. README).`);
lines.push('');
lines.push('## Числа');
lines.push('');
lines.push(`| | |`);
lines.push(`|---|---|`);
lines.push(`| Переменные | ${globals.variables.length} в ${globals.collections.length} коллекциях |`);
lines.push(`| Стили | ${globals.styles.length} |`);
lines.push(`| Компоненты | ${globals.components.length}, из них наборов ${sets.length} |`);
lines.push(`| Экраны (390×844) | ${screens.length} |`);
lines.push(`| Страницы | ${pages.map((p) => `${p.meta.pageName} (${p.nodes.length})`).join(', ')} |`);
lines.push('');
lines.push('## Токены');
for (const [name, vars] of collections) {
  const col = globals.collections.find((c) => c.name === name);
  lines.push('');
  lines.push(`### ${name} — modes: ${col ? col.modes.map((m) => m.name).join(', ') : '?'}`);
  lines.push('');
  lines.push('| Переменная | Тип | Значение |');
  lines.push('|---|---|---|');
  for (const v of vars) lines.push(`| \`${v.name}\` | ${v.type} | ${readValue(v)} |`);
}
lines.push('');
lines.push('## Компоненты (наборы)');
lines.push('');
lines.push('| Набор | Варианты | Размер | Страница | node-id |');
lines.push('|---|---|---|---|---|');
for (const s of sets.sort((a, b) => a.name.localeCompare(b.name))) {
  const variants = s.variants ? Object.entries(s.variants).map(([k, v]) => `${k}: ${v.type}`).join(', ') : '';
  lines.push(`| ${s.name} | ${variants || '—'} | ${Math.round(s.w)}×${Math.round(s.h)} | ${s.page} | \`${s.id}\` |`);
}
if (loose.length) {
  lines.push('');
  lines.push('## Одиночные компоненты');
  lines.push('');
  for (const c of loose) lines.push(`- ${c.name} — \`${c.id}\` (${c.page})`);
}
lines.push('');
lines.push('## Экраны');
lines.push('');
lines.push(`Только \`${PRIMARY_PAGE}\`. Одинаковые имена — состояния одного экрана, а не разные экраны.`);
lines.push('');
lines.push('| Экран | node-id | Слоёв | Фича во Flutter |');
lines.push('|---|---|---|---|');
for (const s of screens) {
  const feature = s.name.toLowerCase().split(/[\s/]+/)[0];
  lines.push(`| ${s.name} | \`${s.id}\` | ${s.children ? s.children.length : 0} | ${implemented.has(feature) ? 'есть каталог' : '—'} |`);
}
lines.push('');
lines.push(`Архив на других страницах: ${archived.length} фреймов 390×844 — не верстать, это старые итерации.`);
lines.push('');
lines.push('## Читать это так');
lines.push('');
lines.push('- `figma_tokens.dart` собирается из раздела «Токены» один в один; расхождение — ошибка.');
lines.push('- Набор компонентов → либо атом, либо молекула. Решает состав, а не имя.');
lines.push('- 390×844 — экран; всё остальное на странице — материал для системы.');
lines.push('- Пустая колонка «Фича во Flutter» = экран ещё не начат.');

writeFileSync(join(here, 'INDEX.md'), lines.join('\n') + '\n');
console.log(`INDEX.md: ${screens.length} screens, ${sets.length} component sets, ${globals.variables.length} variables`);
