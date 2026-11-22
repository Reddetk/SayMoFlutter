// Figma Desktop + CDP: inspect, patch, launch, restore.
//
//   node design/figma/tools/figma-cdp.mjs status
//   node design/figma/tools/figma-cdp.mjs patch     # backup + one-byte patch
//   node design/figma/tools/figma-cdp.mjs restore   # back to stock
//   node design/figma/tools/figma-cdp.mjs launch [url]
//
// Why: Figma calls app.commandLine.removeSwitch("remote-debugging-port")
// on boot, so the flag is ignored. Flipping one byte inside that string
// (same length) turns the call into a no-op. Figma updates replace
// app.asar, so re-run `patch` after an update.
import { readFileSync, writeFileSync, existsSync, copyFileSync, readdirSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { spawn } from 'node:child_process';

const FIGMA_ROOT = process.env.FIGMA_ROOT || 'C:/ProgramData/user/Figma';
const NEEDLE = Buffer.from('remote-debugging-port', 'utf8');
// Any change inside the string makes removeSwitch() a no-op. We flip the
// first byte of "debugging" (the 'd'), which is what this tool writes.
const PATCHED = Buffer.from('remote-Xebugging-port', 'utf8');
const URL_ARG = 'https://www.figma.com/design/U4dwOGhwU1jwFI6IKu6IDg/SayMo?node-id=227-1921';

function findInstall() {
  if (!existsSync(FIGMA_ROOT)) throw new Error(`Figma not found at ${FIGMA_ROOT} (set FIGMA_ROOT)`);
  const apps = readdirSync(FIGMA_ROOT)
    .filter((d) => /^app-\d/.test(d))
    .map((d) => ({ dir: join(FIGMA_ROOT, d), mtime: statSync(join(FIGMA_ROOT, d)).mtimeMs }))
    .sort((a, b) => b.mtime - a.mtime);
  if (!apps.length) throw new Error('no app-<version> folder under ' + FIGMA_ROOT);
  const dir = apps[0].dir;
  return { dir, exe: join(dir, 'Figma.exe'), asar: join(dir, 'resources', 'app.asar') };
}

const cmd = process.argv[2] || 'status';
const { dir, exe, asar } = findInstall();

if (cmd === 'status') {
  const buf = readFileSync(asar);
  console.log(JSON.stringify({
    install: dir,
    asar,
    stat: statSync(asar).size,
    patched: buf.includes(PATCHED),
    stockString: buf.includes(NEEDLE),
  }, null, 2));
  process.exit(0);
}

if (cmd === 'patch') {
  const buf = readFileSync(asar);
  if (buf.includes(PATCHED)) { console.log('already patched'); process.exit(0); }
  if (!buf.includes(NEEDLE)) throw new Error('stock string not found — asar is modified in an unknown way; restore from a backup first');
  const hits = [];
  let i = -1;
  while ((i = buf.indexOf(NEEDLE, i + 1)) !== -1) hits.push(i);
  const candidates = hits.filter((off) => /removeSwitch\("\s*$/.test(buf.subarray(Math.max(0, off - 80), off).toString('latin1')));
  if (candidates.length !== 1) throw new Error(`expected one removeSwitch candidate, found ${candidates.length} of ${hits.length} hits`);
  const backup = `${asar}.bak`;
  if (!existsSync(backup)) copyFileSync(asar, backup);
  buf.write('X', candidates[0] + 7, 'latin1'); // 7 = index of the 'd' in "remote-debugging-port"
  writeFileSync(asar, buf);
  console.log(JSON.stringify({ patched: true, backup, at: candidates[0] }, null, 2));
  process.exit(0);
}

if (cmd === 'restore') {
  const backup = `${asar}.bak`;
  if (!existsSync(backup)) throw new Error('no backup: ' + backup);
  copyFileSync(backup, asar);
  console.log('restored from ' + backup);
  process.exit(0);
}

if (cmd === 'launch') {
  const url = process.argv[3] || URL_ARG;
  const child = spawn(exe, ['--remote-debugging-port=9222', url], { detached: true, stdio: 'ignore' });
  child.unref();
  console.log(JSON.stringify({ launched: exe, url, port: 9222 }, null, 2));
  process.exit(0);
}

console.log('usage: status | patch | restore | launch [url]');
process.exit(1);
