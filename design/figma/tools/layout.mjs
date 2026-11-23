// Prints the auto-layout contract of snapshot nodes: mode, gap, padding,
// primary/counter alignment, sizing and child geometry relative to the frame.
// The Flutter widget tree must reproduce exactly these numbers; this script is
// the read-only source for that comparison.
//
// usage: node design/figma/tools/layout.mjs 227:2064 [more ids...] [--depth=6] [--json]
import { readFileSync, readdirSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const rawDir = join(here, '..', 'raw');

const args = process.argv.slice(2);
const depthArg = args.find((a) => a.startsWith('--depth='));
const depth = depthArg ? Number(depthArg.split('=')[1]) : 6;
const asJson = args.includes('--json');
const ids = args.filter((a) => !a.startsWith('--'));

if (ids.length === 0) {
  console.error('usage: node design/figma/tools/layout.mjs <node-id> [node-id...] [--depth=N] [--json]');
  process.exit(2);
}

const pages = readdirSync(rawDir)
  .filter((f) => /^saymo\.page-.*\.json$/.test(f))
  .map((f) => JSON.parse(readFileSync(join(rawDir, f), 'utf8')));

function findNode(id) {
  for (const page of pages) {
    const stack = [...page.nodes];
    while (stack.length) {
      const node = stack.pop();
      if (node.id === id) return node;
      if (node.children) stack.push(...node.children);
    }
  }
  return null;
}

const align = (layout) => {
  if (!layout) return '';
  return [
    layout.mode === 'VERTICAL' ? 'col' : layout.mode === 'HORIZONTAL' ? 'row' : 'none',
    `gap=${layout.gap}`,
    `pad=${layout.padding.join('/')}`,
    `pri=${layout.primary}`,
    `cnt=${layout.counter}`,
    `size=${layout.sizingH}/${layout.sizingV}`,
  ].join(' ');
};

function flatten(node) {
  const origin = { x: node.x, y: node.y };
  const out = [];
  const walk = (n, d) => {
    out.push({
      id: n.id,
      name: n.name,
      type: n.type,
      x: +(n.x - origin.x).toFixed(2),
      y: +(n.y - origin.y).toFixed(2),
      w: n.w,
      h: n.h,
      layout: n.layout ?? null,
      text: n.text
        ? {
            characters: n.text.characters.slice(0, 60),
            fontSize: n.text.fontSize,
            lineHeight: n.text.lineHeight?.value ?? null,
          }
        : null,
      componentId: n.componentId ?? null,
      variants: n.variants ?? null,
      depth: d,
    });
    if (n.children && d < depth) n.children.forEach((c) => walk(c, d + 1));
  };
  walk(node, 0);
  return out;
}

for (const id of ids) {
  const node = findNode(id);
  if (!node) {
    console.error(`${id}: not found in the snapshot`);
    process.exitCode = 1;
    continue;
  }
  const flat = flatten(node);
  if (asJson) {
    console.log(JSON.stringify({ frame: { id, name: node.name, w: node.w, h: node.h }, nodes: flat }, null, 1));
    continue;
  }
  console.log(`${id}  ${node.name}  ${node.w}x${node.h}`);
  for (const n of flat.slice(1)) {
    const bits = [
      '  '.repeat(n.depth) + n.id,
      n.type,
      `${n.w}x${n.h}`,
      `@${n.x},${n.y}`,
      align(n.layout),
      n.text ? `text="${n.text.characters}" ${n.text.fontSize}/${n.text.lineHeight}` : '',
    ].filter(Boolean);
    console.log(bits.join('  '));
  }
}
