// Structural audit of lib/: hardcoded links, duplicated asset paths, typography
// and atom bypasses, layer direction, magic-number load. Companion to
// token_check.mjs, which owns colors/type tokens.
//
// usage: node design/figma/tools/code_audit.mjs [--json]
import { readFileSync, readdirSync, statSync } from 'node:fs';
import { join, relative, dirname, normalize } from 'node:path';

const root = join(dirname(new URL(import.meta.url).pathname).replace(/^\/([A-Za-z]):/, '$1:'), '..', '..', '..');
const asJson = process.argv.includes('--json');

const snapshot = JSON.parse(readFileSync(join(root, 'design/figma/raw/saymo.globals.json'), 'utf8'));
const spacing = new Set([4, 8, 12, 16, 20, 24, 32, 64, 96, 128, 256]);
void snapshot;

const files = [];
(function walk(dir) {
  for (const entry of readdirSync(dir)) {
    const p = join(dir, entry);
    if (statSync(p).isDirectory()) walk(p);
    else if (p.endsWith('.dart')) files.push(p);
  }
})(join(root, 'lib'));

const rel = (p) => relative(root, p).replace(/\\/g, '/');
const layerOf = (p) => {
  const r = rel(p);
  if (r.startsWith('lib/core/')) return 'theme';
  if (r.startsWith('lib/design_system/molecules/')) return 'molecule';
  if (r.startsWith('lib/design_system/')) return 'atom';
  if (r.startsWith('lib/features/')) return 'feature';
  return 'app';
};

const report = {
  links: { urls: [], routes: [], assets: [], assetCounts: {} },
  bypass: { rawTextStyle: [], rawText: [], rawTextField: [], themeText: [] },
  layers: { imports: 0, violations: [], crossFeature: [] },
  numbers: { total: 0, tokenGap: [], tokenGapCount: 0, measured: 0, filesWithoutFrame: [] },
  duplication: { settingsHeader: [], repeatedAssetPaths: [], unusedMolecules: [] },
};

const usedInLib = (name) => files.some((f) => new RegExp(`\\b${name}\\(`).test(readFileSync(f, 'utf8')) && !rel(f).endsWith(`${name.toLowerCase()}.dart`));

for (const file of files) {
  const r = rel(file);
  const source = readFileSync(file, 'utf8');
  const lines = source.split('\n');
  const inTheme = r.startsWith('lib/core/theme/');
  const isAtomTextField = r.endsWith('inputs/app_text_field.dart');
  const isAppText = r.endsWith('typography/app_text.dart');

  lines.forEach((line, i) => {
    const no = i + 1;
    const code = line.trim().startsWith('//') ? '' : line;

    for (const m of code.matchAll(/'assets\/[^']+'/g)) {
      report.links.assets.push({ file: r, line: no, path: m[0] });
      report.links.assetCounts[m[0]] = (report.links.assetCounts[m[0]] || 0) + 1;
    }
    for (const m of code.matchAll(/https?:\/\/[^\s'"]+/g)) {
      report.links.urls.push({ file: r, line: no, url: m[0] });
    }
    for (const m of code.matchAll(/'(\/[a-z0-9][a-z0-9/_-]*)'/g)) {
      if (r !== 'lib/main.dart') report.links.routes.push({ file: r, line: no, route: m[1] });
    }
    if (!inTheme && /TextStyle\(/.test(code)) {
      report.bypass.rawTextStyle.push({ file: r, line: no, text: code.slice(0, 90) });
    }
    if (!isAppText && /\bText\(/.test(code) && /style:/.test(code)) {
      report.bypass.rawText.push({ file: r, line: no, text: code.slice(0, 90) });
    }
    if (!isAtomTextField && /\bTextField\(/.test(code)) {
      report.bypass.rawTextField.push({ file: r, line: no, text: code.slice(0, 90) });
    }
    if (/Theme\.of\(context\)\.textTheme/.test(code) && !r.startsWith('lib/design_system/typography/') && !r.startsWith('lib/core/')) {
      report.bypass.themeText.push({ file: r, line: no, text: code.slice(0, 90) });
    }
    for (const m of code.matchAll(/SizedBox\(height:\s*([\d.]+)\)/g)) {
      const v = Number(m[1]);
      report.numbers.total += 1;
      if (spacing.has(v)) {
        report.numbers.tokenGapCount += 1;
        report.numbers.tokenGap.push({ file: r, line: no, value: v });
      }
    }
    for (const m of code.matchAll(/EdgeInsets\.(?:all|only|symmetric|fromLTRB)\(([^)]*)\)/g)) {
      for (const n of m[1].matchAll(/(?:^|[:,]\s*)([\d.]+)\b/g)) {
        const v = Number(n[1]);
        report.numbers.total += 1;
        if (spacing.has(v)) {
          report.numbers.tokenGapCount += 1;
          report.numbers.tokenGap.push({ file: r, line: no, value: v });
        }
      }
    }
    for (const m of code.matchAll(/\b(?:height|width|top|left|right|bottom):\s*([\d.]+)/g)) {
      report.numbers.measured += 1;
      void m;
    }
  });

  for (const m of source.matchAll(/import\s+['"]([^'"]+)['"]/g)) {
    const target = m[1];
    if (!target.startsWith('.')) continue;
    const abs = normalize(join(dirname(file), target));
    report.layers.imports += 1;
    const from = layerOf(file);
    const to = layerOf(abs);
    const violation =
      (from === 'theme' && to !== 'theme') ||
      (from === 'atom' && (to === 'molecule' || to === 'feature')) ||
      (from === 'molecule' && to === 'feature');
    if (violation) report.layers.violations.push({ from: r, to: rel(abs), rule: `${from} -> ${to}` });
    const feature = (p) => rel(p).split('/').slice(0, 3).join('/');
    if (from === 'feature' && to === 'feature' && feature(file) !== feature(abs)) {
      report.layers.crossFeature.push({ from: r, to: rel(abs) });
    }
  }

  if (!/\d+:\d+/.test(source) && !inTheme) report.numbers.filesWithoutFrame.push(r);

  // The settings header is composed by hand in every settings screen: a 64 px
  // circle + the same logo asset. Both together mean the block was copied.
  if (source.includes('width: 64, height: 64') && source.includes('logo_saymo_type.svg')) {
    report.duplication.settingsHeader.push(r);
  }
}

report.duplication.repeatedAssetPaths = Object.entries(report.links.assetCounts)
  .filter(([, n]) => n > 1)
  .map(([path, n]) => ({ path, n }));
report.duplication.unusedMolecules = ['BackChevron', 'PasswordVisibilityToggle']
  .filter((name) => {
    const stem = name.replace(/([a-z])([A-Z])/g, '$1_$2').toLowerCase();
    const hits = files.filter((f) => new RegExp(`\\b${name}\\(`).test(readFileSync(f, 'utf8')));
    return hits.every((f) => rel(f).toLowerCase().endsWith(`${stem}.dart`));
  });
void usedInLib;

if (asJson) {
  console.log(JSON.stringify(report, null, 1));
} else {
  console.log(`files: ${files.length}`);
  console.log(`\nlinks\n  urls in code: ${report.links.urls.length}`);
  console.log(`  route literals outside main.dart: ${report.links.routes.length}`);
  console.log(`  asset path literals: ${report.links.assets.length} in ${new Set(report.links.assets.map((a) => a.file)).size} files, ${Object.keys(report.links.assetCounts).length} distinct`);
  for (const { path, n } of report.duplication.repeatedAssetPaths) console.log(`    ${String(n).padStart(2)}x  ${path}`);

  console.log('\nbypasses');
  console.log(`  raw TextStyle outside theme/: ${report.bypass.rawTextStyle.length}`);
  for (const b of report.bypass.rawTextStyle) console.log(`    ${b.file}:${b.line}  ${b.text}`);
  console.log(`  raw Text(style:) outside AppText: ${report.bypass.rawText.length}`);
  for (const b of report.bypass.rawText) console.log(`    ${b.file}:${b.line}  ${b.text}`);
  console.log(`  raw TextField outside the input atom: ${report.bypass.rawTextField.length}`);
  for (const b of report.bypass.rawTextField) console.log(`    ${b.file}:${b.line}  ${b.text}`);
  console.log(`  Theme.textTheme outside theme/typography: ${report.bypass.themeText.length}`);
  for (const b of report.bypass.themeText) console.log(`    ${b.file}:${b.line}  ${b.text}`);

  console.log('\nlayers');
  console.log(`  imports: ${report.layers.imports}, direction violations: ${report.layers.violations.length}, cross-feature: ${report.layers.crossFeature.length}`);
  for (const v of report.layers.violations) console.log(`    ${v.rule}  ${v.from} -> ${v.to}`);

  console.log('\nmagic numbers');
  console.log(`  literal numbers in widgets: ${report.numbers.total + report.numbers.measured}`);
  console.log(`  gaps/paddings, of which equal a spacing token: ${report.numbers.tokenGapCount} / ${report.numbers.total}`);
  for (const g of report.numbers.tokenGap) console.log(`    ${g.file}:${g.line}  ${g.value}`);
  console.log(`  geometry literals (Positioned/width/height): ${report.numbers.measured}`);
  console.log(`  files with no frame id anywhere: ${report.numbers.filesWithoutFrame.length}`);

  console.log('\nduplication');
  console.log(`  copied settings header (64 circle + logo): ${report.duplication.settingsHeader.length} files`);
  for (const f of report.duplication.settingsHeader) console.log(`    ${f}`);
  for (const m of report.duplication.unusedMolecules) console.log(`  molecule never used outside its own file: ${m}`);
}
