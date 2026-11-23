// Dumps Figma prototype connections (reactions) into derived/flows.json.
// Requires Figma with CDP on :9222.
//
//   node design/figma/tools/dump_flows.mjs
import { writeFileSync, mkdirSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { setTimeout as sleep } from 'node:timers/promises';

const PORT = process.env.FIGMA_CDP_PORT || 9222;
const here = dirname(fileURLToPath(import.meta.url));
const out = join(here, '..', 'derived', 'flows.json');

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

const evaluate = async (expression) => {
  const r = await send('Runtime.evaluate', {
    expression, contextId: ctxId, returnByValue: true, awaitPromise: true, userGesture: true,
  });
  if (r.exceptionDetails) throw new Error(JSON.stringify(r.exceptionDetails).slice(0, 400));
  return r.result.value;
};

const json = await evaluate(`(async () => {
  await figma.loadAllPagesAsync();
  const nameOf = (n) => (n ? n.name : null);
  const frameOf = (n) => {
    let cur = n;
    while (cur && cur.type !== 'FRAME' && cur.parent) cur = cur.parent;
    return cur && cur.type === 'FRAME' ? { id: cur.id, name: cur.name } : null;
  };
  const edges = [];
  const walk = (n) => {
    const reactions = n.reactions || [];
    for (const r of reactions) {
      for (const a of (r.actions || [])) {
        if (a.type !== 'NODE' || !a.destinationId) continue;
        const dest = figma.getNodeById(a.destinationId);
        edges.push({
          from: frameOf(n),
          fromNode: { id: n.id, name: n.name },
          trigger: r.trigger && r.trigger.type,
          to: dest ? { id: dest.id, name: nameOf(dest) } : { id: a.destinationId, name: null },
          toFrame: frameOf(dest),
        });
      }
    }
    for (const c of (n.children || [])) walk(c);
  };
  for (const page of figma.root.children) walk(page);
  return JSON.stringify({ pages: figma.root.children.map((p) => ({ id: p.id, name: p.name })), edges }, null, 1);
})()`);

mkdirSync(dirname(out), { recursive: true });
writeFileSync(out, json);
const parsed = JSON.parse(json);
console.log(`edges: ${parsed.edges.length} -> ${out}`);
ws.close();
