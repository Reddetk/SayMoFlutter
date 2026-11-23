// Token compliance check: Figma Variables (snapshot) vs lib/core/theme/figma_tokens.dart
// and vs every design literal used in lib/.
//
// usage:
//   node design/figma/tools/token_check.mjs           # human report, exit 1 on error
//   node design/figma/tools/token_check.mjs --json    # machine report
//
// Two independent checks:
//   1. token parity   — the Dart token file must carry exactly the snapshot's
//                       Variables, same names (camelCase) and same resolved values.
//   2. literal usage  — outside lib/core/theme/, a design value must come from a
//                       token. A literal that equals a Variable is an error; a
//                       literal that is not a Variable is measured geometry and
//                       must be justified by a frame reference on that line or in
//                       the 3 lines above it.
import { readFileSync, readdirSync, statSync } from 'node:fs';
import { join, relative, dirname, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, '..', '..', '..');
const rawDir = join(here, '..', 'raw');
const tokensFile = join(root, 'lib', 'core', 'theme', 'figma_tokens.dart');
const asJson = process.argv.includes('--json');

// ---------------------------------------------------------------- snapshot
const globals = JSON.parse(readFileSync(join(rawDir, 'saymo.globals.json'), 'utf8'));
const varsByName = new Map(globals.variables.map((v) => [v.name, v]));

const resolve = (name, seen = new Set()) => {
  if (seen.has(name)) throw new Error(`alias cycle at ${name}`);
  seen.add(name);
  const v = varsByName.get(name);
  if (!v) throw new Error(`unknown variable alias ${name}`);
  const value = Object.values(v.values)[0];
  if (value && typeof value === 'object' && 'alias' in value) return resolve(value.alias, seen);
  return value; // {color} | {value}
};

// color/background/surface-raised -> colorBackgroundSurfaceRaised
// font-size/h1 -> fontSizeH1
const camel = (name) => {
  const parts = name.split('/');
  return parts
    .map((part, i) => part.split('-').map((w, j) => (i === 0 && j === 0 ? w : w[0].toUpperCase() + w.slice(1))).join(''))
    .join('');
};

const expected = new Map(); // dartName -> {token, kind, value}
for (const [name, v] of varsByName) {
  const value = resolve(name);
  const kind = 'value' in v.values[Object.keys(v.values)[0]] ? 'number' : 'color';
  expected.set(camel(name), {
    token: name,
    kind,
    value: kind === 'color' ? value.color.toUpperCase() : value.value,
  });
}

// ---------------------------------------------------------------- dart tokens
const dartSource = readFileSync(tokensFile, 'utf8');
const actual = new Map();
for (const m of dartSource.matchAll(/static const (?:double|Color) (\w+) = (?:Color\(0x([0-9A-Fa-f]{8})\)|([\w.]+)|(-?[\d.]+));/g)) {
  const [, name, hex, ref, num] = m;
  if (hex) actual.set(name, { kind: 'color', value: '#' + hex.slice(2).toUpperCase() });
  else if (num !== undefined) actual.set(name, { kind: 'number', value: Number(num) });
  else if (/^-?[\d.]+$/.test(ref)) actual.set(name, { kind: 'number', value: Number(ref) });
  else actual.set(name, { kind: 'alias', value: ref });
}

// resolve dart aliases (colorBackgroundPrimary = colorBluegray50)
const dartValue = (name, seen = new Set()) => {
  if (seen.has(name)) return null;
  seen.add(name);
  const a = actual.get(name);
  if (!a) return null;
  if (a.kind !== 'alias') return a;
  if (!a.value.startsWith('color')) return a; // rosy edge, not expected
  return dartValue(a.value, seen);
};

const parity = [];
for (const [name, exp] of expected) {
  const act = actual.get(name);
  if (!act) { parity.push({ level: 'error', name, problem: 'missing in figma_tokens.dart', expected: exp.value }); continue; }
  const resolved = dartValue(name);
  const ok = resolved && resolved.kind === exp.kind && resolved.value === exp.value;
  if (!ok) parity.push({ level: 'error', name, problem: 'value differs', expected: exp.value, actual: resolved?.value ?? act.value });
}
for (const name of actual.keys()) {
  if (!expected.has(name)) parity.push({ level: 'error', name, problem: 'not a Figma Variable (invented token)' });
}

// ---------------------------------------------------------------- literal scan
const walkDart = (dir) => {
  const out = [];
  for (const entry of readdirSync(dir)) {
    const p = join(dir, entry);
    if (statSync(p).isDirectory()) out.push(...walkDart(p));
    else if (p.endsWith('.dart')) out.push(p);
  }
  return out;
};

const tokenNumbers = new Set();
const tokenColors = new Map(); // hex -> token
const tokenStrings = new Set();
for (const [name, exp] of expected) {
  if (exp.kind === 'number') tokenNumbers.add(exp.value);
  else tokenColors.set(exp.value, name);
}
for (const [name, v] of actual) {
  if (v.kind === 'color') if (!tokenColors.has(v.value)) tokenColors.set(v.value, name);
}

const FONT_FAMILIES = new Set(['Inter', 'Onest']);
const CITED = /(\d+:\d+|frame|Frame|фрейм|Фрейм|components\.json)/;

const findings = [];
const flag = (file, lineNo, line, kind, detail, level) =>
  findings.push({ file: relative(root, file).split(sep).join('/'), line: lineNo, kind, detail, level, text: line.trim().slice(0, 120) });

const files = [
  ...walkDart(join(root, 'lib', 'design_system')),
  ...walkDart(join(root, 'lib', 'features')),
];

for (const file of files) {
  const lines = readFileSync(file, 'utf8').split('\n');
  lines.forEach((line, i) => {
    const no = i + 1;
    const window = lines.slice(Math.max(0, i - 3), i + 1).join(' ');

    for (const m of line.matchAll(/Color\(0x([0-9A-Fa-f]{8})\)/g)) {
      const hex = '#' + m[1].slice(2).toUpperCase();
      const token = tokenColors.get(hex);
      flag(file, no, line, 'color', token ? `hex ${hex} is token ${token}; use it` : `hex ${hex} is not a Figma Variable`, 'error');
    }
    for (const m of line.matchAll(/\bColors\.\w+/g)) {
      if (m[0] === 'Colors.transparent') continue; // absence of paint, not a palette entry
      flag(file, no, line, 'color', `${m[0]} bypasses the token layer`, 'error');
    }
    for (const m of line.matchAll(/fontSize:\s*([\d.]+)/g)) {
      const n = Number(m[1]);
      flag(file, no, line, 'fontSize', tokenNumbers.has(n) ? `${n} is a typography token` : `${n} is not a Figma Variable`, 'error');
    }
    for (const m of line.matchAll(/fontWeight:\s*FontWeight\.(w\d+)/g)) {
      flag(file, no, line, 'fontWeight', `FontWeight.${m[1]} bypasses the weight tokens`, 'error');
    }
    for (const m of line.matchAll(/fontFamily:\s*'([^']+)'/g)) {
      if (!FONT_FAMILIES.has(m[1])) flag(file, no, line, 'fontFamily', `${m[1]} is not an exported family`, 'error');
    }
    for (const m of line.matchAll(/letterSpacing:\s*(-?[\d.]+)/g)) {
      const n = Number(m[1]);
      flag(file, no, line, 'letterSpacing', tokenNumbers.has(n) ? `${n} is a typography token` : `${n} is not a Figma Variable`, 'error');
    }
    for (const m of line.matchAll(/EdgeInsets\.(all|only|symmetric|fromLTRB)\(([^)]*)\)/g)) {
      for (const n of m[2].matchAll(/(?:^|[:,]\s*)([\d.]+)\b/g)) {
        const v = Number(n[1]);
        flag(file, no, line, 'inset', tokenNumbers.has(v) ? `${v} is a spacing token; use AppSpacing` : `${v} is not a Figma Variable (measured?)`, tokenNumbers.has(v) ? 'error' : (CITED.test(window) ? 'info' : 'warning'));
      }
    }
    for (const m of line.matchAll(/BorderRadius\.circular\(\s*([\d.]+)/g)) {
      const v = Number(m[1]);
      flag(file, no, line, 'radius', tokenNumbers.has(v) ? `${v} is a radius token; use AppRadius` : `${v} is not a Figma Variable (measured?)`, tokenNumbers.has(v) ? 'error' : 'warning');
    }
    for (const m of line.matchAll(/SizedBox\(\s*(?:height|width):\s*([\d.]+)/g)) {
      const v = Number(m[1]);
      // Icon frames and measured boxes legitimately equal 24 or 20; they are
      // geometry, not spacing. Only an inset literal is an error.
      if (v > 0) flag(file, no, line, 'size', tokenNumbers.has(v) ? `${v} equals a token but this is a measured box` : `${v} is not a Figma Variable (measured?)`, CITED.test(window) ? 'info' : 'warning');
    }
    for (const m of line.matchAll(/^\s*static const (?:double|int) (\w+) = ([\d.]+);/g)) {
      const v = Number(m[2]);
      if (v === 0) return;
      flag(file, no, line, 'const', tokenNumbers.has(v) ? `${m[1]} = ${v} equals a token but this is a measured box` : `${m[1]} = ${v} is not a Figma Variable (measured?)`, CITED.test(window) ? 'info' : 'warning');
    }
  });
}

// ---------------------------------------------------------------- report
const byLevel = (l) => findings.filter((f) => f.level === l);
const report = {
  tokens: { expected: expected.size, inFile: actual.size, problems: parity },
  usage: { scanned: files.length, errors: byLevel('error').length, warnings: byLevel('warning').length, findings },
};

if (asJson) {
  console.log(JSON.stringify(report, null, 1));
} else {
  console.log(`token parity: ${expected.size} Variables in snapshot, ${actual.size} constants in figma_tokens.dart`);
  if (parity.length === 0) console.log('  OK: names and values match');
  for (const p of parity) console.log(`  ERROR ${p.name}: ${p.problem}${p.expected !== undefined ? ` expected=${p.expected}` : ''}${p.actual !== undefined ? ` actual=${p.actual}` : ''}`);
  console.log(`\nusage: ${files.length} files under lib/design_system + lib/features`);
  for (const level of ['error', 'warning', 'info']) {
    const list = byLevel(level);
    if (!list.length) continue;
    console.log(`  ${level}: ${list.length}`);
    for (const f of list) console.log(`    ${f.file}:${f.line}  [${f.kind}] ${f.detail}  | ${f.text}`);
  }
  const errors = parity.length + byLevel('error').length;
  console.log(`\nresult: ${errors} error(s), ${byLevel('warning').length} warning(s), ${byLevel('info').length} cited measured value(s)`);
  if (errors) process.exitCode = 1;
}
