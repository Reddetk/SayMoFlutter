// One evaluation in the open Figma file, through CDP.
// usage: node design/figma/tools/cdp.mjs "<expression>"
// Requires Figma running with --remote-debugging-port=9222 (see ../README.md).
import { setTimeout as sleep } from 'node:timers/promises';

const PORT = process.env.FIGMA_CDP_PORT || 9222;
const expression = process.argv[2] || 'typeof figma';

async function findTarget(timeoutMs = 30000) {
  const deadline = Date.now() + timeoutMs;
  while (Date.now() < deadline) {
    try {
      const list = await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json();
      const t = list.find((x) => /figma\.com\/(design|file)\//.test(x.url || '') && x.type === 'page');
      if (t) return t;
    } catch {}
    await sleep(500);
  }
  throw new Error('design target not found — open a file, not the file browser');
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
  if (msg.method === 'Runtime.executionContextDestroyed') {
    const i = contexts.findIndex((c) => c.id === msg.params.executionContextId);
    if (i >= 0) contexts.splice(i, 1);
  }
};

const send = (method, params = {}) => {
  const id = ++seq;
  return new Promise((resolve, reject) => {
    pending.set(id, { resolve, reject });
    ws.send(JSON.stringify({ id, method, params }));
  });
};

await send('Runtime.enable');

let holder = null;
for (let attempt = 0; attempt < 40 && !holder; attempt++) {
  for (const ctx of [...contexts]) {
    try {
      const r = await send('Runtime.evaluate', { expression: 'typeof figma', contextId: ctx.id, returnByValue: true });
      if (r.result && r.result.value === 'object') { holder = ctx; break; }
    } catch {}
  }
  if (!holder) await sleep(500);
}
if (!holder) throw new Error('no execution context exposes figma');

const result = await send('Runtime.evaluate', {
  expression,
  contextId: holder.id,
  returnByValue: true,
  awaitPromise: true,
  userGesture: true,
});
if (result.exceptionDetails) {
  console.error(JSON.stringify({ ok: false, exception: result.exceptionDetails }, null, 2));
  process.exit(2);
}
console.log(JSON.stringify({ ok: true, value: result.result.value }, null, 2));
ws.close();
process.exit(0);
