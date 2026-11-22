// Exports every icon from derived/components.json as a normalised SVG.
// Requires Figma with CDP on :9222 (design/figma/tools/figma-cdp.mjs launch).
//
//   node design/figma/tools/export_icons.mjs [--force]
import { readFileSync, writeFileSync, existsSync, mkdirSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { setTimeout as sleep } from 'node:timers/promises';

const PORT = process.env.FIGMA_CDP_PORT || 9222;
const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, '..');
const repo = join(root, '..', '..');
const force = process.argv.includes('--force');

const manifest = JSON.parse(readFileSync(join(root, 'derived', 'components.json'), 'utf8'));
const icons = manifest.components.filter((c) => c.kind === 'icon' && c.asset);

async function findTarget() {
  for (let i = 0; i < 40; i++) {
    try {
      const list = await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json();
      const t = list.find((x) => /figma\.com\/(design|file)\//.test(x.url || '') && x.type === 'page');
      if (t) return t;
    } catch {}
    await sleep(500);
  }
  throw new Error('design target not found');
}

const target = await findTarget();
const ws = new WebSocket(target.webSocketDebuggerUrl);
await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });

let seq = 0;
const pending = new Map();
const contexts = [];
ws.onmessage = (ev) => {
  const msg = JSON.parse(ev.data);
  if (msg.id && pending.has(msg.id)) {
    const { resolve, reject } = pending.get(msg.id);
    pending.delete(msg.id);
    msg.error ? reject(new Error(JSON.stringify(msg.error))) : resolve(msg.result);
  }
  if (msg.method === 'Runtime.executionContextCreated') contexts.push(msg.params.context);
};
const send = (method, params = {}) => {
  const id = ++seq;
  return new Promise((resolve, reject) => {
    pending.set(id, { resolve, reject });
    ws.send(JSON.stringify({ id, method, params }));
  });
};

await send('Runtime.enable');
let ctxId = null;
for (let i = 0; i < 40 && ctxId === null; i++) {
  for (const c of [...contexts]) {
    try {
      const r = await send('Runtime.evaluate', { expression: 'typeof figma', contextId: c.id, returnByValue: true });
      if (r.result?.value === 'object') { ctxId = c.id; break; }
    } catch {}
  }
  if (ctxId === null) await sleep(500);
}
if (ctxId === null) throw new Error('no figma context');

async function figmaEval(expression) {
  const r = await send('Runtime.evaluate', {
    expression, contextId: ctxId, returnByValue: true, awaitPromise: true, userGesture: true,
  });
  if (r.exceptionDetails) throw new Error(JSON.stringify(r.exceptionDetails).slice(0, 500));
  return r.result.value;
}

// Figma paints the component-set frame purple; it must never reach the app.
// Colours become currentColor so a single widget can tint any icon.
function normalise(svg) {
  let out = svg;
  out = out.replace(/<rect[^>]*fill="#9747FF"[^>]*\/>/gi, '');
  out = out.replace(/<path[^>]*fill="#9747FF"[^>]*\/>/gi, '');
  out = out.replace(/(fill|stroke)="(#[0-9A-Fa-f]{3,8}|black|white|red|green|blue|gray|grey)"/gi, '$1="currentColor"');
  if (!out.includes('viewBox')) throw new Error('exported SVG has no viewBox');
  if (!/currentColor/.test(out)) throw new Error('no currentColor after normalisation');
  return out;
}

mkdirSync(join(repo, 'assets', 'icons'), { recursive: true });

let written = 0;
let skipped = 0;
const failed = [];

for (const icon of icons) {
  const abs = join(repo, icon.asset);
  if (existsSync(abs) && !force) { skipped++; continue; }
  try {
    const svg = await figmaEval(`(async () => {
      const node = await figma.getNodeByIdAsync(${JSON.stringify(icon.id)});
      if (!node) return null;
      const bytes = await node.exportAsync({ format: 'SVG', svgIdAttribute: false });
      return new TextDecoder().decode(bytes);
    })()`);
    if (!svg) throw new Error('node not found');
    writeFileSync(abs, normalise(svg));
    written++;
    console.log(`  ${icon.asset}  <-  ${icon.name}`);
  } catch (e) {
    failed.push({ icon: icon.name, error: String(e.message || e) });
  }
}

ws.close();
console.log(`\nwritten: ${written}, already present: ${skipped}, failed: ${failed.length}`);
if (failed.length) {
  for (const f of failed) console.log(`  FAIL ${f.icon}: ${f.error}`);
  process.exit(1);
}
process.exit(0);
