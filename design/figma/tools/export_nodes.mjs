// Exports arbitrary Figma nodes as normalised SVG assets.
// Requires Figma with CDP on :9222 (design/figma/tools/figma-cdp.mjs launch).
//
//   node design/figma/tools/export_nodes.mjs 446:5597:wordmark_mark "I229:2731;228:2177:visibility_off"
//
// Each argument is <nodeId>:<fileSlug>. Colours become currentColor so widgets
// tint them; the component-set purple frame is dropped.
import { writeFileSync, mkdirSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { setTimeout as sleep } from 'node:timers/promises';

const PORT = process.env.FIGMA_CDP_PORT || 9222;
const here = dirname(fileURLToPath(import.meta.url));
const repo = join(here, '..', '..', '..');
const outDir = join(repo, 'assets', 'icons');

const jobs = process.argv.slice(2).map((arg) => {
  if (arg.startsWith('name=')) {
    const [name, slug] = arg.slice(5).split(':');
    return { id: '', name, slug };
  }
  const at = arg.lastIndexOf(':');
  // Ids contain ':' (e.g. I229:2731;228:2177), so split on the last one that
  // is followed by a slug without colons.
  const [id, slug] = [arg.slice(0, at), arg.slice(at + 1)];
  return { id, slug };
});
if (!jobs.length) {
  console.error('usage: export_nodes.mjs <nodeId>:<slug> ...');
  process.exit(2);
}

async function findTarget() {
  for (let i = 0; i < 120; i++) {
    try {
      const list = await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json();
      const t = list.find((x) => /figma\.com\/(design|file)\//.test(x.url || '') && x.type === 'page');
      if (t) return t;
    } catch {}
    await sleep(500);
  }
  throw new Error('design target not found on port ' + PORT);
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
for (let i = 0; i < 120 && ctxId === null; i++) {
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

function normalise(svg) {
  let out = svg;
  out = out.replace(/<rect[^>]*fill="#9747FF"[^>]*\/>/gi, '');
  out = out.replace(/<path[^>]*fill="#9747FF"[^>]*\/>/gi, '');
  out = out.replace(/(fill|stroke)="(#[0-9A-Fa-f]{3,8}|black|white|red|green|blue|gray|grey)"/gi, '$1="currentColor"');
  if (!out.includes('viewBox')) throw new Error('exported SVG has no viewBox');
  if (!/currentColor/.test(out)) throw new Error('no currentColor after normalisation');
  return out;
}

mkdirSync(outDir, { recursive: true });
// Nodes on pages that are not open are invisible to getNodeByIdAsync.
await figmaEval('figma.loadAllPagesAsync()');
const failed = [];
for (const job of jobs) {
  try {
    // A slug ending in .png exports a raster (image fills, screenshots).
    const isPng = job.slug.endsWith('.png');
    const svg = await figmaEval(`(async () => {
      await figma.loadAllPagesAsync();
      let node = await figma.getNodeByIdAsync(${JSON.stringify(job.id)});
      if (!node) node = figma.root.findOne((n) => n.id === ${JSON.stringify(job.id)});
      if (!node) {  // walk every page by name, like dump.mjs does
        const want = ${JSON.stringify(job.name || '')};
        const walk = (n) => { if (node) return; if (want && n.name === want) { node = n; return; } (n.children || []).forEach(walk); };
        for (const pg of figma.root.children) { walk(pg); if (node) break; }
      }
      if (!node) return null;
      const bytes = await node.exportAsync(${isPng
        ? "{ format: 'PNG', constraint: { type: 'SCALE', value: 2 } }"
        : "{ format: 'SVG', svgIdAttribute: false }"});
      return ;
    })()`);
    if (!svg) throw new Error('node not found');
    if (isPng) {
      const pngFile = join(outDir, job.slug);
      writeFileSync(pngFile, Buffer.from(svg));
      console.log(`  ${job.slug}  <-  ${job.id}`);
    } else {
      const file = join(outDir, `${job.slug}.svg`);
      writeFileSync(file, normalise(svg));
      console.log(`  ${job.slug}.svg  <-  ${job.id}`);
    }
  } catch (e) {
    failed.push(`${job.id}: ${e.message || e}`);
  }
}
ws.close();
if (failed.length) {
  for (const f of failed) console.log(`  FAIL ${f}`);
  process.exit(1);
}
