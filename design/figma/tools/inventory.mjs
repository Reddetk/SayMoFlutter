// Builds design/figma/derived/components.json and docs/design_inventory.md
// from the raw snapshot. Offline: no Figma connection needed.
//
//   node design/figma/tools/inventory.mjs
import { readFileSync, writeFileSync, mkdirSync, readdirSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, '..');
const rawDir = join(root, 'raw');
const outDir = join(root, 'derived');
const repo = join(root, '..', '..');

const globals = JSON.parse(readFileSync(join(rawDir, 'saymo.globals.json'), 'utf8'));
const pageFiles = readdirSync(rawDir).filter((f) => f.startsWith('saymo.page-'));
const pages = pageFiles.map((f) => JSON.parse(readFileSync(join(rawDir, f), 'utf8')));

const VECTOR_TYPES = new Set(['VECTOR', 'BOOLEAN_OPERATION', 'ELLIPSE', 'STAR', 'POLYGON', 'LINE']);

// Index every node by id, with a vector count per subtree.
const nodes = new Map();
const subtreeVectors = new Map();
function index(node) {
  nodes.set(node.id, node);
  let count = VECTOR_TYPES.has(node.type) ? 1 : 0;
  for (const child of node.children ?? []) count += index(child);
  subtreeVectors.set(node.id, count);
  return count;
}
for (const page of pages) for (const node of page.nodes) index(node);

// Which components are actually placed on the screens.
const used = new Map();
function walk(node) {
  if (node.type === 'INSTANCE') {
    const key = node.componentId ?? null;
    used.set(key, (used.get(key) ?? 0) + 1);
  }
  for (const child of node.children ?? []) walk(child);
}
for (const page of pages) for (const node of page.nodes) walk(node);

const byId = new Map(globals.components.map((c) => [c.id, c]));
const setById = new Map(globals.components.filter((c) => c.type === 'COMPONENT_SET').map((c) => [c.id, c]));

const slug = (s) =>
  String(s)
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '_')
    .replace(/^_+|_+$/g, '');

const variantOf = (name) => {
  const parts = String(name).split(',');
  const last = parts[parts.length - 1];
  return last.includes('=') ? last.split('=').pop().trim() : null;
};

const CONTROL_PREFIX = /^(Input|Button|Card|Popup|Loading|Payment|Botton Group|Button Group|Component)\b/i;
// Наборы, которые сами являются контролами: их мелкие варианты — части кнопок,
// а не самостоятельные иконки. "Button Group" сюда не входит: у него варианты
// и есть навигационные глифы (Back/Menu/Close).
const CONTROL_SET = /^(Button\/|Botton Group\/|Card\/|Input\/|Popup\/|Loading|Payment)/i;

const components = [];
const orphans = [];

for (const c of globals.components) {
  if (c.type === 'COMPONENT_SET') continue;
  const parentSet = c.componentSetId ? setById.get(c.componentSetId) : null;
  const setId = parentSet ? parentSet.id : null;
  const setName = parentSet ? parentSet.name : null;
  const variant = variantOf(c.name);
  const maxSide = Math.max(c.w, c.h);
  const vec = subtreeVectors.get(c.id) ?? 0;
  const usage = used.get(c.id) ?? 0;
  const displayName = setName && variant ? `${setName} / ${variant}` : c.name;

  let kind = 'unknown';
  if (usage > 0 && maxSide <= 96 && vec > 0 && !CONTROL_SET.test(setName ?? c.name)) kind = 'icon';
  else if (maxSide > 96 && vec > 0 && usage === 0) kind = 'illustration';
  else if (CONTROL_PREFIX.test(setName ?? '') || CONTROL_PREFIX.test(c.name)) kind = 'control';

  let fileSlug;
  if (kind === 'icon') {
    fileSlug = setName && variant ? `${slug(setName)}_${slug(variant)}` : slug(c.name);
  }

  components.push({
    id: c.id,
    name: displayName,
    rawName: c.name,
    kind,
    page: c.page,
    w: Math.round(c.w),
    h: Math.round(c.h),
    setId,
    setName,
    variant,
    usedCount: usage,
    vectorCount: vec,
    assetSlug: fileSlug ?? null,
    asset: fileSlug ? `assets/icons/${fileSlug}.svg` : null,
  });
}

for (const [id, count] of used) {
  if (id === null || !byId.has(id)) orphans.push({ componentId: id, usedCount: count });
}

// Assets that are not produced by this pipeline but live in assets/icons.
const MANUAL = [
  { file: 'assets/icons/linear_menu.svg', source: 'manual', note: 'Linear/Burger-menu-1, cleaned by hand' },
  { file: 'assets/icons/linear_close.svg', source: 'manual', note: 'close, cleaned by hand' },
  { file: 'assets/icons/linear_chevron_left.svg', source: 'manual', note: 'Linear/Chevron-left, cleaned by hand' },
  { file: 'assets/icons/saymo_launch_logo.svg', source: 'branding', note: 'Launch Screen logotype' },
  // Exported by node id with tools/export_nodes.mjs, not by the icon driver.
  { file: 'assets/icons/wordmark_mark.svg', source: 'node', note: 'Exclude mark of the auth wordmark, node 446:5597' },
  { file: 'assets/icons/visibility_off.svg', source: 'node', note: 'Input/Password eye, node 228:2177' },
  { file: 'assets/icons/visibility.svg', source: 'node', note: 'Input/Password eye, revealed state, node 229:2283' },
  { file: 'assets/icons/logo_saymo_type.svg', source: 'node', note: 'Home header logo with the bird mark, group 660:1553' },
  { file: 'assets/icons/home_map_path.svg', source: 'node', note: 'Home lesson map path, node 660:1632' },
];

const icons = components.filter((c) => c.kind === 'icon');
const manualFiles = new Set(MANUAL.map((m) => m.file));
const assets = [...MANUAL];
for (const icon of icons) {
  if (manualFiles.has(icon.asset)) {
    icon.asset = null;
    icon.assetSlug = null;
    icon.kind = 'icon';
    icon.note = 'covered by a hand-cleaned asset';
    continue;
  }
  assets.push({ file: icon.asset, source: 'component', componentId: icon.id, componentName: icon.name });
}

const sets = globals.components
  .filter((c) => c.type === 'COMPONENT_SET')
  .map((s) => {
    const variants = globals.components
      .filter((c) => c.componentSetId === s.id)
      .map((c) => variantOf(c.name) ?? c.name);
    return {
      id: s.id,
      name: s.name,
      page: s.page,
      w: Math.round(s.w),
      h: Math.round(s.h),
      variantCount: variants.length,
      variants,
      declaredVariants: Object.keys(s.variants ?? {}).length,
      usedCount: globals.components
        .filter((c) => c.componentSetId === s.id)
        .reduce((acc, c) => acc + (used.get(c.id) ?? 0), 0),
    };
  })
  .sort((a, b) => a.name.localeCompare(b.name));

mkdirSync(outDir, { recursive: true });
const manifest = {
  schemaVersion: 1,
  meta: {
    fileKey: globals.meta.fileKey,
    fileName: globals.meta.fileName,
    snapshotExportedAt: globals.meta.exportedAt,
    generatedAt: new Date().toISOString(),
    rule: 'icon = используется инстансом, ≤96 px по большей стороне, есть векторные потомки',
  },
  sets,
  components,
  orphans,
  assets,
};
writeFileSync(join(outDir, 'components.json'), JSON.stringify(manifest, null, 1));

// --- human readable -------------------------------------------------------
const byKind = (k) => components.filter((c) => c.kind === k);
const lines = [];
lines.push('# Инвентаризация дизайна SayMo');
lines.push('');
lines.push(`Сгенерировано из снапшота \`${globals.meta.fileName}\` (${globals.meta.exportedAt}).`);
lines.push('Не править руками: `node design/figma/tools/inventory.mjs`.');
lines.push('');
lines.push('| | |');
lines.push('|---|---|');
lines.push(`| Компонентов | ${components.length} |`);
lines.push(`| Наборов | ${sets.length} |`);
lines.push(`| Иконок (используются) | ${byKind('icon').length} |`);
lines.push(`| Контролов | ${byKind('control').length} |`);
lines.push(`| Иллюстраций | ${byKind('illustration').length} |`);
lines.push(`| Неизвестных | ${byKind('unknown').length} |`);
lines.push(`| Висячих инстансов (главный компонент удалён) | ${orphans.length} |`);
lines.push('');
lines.push('## Наборы компонентов');
lines.push('');
lines.push('| Набор | Вариантов | Размер | Использований | node-id |');
lines.push('|---|---|---|---|---|');
for (const s of sets) {
  lines.push(`| ${s.name} | ${s.variantCount} | ${s.w}×${s.h} | ${s.usedCount} | \`${s.id}\` |`);
}
lines.push('');
lines.push('## Иконки');
lines.push('');
lines.push('| Иконка | Размер | Использований | Файл | node-id |');
lines.push('|---|---|---|---|---|');
for (const i of icons.sort((a, b) => b.usedCount - a.usedCount)) {
  lines.push(`| ${i.name} | ${i.w}×${i.h} | ${i.usedCount} | ${i.asset ? '`' + i.asset + '`' : i.note ?? '—'} | \`${i.id}\` |`);
}
lines.push('');
lines.push('## Контролы');
lines.push('');
lines.push('| Компонент | Размер | Использований |');
lines.push('|---|---|---|');
for (const c of byKind('control').sort((a, b) => b.usedCount - a.usedCount)) {
  lines.push(`| ${c.name} | ${c.w}×${c.h} | ${c.usedCount} |`);
}
if (orphans.length) {
  lines.push('');
  lines.push('## Висячие инстансы');
  lines.push('');
  lines.push('Главный компонент удалён из файла. На экране отрисовано то, что осталось в инстансе.');
  lines.push('');
  lines.push('| componentId | Инстансов |');
  lines.push('|---|---|');
  for (const o of orphans) lines.push(`| \`${o.componentId}\` | ${o.usedCount} |`);
}
lines.push('');
lines.push('## Правила чтения');
lines.push('');
lines.push('- `description` в манифесте: иконка — используется, ≤96 px, есть векторы.');
lines.push('- Набор → атом или молекула решает состав, а не имя.');
lines.push('- Иллюстрации (не используются, >96 px) не экспортируются в `assets/icons`.');
writeFileSync(join(repo, 'docs', 'design_inventory.md'), lines.join('\n') + '\n');

console.log(`components.json: ${components.length} components, ${sets.length} sets, ${icons.length} icons, ${orphans.length} orphans`);
console.log(`assets listed: ${assets.length}`);
