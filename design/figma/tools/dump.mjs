// Writes the design snapshot into design/figma/raw/.
// usage: node design/figma/tools/dump.mjs [depth]
// Reuses the plugin's code.js, so the JSON contract is identical on both paths.
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { setTimeout as sleep } from 'node:timers/promises';

const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, '..');
const OUT = join(root, 'raw');
const DEPTH = Number(process.argv[2] || 10);
const PORT = process.env.FIGMA_CDP_PORT || 9222;

const pluginSource = readFileSync(join(root, 'plugin', 'code.js'), 'utf8');
const body = pluginSource
  .replace(/^figma\.showUI\([^\n]*\n/gm, '')
  .split('// ---------------------------------------------------------------- messages')[0];
if (!body.includes('async function exportPage')) throw new Error('plugin/code.js shape changed');

mkdirSync(OUT, { recursive: true });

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

async function figmaEval(tail) {
  const expr = `(async () => {\n${body}\n${tail}\n})()`;
  const r = await send('Runtime.evaluate', {
    expression: expr, contextId: ctxId, returnByValue: true, awaitPromise: true, userGesture: true,
  });
  if (r.exceptionDetails) throw new Error(JSON.stringify(r.exceptionDetails).slice(0, 800));
  return r.result.value;
}

const slug = (s) => s.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');

const globals = await figmaEval('return await exportGlobals();');
writeFileSync(join(OUT, 'saymo.globals.json'), JSON.stringify(globals));
console.log(`globals: ${globals.variables.length} variables, ${globals.styles.length} styles, ${globals.components.length} components`);

const pages = await figmaEval('return figma.root.children.map(p => ({ id: p.id, name: p.name }));');
const onlyPage = process.argv[3] || null;
for (const page of pages) {
  if (onlyPage && page.name !== onlyPage) continue;
  const meta = await figmaEval(
    `const p = figma.root.children.find(x => x.id === ${JSON.stringify(page.id)}); await p.loadAsync();` +
    `return JSON.stringify({ id: p.id, name: p.name, ids: p.children.map(c => c.id), fileKey: figma.fileKey || null, fileName: figma.root.name });`,
  );
  const m = JSON.parse(meta);
  const nodes = [];
  for (const nodeId of m.ids) {
    // CDP will not return huge objects, so each node travels as a string.
    const raw = await figmaEval(
      `const n = await figma.getNodeByIdAsync(${JSON.stringify(nodeId)});` +
      `return JSON.stringify(await nodeJson(n, 0, { withChildren: true, maxDepth: ${DEPTH} }));`,
    );
    nodes.push(JSON.parse(raw));
  }
  const data = {
    meta: { version: 1, fileKey: m.fileKey, fileName: m.fileName, pageId: m.id, pageName: m.name, exportedAt: new Date().toISOString() },
    nodes,
  };
  const file = join(OUT, `saymo.page-${slug(page.name)}.json`);
  writeFileSync(file, JSON.stringify(data));
  console.log(`page ${m.name}: ${nodes.length} top-level nodes -> ${file}`);
}

ws.close();
process.exit(0);
