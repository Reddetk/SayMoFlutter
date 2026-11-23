// Builds screens/README.md from the captured images.
//   node tool/screens/gallery.mjs
import { existsSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { execSync } from 'node:child_process';
import { screens } from './routes.mjs';

const appDir = 'screens/app';
const figmaDir = 'screens/figma';
const has = (dir, file) => existsSync(`${dir}/${file}.png`);

const commit = (() => {
  try { return execSync('git rev-parse --short HEAD').toString().trim(); } catch { return 'unknown'; }
})();
const date = new Date().toISOString().slice(0, 16).replace('T', ' ');

const groups = [...new Set(screens.map((s) => s.group))];
const rows = [];
for (const group of groups) {
  const items = screens.filter((s) => s.group === group);
  rows.push(`\n## ${group}\n`);
  rows.push('| Экран | Приложение | Figma |');
  rows.push('|---|---|---|');
  for (const item of items) {
    const app = has(appDir, item.file)
      ? `<a href="app/${item.file}.png"><img src="app/${item.file}.png" width="240" alt="${item.title}"></a>`
      : '—';
    const figma = item.figma && has(figmaDir, item.figma)
      ? `<a href="figma/${item.figma}.png"><img src="figma/${item.figma}.png" width="240" alt="${item.title} (Figma)"></a>`
      : '—';
    rows.push(`| ${item.title}<br><code>${item.route}</code> | ${app} | ${figma} |`);
  }
}

const appCount = readdirSync(appDir).filter((f) => f.endsWith('.png')).length;
const figmaCount = existsSync(figmaDir)
  ? readdirSync(figmaDir).filter((f) => f.endsWith('.png')).length
  : 0;

const doc = `# Экраны SayMo

Снимки всех ${appCount} маршрутов приложения и ${figmaCount} фреймов Figma для
сравнения. Приложение — слева, макет — справа; клик открывает картинку в полном
размере.

Обновлено: ${date} UTC, коммит \`${commit}\`.

Каждый коммит, меняющий \`lib/\` или \`assets/\`, пересобирает эти снимки
(GitHub Actions, \`.github/workflows/screens.yml\`), поэтому историю изменений
экрана видно в diff картинок между коммитами.

Пересобрать локально:

\`\`\`bash
flutter build web --release --no-tree-shake-icons
python -m http.server 7359 --directory build/web &
node tool/screens/capture.mjs
node tool/screens/gallery.mjs
\`\`\`

Файлы в \`screens/app/\` названы по маршруту, а не по номеру кадра, чтобы
история одного экрана не терялась при переименованиях в Figma.
${rows.join('\n')}
`;

writeFileSync('screens/README.md', doc, 'utf8');
console.log('README written:', appCount, 'app,', figmaCount, 'figma');
