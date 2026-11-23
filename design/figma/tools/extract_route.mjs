// Regenerates lib/design_system/molecules/home_map_route.dart from the exported
// dashed path. The SVG holds the dashes themselves, so the route is rebuilt from
// the dash midpoints; the exporter writes the first dash of the far end second,
// which is why it is moved to the end.
//
//   node design/figma/tools/extract_route.mjs
import { readFileSync, writeFileSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const repo = join(here, '..', '..', '..');
const svg = readFileSync(join(repo, 'assets', 'icons', 'home_map_path.svg'), 'utf8');
const d = /d="([^"]+)"/.exec(svg)[1];

const tokens = d.match(/[MC]|-?\d+(?:\.\d+)?/g);
const dashes = [];
let i = 0;
let current = null;
while (i < tokens.length) {
  const token = tokens[i++];
  if (token === 'M') {
    current = { start: [Number(tokens[i++]), Number(tokens[i++])], curves: [] };
    dashes.push(current);
  } else if (token === 'C' && current) {
    const curve = [];
    for (let k = 0; k < 6; k++) curve.push(Number(tokens[i++]));
    current.curves.push(curve);
  }
}

const points = [];
for (const dash of dashes) {
  if (!dash.curves.length) continue;
  const [x1, y1, x2, y2, x3, y3] = dash.curves[0];
  const [x0, y0] = dash.start;
  points.push([
    0.125 * x0 + 0.375 * x1 + 0.375 * x2 + 0.125 * x3,
    0.125 * y0 + 0.375 * y1 + 0.375 * y2 + 0.125 * y3,
  ]);
}

const ordered = [points[0], ...points.slice(2), points[1]];
const fmt = (n) => (Math.round(n * 10) / 10).toFixed(1).replace(/\.0$/, '');
const body = ordered.map((p) => `  Offset(${fmt(p[0])}, ${fmt(p[1])}),`).join('\n');

const content = `import 'dart:ui' show Offset;

/// Centre line of the home map route, sampled from the 52 dashes of
/// \`assets/icons/home_map_path.svg\` (frame 660:1632).
///
/// The exported SVG is the dashed line itself, not a stroke: a dash phase
/// cannot be animated on it. These are the dash midpoints in route order
/// (bottom-left to top-right), so the map can draw the same curve with any dash
/// phase and move a highlight along it. Regenerate with
/// \`node design/figma/tools/extract_route.mjs\`.
const homeRoute = <Offset>[
${body}
];
`;

writeFileSync(join(repo, 'lib', 'design_system', 'molecules', 'home_map_route.dart'), content, 'utf8');
console.log('points', ordered.length);
