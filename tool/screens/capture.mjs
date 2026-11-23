// Captures every route of the app into screens/app for the visual gallery.
//
//   flutter build web --release --no-tree-shake-icons
//   python -m http.server 7359 --directory build/web &
//   node tool/screens/capture.mjs
//
// Each PNG is 390x844 at 1x, the design frame size, so GitHub can diff two
// commits image by image.
import { chromium } from 'playwright';
import { mkdirSync } from 'node:fs';
import { join } from 'node:path';
import { screens } from './routes.mjs';

const base = process.env.SCREENS_BASE ?? 'http://127.0.0.1:7359';
const outDir = process.env.SCREENS_OUT ?? 'screens/app';
mkdirSync(outDir, { recursive: true });

const browser = await chromium.launch({ channel: 'chrome' });
const page = await browser.newPage({
  viewport: { width: 390, height: 844 },
  deviceScaleFactor: 1,
});
const failures = [];

for (const screen of screens) {
  try {
    await page.goto(`${base}/#${screen.route}`, { waitUntil: 'load', timeout: 45000 });
    await page.waitForSelector('flutter-view', { timeout: 45000 });
    // Let Google Fonts arrive and the first frame settle. A screen whose
    // overlay appears on a timer can shorten or extend this.
    await page.waitForTimeout(screen.wait ?? 2500);
    // A stateful screen: the entry's click opens its popup before the shot.
    if (screen.click) {
      await page.mouse.click(screen.click[0], screen.click[1]);
      await page.waitForTimeout(600);
    }
    await page.screenshot({ path: join(outDir, `${screen.file}.png`) });
    console.log('ok', screen.route, '->', screen.file);
  } catch (error) {
    failures.push(`${screen.route}: ${error.message}`);
    console.log('FAIL', screen.route, error.message);
  }
}

await browser.close();
if (failures.length) {
  console.error(failures.join('\n'));
  process.exit(1);
}
